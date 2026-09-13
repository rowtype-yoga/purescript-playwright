module Playwright.Test (test) where

import Prelude

import Control.Promise (Promise, fromAff)
import Effect (Effect)
import Effect.Aff (Aff)
import Playwright.Data (Page)

-- | Register a Playwright test using its isolated page fixture. The runner
-- | awaits the Aff and reports rejected computations as test failures.
test :: String -> (Page -> Aff Unit) -> Effect Unit
test name run = test_ name (fromAff <<< run)

foreign import test_ :: String -> (Page -> Effect (Promise Unit)) -> Effect Unit
