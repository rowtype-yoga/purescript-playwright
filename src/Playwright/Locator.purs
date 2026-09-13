module Playwright.Locator
  ( Locator
  , locator
  , getByRole
  , click
  , setChecked
  , selectOption
  , dispatchEvent
  , setNativeProperty
  ) where

import Prelude

import Control.Promise (Promise, toAffE)
import Effect (Effect)
import Effect.Aff (Aff)
import Foreign (Foreign)
import Playwright.Data (Page, Selector)
import Playwright.Internal (affCall, effCall)
import Playwright.Options (ClickOptions, RoleOptions, SelectOptionOptions, SetCheckedOptions)
import Untagged.Castable (class Castable)

locator :: Page -> Selector -> Effect Locator
locator = effCall "locator" \_ -> locator

getByRole :: forall o. Castable o RoleOptions => Page -> String -> o -> Effect Locator
getByRole = effCall "getByRole" \_ -> getByRole

click :: forall o. Castable o ClickOptions => Locator -> o -> Aff Unit
click = affCall "click" \_ -> click

setChecked :: forall o. Castable o SetCheckedOptions => Locator -> Boolean -> o -> Aff Unit
setChecked = affCall "setChecked" \_ -> setChecked

selectOption :: forall o. Castable o SelectOptionOptions => Locator -> String -> o -> Aff (Array String)
selectOption = affCall "selectOption" \_ -> selectOption

dispatchEvent :: forall r. Locator -> String -> { | r } -> Aff Unit
dispatchEvent = affCall "dispatchEvent" \_ -> dispatchEvent

-- | Invoke the setter from a named DOM constructor's prototype, bypassing an
-- | element's own property descriptor. Event dispatch remains the caller's job.
setNativeProperty :: Locator -> String -> String -> Foreign -> Aff Unit
setNativeProperty target constructorName propertyName value =
  toAffE $ setNativeProperty_ target constructorName propertyName value

foreign import data Locator :: Type

foreign import setNativeProperty_ :: Locator -> String -> String -> Foreign -> Effect (Promise Unit)
