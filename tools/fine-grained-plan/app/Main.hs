-- | Writes the fine-grained plan of one configured package, from inside a
-- Nix build with the @builder-rpc-v0@ system feature: one derivation per
-- module, and one that puts their objects and interfaces where the
-- package's own build restores them. It registers that last derivation
-- as the build's output.
module Main
  ( main
  ) where

import Control.Monad
  ( filterM
  , forM_
  , unless
  )
import Control.Monad.IO.Class (liftIO)
import Data.ByteString qualified as BS
import Data.Char
  ( isAlphaNum
  , isDigit
  , isSpace
  )
import Data.Foldable (toList)
import Data.Graph
  ( Graph
  , Vertex
  , vertices
  )
import Data.List qualified as List
import Data.List.NonEmpty (NonEmpty)
import Data.List.NonEmpty qualified as NEL
import Data.Map (Map)
import Data.Map qualified as Map
import Data.Maybe (fromMaybe)
import Data.Set (Set)
import Data.Set qualified as Set
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import Data.Text.IO qualified as T
import Data.Traversable (for)
import Data.Validation (Validation (..))
import Data.Vector qualified as V
import Distribution.PackageDescription
  ( PackageDescription (dataDir, dataFiles, extraSrcFiles, specVersion)
  , packageDescription
  )
import Distribution.Simple.Glob (matchDirFileGlob)
import Distribution.Simple.PackageDescription (readGenericPackageDescription)
import Distribution.Verbosity qualified as Verbosity
import System.Directory
  ( doesDirectoryExist
  , doesFileExist
  , getCurrentDirectory
  , listDirectory
  , removePathForcibly
  )
import System.Environment
  ( getEnv
  , lookupEnv
  )
import System.Exit (ExitCode (..))
import System.FilePath
  ( joinPath
  , makeRelative
  , normalise
  , splitDirectories
  , takeExtension
  , (</>)
  )
import System.Nix.Derivation (DerivationOutputs)
import System.Nix.DerivedPath
  ( SingleDerivedPath (..)
  , parseSingleDerivedPathLegacy
  )
import System.Nix.Placeholder
  ( createPlaceholder
  , renderPlaceholder
  )
import System.Nix.StorePath
  ( StorePath
  , StorePathName
  , mkStorePathName
  , parsePathFromText
  , storePathToText
  , unStoreDir
  , unStorePathName
  )
import System.Process
  ( callProcess
  , createProcess
  , proc
  , waitForProcess
  )

import Sandstone.CompileModules
  ( CompileOptions (..)
  , ModuleCompileCall (..)
  , ModuleInputs (..)
  , OutputSuffixes (..)
  , WorkingDirectoryEntry (..)
  , shellQuote
  , writeModuleDerivations
  , writeModuleTreeDerivation
  )
import Sandstone.GhcMakefile.Graph
  ( Module (..)
  , pathNoExt
  , sourceExt
  )
import Sandstone.GhcMakefile.Parse (parseMakefile)
import Sandstone.RemoteStore
  ( BuilderRpcM
  , builderStoreConnection
  , registerOutput
  , remoteStoreOps
  , runBuilderRpc
  , storeDir
  )
import Sandstone.StringContext
  ( ContextDerivation (..)
  , ContextText (..)
  , StringContextElem (..)
  , derivedPathText
  , storePathText
  , textWithoutContext
  )
import Sandstone.WriteDerivation
  ( StoreOperations (..)
  , bad
  , bashBuilderScript
  , out
  , outputsFromList
  )

-- --------------------------------------------------------------------------
-- Main
-- --------------------------------------------------------------------------

main :: IO ()
main = do
  inputs <- readInputs
  buildTop <- getEnv "NIX_BUILD_TOP"
  work <- getCurrentDirectory

  setupBuild <- runSetupBuild inputs.buildArguments
  modules
    :: Maybe Modules
    <- case setupBuild of
      CalledGhc arguments -> Just <$> readModules inputs.ghc buildTop arguments
      CalledNoGhc -> pure Nothing

  connection <- builderStoreConnection
  result <- runBuilderRpc connection $ writePlan inputs buildTop work modules
  plan <- either (fail . show) pure result
  T.putStrLn $ "submitted " <> storePathToText storeDir plan <> " as output 'out'"

