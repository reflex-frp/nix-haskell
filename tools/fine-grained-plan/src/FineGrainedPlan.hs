-- | The pure part of the fine-grained plan tool: ghc's flags, the module
-- graph that @ghc -M@ writes, and the pragmas that turn on splices.
module FineGrainedPlan
  ( GhcCall (..)
  , dotted
  , dropParallelFlags
  , flagValue
  , flagWithStoreContext
  , flagsEnableSplices
  , ghcCall
  , isOutsideStore
  , moduleKey
  , moduleOf
  , outputSuffixesOf
  , packageIncludeDirectories
  , remapMakefile
  , sourceEnablesSplices
  , sourcePathOf
  , sourcePragmas
  , withoutParentSteps
  ) where

import Data.Char
  ( isAlphaNum
  , isDigit
  , isSpace
  )
import Data.Graph (Vertex)
import Data.List qualified as List
import Data.List.NonEmpty qualified as NEL
import Data.Map (Map)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import System.FilePath
  ( joinPath
  , splitDirectories
  )
import System.Nix.DerivedPath (SingleDerivedPath (..))
import System.Nix.StorePath
  ( parsePathFromText
  , unStoreDir
  )

import Sandstone.CompileModules (OutputSuffixes (..))
import Sandstone.GhcMakefile.Graph
  ( Module (..)
  , pathNoExt
  , sourceExt
  )
import Sandstone.RemoteStore (storeDir)
import Sandstone.StringContext
  ( ContextText (..)
  , StringContextElem (..)
  )

-- --------------------------------------------------------------------------
-- Types
-- --------------------------------------------------------------------------

-- | One of ghc's calls, as a module's compile derivation repeats it.
data GhcCall = GhcCall
  { flags :: [Text]
  -- ^ Without the call's modules.
  , outputSuffixes :: [OutputSuffixes]
  }

-- --------------------------------------------------------------------------
-- Splices
-- --------------------------------------------------------------------------

-- | Whether a module's @LANGUAGE@ or @OPTIONS_GHC@ pragmas turn on an
-- extension with splices. This also counts a pragma that CPP drops,
-- since an extra one only makes the module wait for objects.
sourceEnablesSplices :: Text -> Bool
sourceEnablesSplices source = flip any (sourcePragmas source) $ \case
  ("language", contents) -> any (`elem` spliceExtensions) $ T.split isExtensionSeparator contents
  ("options_ghc", contents) -> flagsEnableSplices $ T.words contents
  ("options", contents) -> flagsEnableSplices $ T.words contents
  _ -> False

-- | Each pragma of a source, as its name in lowercase and its contents.
--
-- Example:
--
--   sourcePragmas "{-# LANGUAGE TemplateHaskell #-}\nmodule A where"
--   => [("language", " TemplateHaskell ")]
--   sourcePragmas "module A where"
--   => []
sourcePragmas :: Text -> [(Text, Text)]
sourcePragmas source = case T.breakOn "{-#" source of
  (_, rest)
    | T.null rest -> []
    | otherwise ->
        let pragmaAndRest :: (Text, Text)
            pragmaAndRest = T.breakOn "#-}" $ T.drop 3 rest

            nameAndContents :: (Text, Text)
            nameAndContents = T.break isSpace $ T.stripStart $ fst pragmaAndRest
        in (T.toLower $ fst nameAndContents, snd nameAndContents) : sourcePragmas (T.drop 3 $ snd pragmaAndRest)

-- | A @LANGUAGE@ pragma separates its extensions with commas and white space.
isExtensionSeparator :: Char -> Bool
isExtensionSeparator character = character == ',' || isSpace character

-- --------------------------------------------------------------------------
-- Makefile
-- --------------------------------------------------------------------------

-- | Rewrites the makefile of @ghc -M -include-cpp-deps@ so that every
-- path is a module path. Its objects and interfaces carry the output
-- directory, and its sources carry their source directory. Returns the
-- real source of each module, and the package's files that CPP includes
-- into it. Included files outside the package or under @dist@ are dropped.
remapMakefile
  :: Text
  -> Text
  -> ( Text
     , Map (FilePath, Text) FilePath
     , Map (FilePath, Text) [FilePath]
     )
remapMakefile outputDirectory rawMakefile =
  case List.foldl' (remapMakefileLine outputDirectory) ([], Map.empty, Map.empty) (T.lines rawMakefile) of
    (reversedLines, sourceFiles, includedFiles) ->
      ( T.unlines $ reverse reversedLines
      , sourceFiles
      , reverse <$> includedFiles
      )

