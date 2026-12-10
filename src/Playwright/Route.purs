-- | Answering a page's requests from the test instead of the network: a script the page imports,
-- | an API that isn't there.
-- |
-- |     route page "**/runtime.js" \request -> launchAff_ (fulfill request { status: 200, contentType: "text/javascript", body: "export const answer = 42;" })
module Playwright.Route
  ( Route
  , Fulfilled
  , route
  , fulfill
  , continue
  , requestUrl
  ) where

import Prelude

import Control.Promise (Promise, toAffE)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, mkEffectFn1, runEffectFn1, runEffectFn2, runEffectFn3)
import Playwright.Data (Page, URL(..))

-- | A request the page made to a routed URL, waiting for an answer.
foreign import data Route :: Type

-- | What a routed request is answered with.
type Fulfilled = { status :: Int, contentType :: String, body :: String }

-- | From now on, the page's requests to URLs matching the glob (`**/api/*`) go to the handler,
-- | which answers each with `fulfill` or lets it through with `continue`.
route :: Page -> String -> (Route -> Effect Unit) -> Aff Unit
route page glob handler = toAffE (runEffectFn3 routeImpl page glob (mkEffectFn1 handler))

foreign import routeImpl :: EffectFn3 Page String (EffectFn1 Route Unit) (Promise Unit)

fulfill :: Route -> Fulfilled -> Aff Unit
fulfill request response = toAffE (runEffectFn2 fulfillImpl request response)

foreign import fulfillImpl :: EffectFn2 Route Fulfilled (Promise Unit)

-- | The request goes to the network after all.
continue :: Route -> Aff Unit
continue request = toAffE (runEffectFn1 continueImpl request)

foreign import continueImpl :: EffectFn1 Route (Promise Unit)

requestUrl :: Route -> Effect URL
requestUrl request = runEffectFn1 requestUrlImpl request <#> URL

foreign import requestUrlImpl :: EffectFn1 Route String
