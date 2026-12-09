-- | Checks the plan tool's pure helpers against their examples and the
-- package shapes that broke plans before.
module Main
  ( main
  ) where

import Control.Monad
  ( forM_
  , unless
  )
import Data.Map qualified as Map
import Data.Text (Text)
import System.Exit (exitFailure)

import Sandstone.CompileModules (OutputSuffixes (..))

import FineGrainedPlan
  ( flagValue
  , outputSuffixesOf
  , packageIncludeDirectories
  , remapMakefile
  , sourceEnablesSplices
  , sourcePragmas
  , withoutParentSteps
  )

main :: IO ()
main = do
  let failed :: [String]
      failed = [name | (name, holds) <- checks, not holds]

  forM_ failed $ \name ->
    putStrLn $ "failed: " <> name
  unless (null failed) exitFailure

checks :: [(String, Bool)]
checks =
  [ ( "an include path's parent steps resolve against its directories"
    , withoutParentSteps "src/Internal/Data/Vault/ST/../../../../Data/Vault/ST/ST.h" == "src/Data/Vault/ST/ST.h"
    )
  , ( "a parent step that leaves the package stays"
    , withoutParentSteps "../include/a.h" == "../include/a.h"
    )
  , ( "a flag's last value wins"
    , flagValue "-odir" "." ["-odir", "a", "-odir", "dist/build"] == "dist/build"
    )
  , ( "a missing flag takes its default"
    , flagValue "-osuf" "o" ["-O"] == "o"
    )
  , ( "the vanilla call writes both ways with -dynamic-too"
    , outputSuffixesOf ["-dynamic-too"] == [OutputSuffixes "o" "hi", OutputSuffixes "dyn_o" "dyn_hi"]
    )
  , ( "the profiling call writes its own suffixes"
    , outputSuffixesOf ["-prof", "-osuf", "p_o", "-hisuf", "p_hi"] == [OutputSuffixes "p_o" "p_hi"]
    )
  , ( "only the package's own include directories count"
    , packageIncludeDirectories ["-Iinclude", "-Idist/build/autogen", "-I/nix/store/zlib-dev/include", "-I"] == ["include"]
    )
  , ( "a source's pragmas come out by name"
    , sourcePragmas "{-# LANGUAGE CPP #-}\n{-# OPTIONS_GHC -Wall #-}\nmodule A where" == [("language", " CPP "), ("options_ghc", " -Wall ")]
    )
  , ( "a source without pragmas has none"
    , null $ sourcePragmas "module A where"
    )
  , ( "a LANGUAGE pragma turns on splices"
    , sourceEnablesSplices "{-# LANGUAGE CPP, TemplateHaskell #-}\nmodule A where"
    )
  , ( "an OPTIONS_GHC pragma turns on splices"
    , sourceEnablesSplices "{-# OPTIONS_GHC -XQuasiQuotes #-}\nmodule A where"
    )
  , ( "a source without such a pragma runs no splices"
    , not $ sourceEnablesSplices "{-# LANGUAGE CPP #-}\nmodule A where"
    )
  , ( "the makefile's paths become module paths"
    , remappedMakefile == "A.o : A.hs\nB.o : B.hs\nB.o : A.hi\n"
    )
  , ( "a module's real source is kept, a literate one included"
    , remappedSources == Map.fromList [(("A", "hs"), "src/A.hs"), (("B", "hs"), "src/B.lhs")]
    )
  , ( "an included file is kept under its module, without parent steps"
    , remappedIncludes == Map.fromList [(("A", "hs"), ["include/a.h"])]
    )
  ]

remappedMakefile :: Text
remappedMakefile = case remapMakefile "dist/build" makefile of
  (remapped, _, _) -> remapped

remappedSources :: Map.Map (FilePath, Text) FilePath
remappedSources = case remapMakefile "dist/build" makefile of
  (_, sources, _) -> sources

remappedIncludes :: Map.Map (FilePath, Text) [FilePath]
remappedIncludes = case remapMakefile "dist/build" makefile of
  (_, _, includes) -> includes

-- | What @ghc -M -include-cpp-deps@ writes for two modules: A includes a
-- header through a parent step and a system header, and B is literate.
makefile :: Text
makefile = mconcat
  [ "dist/build/A.o : src/A.hs\n"
  , "dist/build/A.o : src/../include/a.h\n"
  , "dist/build/A.o : /usr/include/stdio.h\n"
  , "dist/build/B.o : src/B.lhs\n"
  , "dist/build/B.o : dist/build/A.hi\n"
  ]