-- | One line of 'remapMakefile', on the lines so far in reverse. ghc -M
-- writes a module's own source before the files that CPP includes into
-- it, and the source of a main module can have any name.
remapMakefileLine
  :: Text
  -> ( [Text]
     , Map (FilePath, Text) FilePath
     , Map (FilePath, Text) [FilePath]
     )
  -> Text
  -> ( [Text]
     , Map (FilePath, Text) FilePath
     , Map (FilePath, Text) [FilePath]
     )
remapMakefileLine outputDirectory accumulated@(reversedLines, sourceFiles, includedFiles) line
  | "#" `T.isPrefixOf` line || T.null line = (line : reversedLines, sourceFiles, includedFiles)
  | otherwise = case T.stripPrefix " : " rest of
      Nothing -> (line : reversedLines, sourceFiles, includedFiles)
      Just prerequisite
        | isInterfaceFile prerequisite ->
            ((target <> " : " <> withoutOutputDirectory prerequisite) : reversedLines, sourceFiles, includedFiles)
        | isModuleSource sourceExtension prerequisite && not (Map.member key sourceFiles) ->
            ( (target <> " : " <> modulePath <> "." <> sourceExtension) : reversedLines
            , Map.insert key (T.unpack prerequisite) sourceFiles
            , includedFiles
            )
        | "/" `T.isPrefixOf` prerequisite || outsidePackageSources includedFile -> accumulated
        | otherwise -> (reversedLines, sourceFiles, Map.insertWith (<>) key [includedFile] includedFiles)
        where
          includedFile :: FilePath
          includedFile = withoutParentSteps $ T.unpack prerequisite
  where
    targetAndRest :: (Text, Text)
    targetAndRest = T.breakOn " : " line

    rest :: Text
    rest = snd targetAndRest

    target :: Text
    target = withoutOutputDirectory $ fst targetAndRest

    modulePath :: Text
    modulePath = fst $ T.breakOn "." target

    sourceExtension :: Text
    sourceExtension =
      if snd (T.breakOn "." target) == ".o-boot"
        then "hs-boot"
        else "hs"

    key :: (FilePath, Text)
    key = (T.unpack modulePath, sourceExtension)

    withoutOutputDirectory :: Text -> Text
    withoutOutputDirectory path = fromMaybe path $ T.stripPrefix (outputDirectory <> "/") path

-- | Whether a makefile prerequisite is a module's source, literate or
-- not, for the source extension that its target asks for.
isModuleSource :: Text -> Text -> Bool
isModuleSource sourceExtension prerequisite =
  any (`T.isSuffixOf` prerequisite) $
    if sourceExtension == "hs-boot"
      then [".hs-boot", ".lhs-boot"]
      else [".hs", ".lhs"]

isInterfaceFile :: Text -> Bool
isInterfaceFile path = any (`T.isSuffixOf` path) [".hi", ".hi-boot", ".dyn_hi", ".dyn_hi-boot"]

-- | A relative path with each @..@ taken back against the directory
-- before it, as CPP finds a file that a source includes relative to itself.
--
-- Example:
--
--   withoutParentSteps "src/Internal/Data/Vault/ST/../../../../Data/Vault/ST/ST.h"
--   => "src/Data/Vault/ST/ST.h"
--   withoutParentSteps "../include/a.h"
--   => "../include/a.h"
withoutParentSteps :: FilePath -> FilePath
withoutParentSteps = joinPath . reverse . List.foldl' takeParentStep [] . splitDirectories

-- | One component of 'withoutParentSteps', on the kept components in
-- reverse.
takeParentStep :: [FilePath] -> FilePath -> [FilePath]
takeParentStep kept component = case (kept, component) of
  (previous : rest, "..")
    | previous /= ".." -> rest
  _ -> component : kept

-- | Whether a relative path leaves the package or is in its build
-- directory, whose files every compile derivation already gets.
outsidePackageSources :: FilePath -> Bool
outsidePackageSources path = ".." `List.isPrefixOf` path || "dist/" `List.isPrefixOf` path