-- --------------------------------------------------------------------------
-- Types
-- --------------------------------------------------------------------------

-- | What the plan derivation's environment gives.
data Inputs = Inputs
  { ghc :: StorePath
  , bash :: SingleDerivedPath
  , coreutils :: SingleDerivedPath
  , intermediatesSubdir :: Text
  -- ^ The directory of the plan's output that the package's own build
  -- restores as its @dist@.
  , platform :: Text
  , planName :: StorePathName
  -- ^ The name of the derivation that the plan outputs.
  , buildArguments :: [String]
  -- ^ The target and flags of the package's own @Setup build@.
  }

-- | How @Setup build@ ended under the shim, which saves each of ghc's
-- @--make@ calls and compiles nothing.
data SetupBuild
  = CalledGhc (NonEmpty [Text])
  -- ^ The arguments of each call, one way each, in order.
  | CalledNoGhc
  -- ^ A library with no modules of its own, such as one that only
  -- re-exports its sublibraries' modules.

-- | The package's modules, and what compiling them needs, as read from
-- the configured tree.
data Modules = Modules
  { graph :: Graph
  , lookupVertex :: Vertex -> (Module, Module, [Module])
  , calls :: NonEmpty GhcCall
  -- ^ ghc's calls, one way each, in order.
  , outputDirectory :: Text
  , sourceFiles :: Map (FilePath, Text) FilePath
  -- ^ The real source of a module, by module path and source extension.
  , includedFiles :: Map (FilePath, Text) [FilePath]
  -- ^ The package's files that CPP includes into a module.
  , headers :: [FilePath]
  , spliceModules :: Set Module
  , spliceInputs :: [FilePath]
  -- ^ The package's files that a splice can read.
  , sharedDist :: FilePath
  }

-- | One of ghc's calls, as a module's compile derivation repeats it.
data GhcCall = GhcCall
  { flags :: [Text]
  -- ^ Without the call's modules.
  , outputSuffixes :: [OutputSuffixes]
  }

-- --------------------------------------------------------------------------
-- Plan
-- --------------------------------------------------------------------------

readInputs :: IO Inputs
readInputs = do
  ghc <- storePathFromEnvironment "ghc"
  bash <- derivedPathFromEnvironment "bash"
  coreutils <- derivedPathFromEnvironment "coreutils"
  intermediatesSubdir <- T.pack <$> getEnv "intermediatesSubdir"
  platform <- T.pack <$> getEnv "system"
  planName <- planNameFromDerivationName . T.pack =<< getEnv "name"
  buildTarget <- maybe [] words <$> lookupEnv "buildTarget"
  buildFlags <- maybe [] words <$> lookupEnv "buildFlags"

  pure Inputs
    { ghc
    , bash
    , coreutils
    , intermediatesSubdir
    , platform
    , planName
    , buildArguments = buildTarget <> buildFlags
    }

runSetupBuild :: [String] -> IO SetupBuild
runSetupBuild buildArguments = do
  (_, _, _, process) <- createProcess $ proc "./Setup" ("build" : buildArguments)
  code <- waitForProcess process
  saved <- savedGhcCalls 0

  case (NEL.nonEmpty saved, code) of
    (Just calls, _) -> pure $ CalledGhc calls
    (Nothing, ExitSuccess) -> pure CalledNoGhc
    (Nothing, ExitFailure _) -> fail $ "Setup build failed before it called ghc, with " <> show code

