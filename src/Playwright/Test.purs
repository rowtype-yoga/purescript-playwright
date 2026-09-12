module Playwright.Test (test) where

import Prelude

import Effect (Effect)
import Playwright (Page)
import Promise (Promise)

foreign import test :: String -> (Page -> Effect (Promise Unit)) -> Effect Unit