-- | A module's real source, or else the file at its module path.
sourcePathOf :: Map (FilePath, Text) FilePath -> Module -> FilePath
sourcePathOf sourceFiles module' =
  Map.findWithDefault (pathNoExt module' <> "." <> T.unpack (sourceExt module')) (moduleKey module') sourceFiles

-- | A module's key in the maps of 'remapMakefile': its module path and
-- source extension.
--
-- Example:
--
--   moduleKey (Module False ("Data" :| ["Foo"]))
--   => ("Data/Foo", "hs")
moduleKey :: Module -> (FilePath, Text)
moduleKey module' = (pathNoExt module', sourceExt module')

moduleOf :: (Vertex -> (Module, Module, [Module])) -> Vertex -> Module
moduleOf lookupVertex vertex = case lookupVertex vertex of
  (module', _, _) -> module'

dotted :: Module -> Text
dotted m = T.intercalate "." $ NEL.toList $ moduleName m

-- --------------------------------------------------------------------------
-- Flags
-- --------------------------------------------------------------------------

-- | One of ghc's calls without the modules it lists, since a compile
-- derivation names its own module.
ghcCall :: [Text] -> [Text] -> GhcCall
ghcCall moduleNames callFlags =
  let flags :: [Text]
      flags = filter (`notElem` moduleNames) callFlags
  in GhcCall flags (outputSuffixesOf flags)

-- | The value of a flag that takes one, as its last occurrence gives it,
-- or else the default.
--
-- Example:
--
--   flagValue "-odir" "." ["-odir", "dist/build", "-O"]
--   => "dist/build"
--   flagValue "-osuf" "o" ["-O"]
--   => "o"
flagValue :: Text -> Text -> [Text] -> Text
flagValue name defaultValue flags =
  maybe defaultValue snd $ List.unsnoc [value | (flag, value) <- zip flags (drop 1 flags), flag == name]

-- | The object and interface suffixes of each way that the call writes,
-- with ghc's defaults for the ones that the flags leave out.
outputSuffixesOf :: [Text] -> [OutputSuffixes]
outputSuffixesOf flags =
  OutputSuffixes (flagValue "-osuf" "o" flags) (flagValue "-hisuf" "hi" flags)
    : [ OutputSuffixes (flagValue "-dynosuf" "dyn_o" flags) (flagValue "-dynhisuf" "dyn_hi" flags)
      | "-dynamic-too" `elem` flags
      ]

-- | The flags' include directories in the package: neither absolute nor
-- in the build directory.
--
-- Example:
--
--   packageIncludeDirectories ["-Iinclude", "-Idist/build/autogen", "-I/nix/store/…-zlib-dev/include"]
--   => ["include"]
packageIncludeDirectories :: [Text] -> [FilePath]
packageIncludeDirectories flags =
  [ T.unpack directory
  | flag <- flags
  , Just directory <- [T.stripPrefix "-I" flag]
  , not $ T.null directory
  , not $ "/" `T.isPrefixOf` directory
  , not $ "dist" `T.isPrefixOf` directory
  ]

-- | Whether the flags turn on an extension with splices.
flagsEnableSplices :: [Text] -> Bool
flagsEnableSplices = any (`elem` (("-X" <>) <$> spliceExtensions))

-- | A flag with the store paths that it names as context.
--
-- Example:
--
--   flagWithStoreContext "-I/nix/store/…-zlib-1.3-dev/include"
--   => ContextText "-I/nix/store/…-zlib-1.3-dev/include" {/nix/store/…-zlib-1.3-dev}
flagWithStoreContext :: Text -> ContextText
flagWithStoreContext flag = ContextText flag $ Set.fromList
  [ StringContextElem_Path $ SingleDerivedPath_Opaque path
  | afterPrefix <- drop 1 $ T.splitOn storePrefix flag
  , Right path <- [parsePathFromText storeDir $ storePrefix <> T.takeWhile isStoreNameCharacter afterPrefix]
  ]

-- | The characters of a store path's base name.
isStoreNameCharacter :: Char -> Bool
isStoreNameCharacter character = isAlphaNum character || character `elem` ("+-._?=" :: String)

-- | Whether an absolute path is outside the store.
isOutsideStore :: Text -> Bool
isOutsideStore path = "/" `T.isPrefixOf` path && not (storePrefix `T.isPrefixOf` path)

-- One-shot ghc ignores -j, and RTS options vary with the building
-- machine's core count, which would split the content-addressed cache.
dropParallelFlags :: [Text] -> [Text]
dropParallelFlags = go
  where
    go ("+RTS" : rest) = go $ drop 1 $ dropWhile (/= "-RTS") rest
    go (f : rest) | "-j" `T.isPrefixOf` f && T.all isDigit (T.drop 2 f) = go rest
    go (f : rest) = f : go rest
    go [] = []

-- --------------------------------------------------------------------------
-- Constants
-- --------------------------------------------------------------------------

spliceExtensions :: [Text]
spliceExtensions = ["TemplateHaskell", "QuasiQuotes"]

storePrefix :: Text
storePrefix = T.decodeUtf8 (unStoreDir storeDir) <> "/"