-- | Reads the module graph with @ghc -M@, run with the flags of ghc's
-- call, and the package's files that compiling the modules needs.
readModules :: StorePath -> FilePath -> NonEmpty [Text] -> IO Modules
readModules ghc buildTop arguments = do
  let callFlags :: NonEmpty [Text]
      callFlags = dropParallelFlags . List.delete "--make" <$> arguments

      firstFlags :: [Text]
      firstFlags = NEL.head callFlags

      outputDirectory :: Text
      outputDirectory = flagValue "-odir" "." firstFlags

      makefilePath :: FilePath
      makefilePath = buildTop </> "module-graph.mk"

  initInplaceDatabase ghc
  callProcess (ghcProgram ghc "ghc") $
    ["-M", "-include-cpp-deps", "-dep-makefile", makefilePath] <> (T.unpack <$> firstFlags)

  (makefile, sourceFiles, includedFiles) <- remapMakefile outputDirectory <$> T.readFile makefilePath
  (graph, lookupVertex) <- case parseMakefile makefile of
    Failure errors -> fail $ show errors
    Success parsed -> pure parsed

  let modules :: [Module]
      modules = moduleOf lookupVertex <$> vertices graph

      calls :: NonEmpty GhcCall
      calls = ghcCall (dotted <$> modules) <$> callFlags

      firstCall :: GhcCall
      firstCall = NEL.head calls

  headers <- includeDirectoryHeaders $ packageIncludeDirectories firstCall.flags
  spliceModules <- modulesWithSplices firstCall.flags sourceFiles modules
  spliceInputs <- packageSpliceInputs
  sharedDist <- sharedDistDirectory buildTop sourceFiles

  pure Modules
    { graph
    , lookupVertex
    , calls
    , outputDirectory
    , sourceFiles
    , includedFiles
    , headers
    , spliceModules
    , spliceInputs
    , sharedDist
    }

-- | Writes the plan's derivations and registers the last one, which
-- places the module tree, as the build's output.
writePlan :: Inputs -> FilePath -> FilePath -> Maybe Modules -> BuilderRpcM StorePath
writePlan inputs buildTop work modules = do
  trees <- for (toList modules) $ writeModuleTree inputs buildTop work
  plan <- insertDerivationOrFail $ placementDerivation inputs trees
  registerOutput plan out
  pure plan

-- | Writes one compile derivation per module, and the derivation that
-- collects their objects and interfaces into one tree.
writeModuleTree :: Inputs -> FilePath -> FilePath -> Modules -> BuilderRpcM SingleDerivedPath
writeModuleTree inputs buildTop work modules = do
  calls <- for modules.calls $ \call ->
    ModuleCompileCall <$> storedFlags call.flags <*> pure call.outputSuffixes
  dist <- insertFileOrFail modules.sharedDist "dist"
  headerEntries <- listedFilesEntry work "headers" modules.headers
  spliceEntries <- listedFilesEntry work "splice-inputs" modules.spliceInputs
  includedEntries <- for modules.includedFiles $ listedFilesEntry work "included-files"

  let entries :: [WorkingDirectoryEntry]
      entries = WorkingDirectoryEntry "dist" (SingleDerivedPath_Opaque dist) "" : headerEntries

      options :: CompileOptions
      options = compileOptions inputs (T.pack $ makeRelative buildTop work) modules (toList calls) entries

      inputsOf :: Module -> ModuleInputs
      inputsOf = moduleInputsOf modules.spliceModules spliceEntries includedEntries

      treeName :: StorePathName
      treeName = bad $ unStorePathName inputs.planName <> "-modules"

  memo <- writeModuleDerivations
    (liftIO . T.putStrLn)
    storeDir
    remoteStoreOps
    options
    work
    (sourcePathOf modules.sourceFiles)
    inputsOf
    modules.graph
    modules.lookupVertex
  tree <- writeModuleTreeDerivation storeDir remoteStoreOps options treeName memo
  pure $ SingleDerivedPath_Built (SingleDerivedPath_Opaque tree) out

-- | Compile each module with ghc's calls, in the working directory that
-- the plan configured, relative to the build directory. Flags with
-- absolute paths into that directory then find the same files.
compileOptions
  :: Inputs
  -> Text
  -> Modules
  -> [ModuleCompileCall]
  -> [WorkingDirectoryEntry]
  -> CompileOptions
