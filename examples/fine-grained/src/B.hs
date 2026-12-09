{-# LANGUAGE CPP #-}
-- Reads a `cabal_macros.h` macro, so that its interface records that file:
-- a plan that configures differently from the package's own build makes it
-- compile again.
module B (combined) where

import A (answer)

combined :: Int
#if MIN_VERSION_base(4,0,0)
combined = answer [ 3 ]
#else
combined = answer [ 1 ]
#endif
