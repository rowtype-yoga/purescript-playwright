module Playwright.Locator
  ( Locator
  , Box
  , locator
  , within
  , getByRole
  , first
  , last
  , nth
  , count
  , click
  , dblclick
  , hover
  , fill
  , press
  , pressSequentially
  , focus
  , innerText
  , inputValue
  , getAttribute
  , isVisible
  , boundingBox
  , waitFor
  , evaluate
  , selectText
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
import Literals.Null (Null)
import Playwright.Data (Page, Selector)
import Playwright.Internal (affCall, effCall)
import Playwright.Options (ClickOptions, HoverOptions, RoleOptions, SelectOptionOptions, SetCheckedOptions, WaitForSelectorOptions)
import Untagged.Castable (class Castable)
import Untagged.Union (type (|+|))

-- | Where an element is on the page, in CSS pixels.
type Box = { x :: Number, y :: Number, width :: Number, height :: Number }

locator :: Page -> Selector -> Effect Locator
locator = effCall "locator" \_ -> locator

-- | The elements matching the selector inside the located ones.
within :: Locator -> Selector -> Effect Locator
within = effCall "locator" \_ -> within

getByRole :: forall o. Castable o RoleOptions => Page -> String -> o -> Effect Locator
getByRole = effCall "getByRole" \_ -> getByRole

first :: Locator -> Effect Locator
first = effCall "first" \_ -> first

last :: Locator -> Effect Locator
last = effCall "last" \_ -> last

-- | The `n`th match, counting from 0.
nth :: Locator -> Int -> Effect Locator
nth = effCall "nth" \_ -> nth

-- | How many elements match right now, without waiting.
count :: Locator -> Aff Int
count = affCall "count" \_ -> count

click :: forall o. Castable o ClickOptions => Locator -> o -> Aff Unit
click = affCall "click" \_ -> click

dblclick :: forall o. Castable o ClickOptions => Locator -> o -> Aff Unit
dblclick = affCall "dblclick" \_ -> dblclick

hover :: forall o. Castable o HoverOptions => Locator -> o -> Aff Unit
hover = affCall "hover" \_ -> hover

-- | Replaces the field's value, as if typed at once.
fill :: Locator -> String -> Aff Unit
fill = affCall "fill" \_ -> fill

-- | One key or chord, such as `Enter` or `Meta+b`, pressed with the element focused.
press :: Locator -> String -> Aff Unit
press = affCall "press" \_ -> press

-- | Types the text key by key into the focused element.
pressSequentially :: Locator -> String -> Aff Unit
pressSequentially = affCall "pressSequentially" \_ -> pressSequentially

focus :: Locator -> Aff Unit
focus = affCall "focus" \_ -> focus

innerText :: Locator -> Aff String
innerText = affCall "innerText" \_ -> innerText

inputValue :: Locator -> Aff String
inputValue = affCall "inputValue" \_ -> inputValue

getAttribute :: Locator -> String -> Aff (Null |+| String)
getAttribute = affCall "getAttribute" \_ -> getAttribute

isVisible :: Locator -> Aff Boolean
isVisible = affCall "isVisible" \_ -> isVisible

boundingBox :: Locator -> Aff (Null |+| Box)
boundingBox = affCall "boundingBox" \_ -> boundingBox

-- | Waits until the element is attached, visible, hidden or detached, as `state` asks.
waitFor :: forall o. Castable o WaitForSelectorOptions => Locator -> o -> Aff Unit
waitFor = affCall "waitFor" \_ -> waitFor

-- | Runs the function (as source, e.g. `element => element.offsetTop`) on the element in the page.
evaluate :: Locator -> String -> Aff Foreign
evaluate = affCall "evaluate" \_ -> evaluate

-- | Selects all of the element's text, as a triple click would.
selectText :: Locator -> Aff Unit
selectText = affCall "selectText" \_ -> selectText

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