compileOptions inputs workingDirectory modules calls entries = CompileOptions
  { ghcPath = SingleDerivedPath_Opaque inputs.ghc
  , bashPath = inputs.bash
  , coreutilsPath = inputs.coreutils
  , buildPlatform = inputs.platform
  , moduleCompileCalls = calls
  , workingDirectory
  , outputDirectory = modules.outputDirectory
  , flagInputs = []
  , toolPaths = []
  , workingDirectoryEntries = entries
  -- No substituter has these outputs, and Nix would ask each one.
  , allowSubstitutes = False
  }

-- | A module with splices runs code of the modules that it imports and
-- can read any file of the package. Other modules don't get those files,
-- so editing one compiles only the modules with splices again.
moduleInputsOf
  :: Set Module
  -> [WorkingDirectoryEntry]
  -> Map (FilePath, Text) [WorkingDirectoryEntry]
  -> Module
  -> ModuleInputs
moduleInputsOf spliceModules spliceEntries includedEntries module'
  | Set.member module' spliceModules = ModuleInputs
      { externalInterfaces = []
      , moduleEntries = spliceEntries <> included
      , runsImportedCode = True
      }
  | otherwise = ModuleInputs
      { externalInterfaces = []
      , moduleEntries = included
      , runsImportedCode = False
      }
  where
    included :: [WorkingDirectoryEntry]
    included = Map.findWithDefault [] (moduleKey module') includedEntries

-- | The plan's output: the module tree, if there is one, where the
-- package's own build restores it.
placementDerivation :: Inputs -> [SingleDerivedPath] -> ContextDerivation DerivationOutputs
placementDerivation inputs trees = ContextDerivation
  { contextDerivationName = inputs.planName
  , contextDerivationOutputs = outputsFromList [out]
  , contextDerivationPlatform = inputs.platform
  , contextDerivationBuilder = derivedPathText storeDir inputs.bash <> "/bin/bash"
  , contextDerivationArgs = V.fromList $
      [ "-c"
      , bashBuilderScript
          [ "set -eu"
          , textWithoutContext $ "mkdir -p " <> buildDirectory
          , textWithoutContext $ "for tree in \"$@\"; do cp -r --no-preserve=mode \"$tree\"/. " <> buildDirectory <> "/; done"
          ]
      , "place"
      ]
      <> (derivedPathText storeDir <$> trees)
  , contextDerivationEnv = Map.fromList
      [ ("out", textWithoutContext $ renderPlaceholder $ createPlaceholder out)
      , ("PATH", derivedPathText storeDir inputs.coreutils <> "/bin")
      ]
  }
  where
    buildDirectory :: Text
    buildDirectory = "\"$out\"/" <> shellQuote (inputs.intermediatesSubdir <> "/build")

-- | The flags with the store paths that they name as context. Cabal
-- writes the dependencies' package database outside the store, so it
-- goes into the store first, with its references scanned.
storedFlags :: [Text] -> BuilderRpcM [ContextText]
storedFlags = \case
  "-package-db" : database : rest
    | isOutsideStore database -> do
        stored <- insertFileOrFail (T.unpack database) "package.conf.d"
        (["-package-db", storePathText storeDir stored] <>) <$> storedFlags rest
  flag : rest -> (flagWithStoreContext flag :) <$> storedFlags rest
  [] -> pure []

insertFileOrFail :: FilePath -> Text -> BuilderRpcM StorePath
insertFileOrFail path name =
  either (fail . ((path <> ": ") <>) . show) pure =<< insertFileFromPath remoteStoreOps path name

insertDerivationOrFail :: ContextDerivation DerivationOutputs -> BuilderRpcM StorePath
insertDerivationOrFail derivation =
  either (fail . show) pure =<< insertDerivation remoteStoreOps derivation

-- | One working directory entry with the listed files of the package at
-- their own paths, or none for no files.
listedFilesEntry :: FilePath -> Text -> [FilePath] -> BuilderRpcM [WorkingDirectoryEntry]
listedFilesEntry work name = \case
  [] -> pure []
  files -> do
    stored <- either (fail . show) pure =<< insertDirectoryWithListedFiles remoteStoreOps work files name
    pure [WorkingDirectoryEntry "." (SingleDerivedPath_Opaque stored) ""]

storePathFromEnvironment :: String -> IO StorePath
storePathFromEnvironment variable =
  either (fail . show) pure . parsePathFromText storeDir . T.pack =<< getEnv variable

-- | A derivation's output as the plan derivation names it: the
-- derivation, @!@, and the output's name.
derivedPathFromEnvironment :: String -> IO SingleDerivedPath
derivedPathFromEnvironment variable =
  either (fail . show) pure . parseSingleDerivedPathLegacy storeDir . T.pack =<< getEnv variable

-- | The name of the derivation that the plan outputs. The plan is named
-- after it, with @.drv@ appended, because its output is a derivation.
--
-- Example:
--
--   planNameFromDerivationName "frontend-0.1.0.0-intermediates.drv"
--   => frontend-0.1.0.0-intermediates
planNameFromDerivationName :: Text -> IO StorePathName
planNameFromDerivationName name = case T.stripSuffix ".drv" name of
  Nothing -> fail $ "the plan derivation's name must end in .drv, because its output is a derivation: " <> show name
  Just planName -> either (fail . show) pure $ mkStorePathName planName

-- | The calls that the shim saved, from the given number on.
savedGhcCalls :: Int -> IO [[Text]]
savedGhcCalls call = do
  let file :: FilePath
      file = ghcArgumentsFile call

  exists <- doesFileExist file
  if exists
    then (:) . argumentsFromDump <$> BS.readFile file <*> savedGhcCalls (call + 1)
    else pure []

-- | The shim writes each argument followed by a NUL byte.
argumentsFromDump :: BS.ByteString -> [Text]
argumentsFromDump = fmap T.decodeUtf8 . filter (not . BS.null) . BS.split 0

-- | Where the shim saves a call, in the configured tree.
--
-- Example:
--
--   ghcArgumentsFile 1
--   => "ghc-args-1.bin"
ghcArgumentsFile :: Int -> FilePath
ghcArgumentsFile call = "ghc-args-" <> show call <> ".bin"

-- | The flags name the package's in-place database, which Setup creates
-- only when it registers a component, and ghc stops when it's missing.
initInplaceDatabase :: StorePath -> IO ()
initInplaceDatabase ghc = do
  exists <- doesDirectoryExist inplaceDatabase
  unless exists $
    callProcess (ghcProgram ghc "ghc-pkg") ["init", inplaceDatabase]

-- | A program of the compiler. Plans run only for the build platform, so
-- its programs have no target prefix.
ghcProgram :: StorePath -> FilePath -> FilePath
ghcProgram ghc program = T.unpack (storePathToText storeDir ghc) </> "bin" </> program

-- --------------------------------------------------------------------------
-- Package files
-- --------------------------------------------------------------------------

-- | The C headers in the package's own include directories. A foreign
-- import's C stub can include one, and ghc -M doesn't report it.
includeDirectoryHeaders :: [FilePath] -> IO [FilePath]
includeDirectoryHeaders directories = do
  files <- concat <$> traverse filesBelow directories
  pure $ List.nub $ filter ((== ".h") . takeExtension) files

-- | The modules that can run splices: all of them when the flags turn on
-- an extension with splices, or else those whose pragmas do.
modulesWithSplices :: [Text] -> Map (FilePath, Text) FilePath -> [Module] -> IO (Set Module)
modulesWithSplices flags sourceFiles modules
  | flagsEnableSplices flags = pure $ Set.fromList modules
  | otherwise = fmap Set.fromList $ flip filterM modules $ \module' ->
      sourceEnablesSplices . T.decodeUtf8Lenient <$> BS.readFile (sourcePathOf sourceFiles module')

-- | The package's files that a splice can read: the ones that its cabal
-- file states, and its other files that aren't Haskell sources.
packageSpliceInputs :: IO [FilePath]
packageSpliceInputs = do
  stated <- packageExtraFiles "."
  others <- nonHaskellFilesBelow "."
  pure $ List.nub $ normalise <$> stated <> others

-- | A copy of @dist@ without the sources that preprocessors wrote there.
-- Every compile derivation gets it, for the files that the flags name,
-- and each gets its own module's source, so that an edit of one
-- preprocessed source doesn't compile every module again.
sharedDistDirectory :: FilePath -> Map (FilePath, Text) FilePath -> IO FilePath
sharedDistDirectory buildTop sourceFiles = do
  let sharedDist :: FilePath
      sharedDist = buildTop </> "shared-dist"

      generatedSources :: [FilePath]
      generatedSources =
        [ generated
        | source <- Map.elems sourceFiles
        , Just generated <- [List.stripPrefix "dist/" $ normalise source]
        ]

  callProcess "cp" ["-rT", "--no-preserve=mode", "dist", sharedDist]
  forM_ generatedSources $ \generated ->
    removePathForcibly $ sharedDist </> generated
  pure sharedDist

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
--   => [("language", "TemplateHaskell ")]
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

-- | The files that the package's cabal file states under
-- @extra-source-files@ and @data-files@.
packageExtraFiles :: FilePath -> IO [FilePath]
packageExtraFiles work = do
  entries <- listDirectory work
  cabalFile <- case filter (".cabal" `List.isSuffixOf`) entries of
    [one] -> pure one
    named -> fail $ "expected one .cabal file in the configured tree, found: " <> show named

  pd <- packageDescription <$> readGenericPackageDescription Verbosity.silent (work </> cabalFile)

  let expand :: FilePath -> FilePath -> IO [FilePath]
      expand = matchDirFileGlob Verbosity.silent (specVersion pd)

      dataBase :: FilePath
      dataBase = dataDir pd

  sources <- concat <$> traverse (expand work) (extraSrcFiles pd)
  dat <-
    if null dataBase
    then concat <$> traverse (expand work) (dataFiles pd)
    else map (dataBase </>) . concat <$> traverse (expand (work </> dataBase)) (dataFiles pd)

  pure $ List.nub $ sources <> dat

-- | The package's files below a directory that aren't Haskell sources.
nonHaskellFilesBelow :: FilePath -> IO [FilePath]
nonHaskellFilesBelow directory =
  filter ((`notElem` haskellSourceExtensions) . takeExtension) <$> filesBelow directory

-- | The files below a directory, without build directories and hidden
-- ones, or none when the directory doesn't exist.
filesBelow :: FilePath -> IO [FilePath]
filesBelow directory = do
  exists <- doesDirectoryExist directory
  if exists
    then do
      entries <- listDirectory directory
      fmap concat $ for entries $ \entry -> do
        let path :: FilePath
            path = normalise $ directory </> entry

        isDirectory <- doesDirectoryExist path
        if isDirectory && skippedDirectory entry
          then pure []
          else if isDirectory
            then filesBelow path
            else pure [path]
    else pure []

-- | Build directories and hidden ones hold no files of the package.
skippedDirectory :: FilePath -> Bool
skippedDirectory name = name `elem` ["dist", "dist-newstyle"] || "." `List.isPrefixOf` name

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

inplaceDatabase :: FilePath
inplaceDatabase = "dist/package.conf.inplace"

spliceExtensions :: [Text]
spliceExtensions = ["TemplateHaskell", "QuasiQuotes"]

haskellSourceExtensions :: [String]
haskellSourceExtensions = [".hs", ".lhs", ".hsc", ".chs", ".x", ".y", ".hs-boot", ".lhs-boot", ".hsig"]

storePrefix :: Text
storePrefix = T.decodeUtf8 (unStoreDir storeDir) <> "/"
