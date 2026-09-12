module Playwright
  ( Browser
  , Page
  , Locator
  , LaunchOptions
  , PageOptions
  , RoleOptions
  , ScreenshotOptions
  , ElementOperation(..)
  , launchChromium
  , close
  , newPage
  , goto
  , locator
  , getByRole
  , click
  , setChecked
  , selectOption
  , screenshot
  , waitForGlobalFunction
  , invokeGlobal
  , perform
  ) where

import Prelude

import Data.Nullable (Nullable)
import Effect (Effect)
import Foreign (Foreign, unsafeToForeign)
import Promise (Promise)

type LaunchOptions =
  { executablePath :: Nullable String
  , args :: Array String
  }

type PageOptions =
  { viewport :: { width :: Int, height :: Int }
  }

type RoleOptions =
  { name :: String
  , exact :: Boolean
  }

type ScreenshotOptions =
  { path :: String
  , fullPage :: Boolean
  }

-- | Operations run synchronously, in order, in one locator evaluation.
-- | Native setters are resolved from the named browser-global constructor's
-- | prototype, bypassing instance overrides installed by UI frameworks.
data ElementOperation
  = SetNativeProperty String String Foreign
  | DispatchEvent String { bubbles :: Boolean }

perform :: Locator -> Array ElementOperation -> Effect (Promise Unit)
perform target operations = performImpl target (map encode operations)
  where
  encode = case _ of
    SetNativeProperty prototypeName propertyName value -> unsafeToForeign
      { operation: "setNativeProperty", prototypeName, propertyName, value }
    DispatchEvent name options -> unsafeToForeign
      { operation: "dispatchEvent", name, options }

foreign import data Browser :: Type
foreign import data Page :: Type
foreign import data Locator :: Type

foreign import launchChromium :: LaunchOptions -> Effect (Promise Browser)
foreign import close :: Browser -> Effect (Promise Unit)
foreign import newPage :: Browser -> PageOptions -> Effect (Promise Page)
foreign import goto :: Page -> String -> Effect (Promise Unit)
foreign import locator :: Page -> String -> Locator
foreign import getByRole :: Page -> String -> RoleOptions -> Locator
foreign import click :: Locator -> Effect (Promise Unit)
foreign import setChecked :: Locator -> Boolean -> Effect (Promise Unit)
foreign import selectOption :: Locator -> String -> Effect (Promise Unit)
foreign import screenshot :: Page -> ScreenshotOptions -> Effect (Promise Unit)
foreign import waitForGlobalFunction :: Page -> String -> Effect (Promise Unit)

-- | Apply a named window function, then each returned function, to successive
-- | argument lists. An empty list of arguments invokes a zero-argument thunk.
-- | The final promise is awaited; remote exceptions reject the operation.
foreign import invokeGlobal :: Page -> String -> Array (Array Foreign) -> Effect (Promise Unit)

foreign import performImpl :: Locator -> Array Foreign -> Effect (Promise Unit)
