module Test.Main where

import Prelude

import Control.Monad.Error.Class (throwError)
import Control.Monad.Except (runExcept)
import Data.Either (Either(..), isLeft)
import Effect (Effect)
import Effect.Aff (Aff, bracket, launchAff_, try)
import Effect.Class (liftEffect)
import Effect.Exception (error)
import Foreign (readBoolean, readInt, unsafeToForeign)
import Playwright as Playwright
import Playwright.Locator as Locator
import Playwright.Route as Route
import Playwright.Data (URL(..))
import Playwright.Test (test)

assert :: String -> Boolean -> Aff Unit
assert message condition = unless condition $ throwError $ error message

assertBrowser :: Playwright.Page -> String -> Aff Unit
assertBrowser page expression = do
  result <- Playwright.evaluate page expression
  assert expression $ runExcept (readBoolean result) == Right true

main :: Effect Unit
main = do
  test "method applications isolate arguments across pages and reusable prefixes" \first ->
    bracket (Playwright.launch Playwright.chromium { args: [] :: Array String }) Playwright.close \browser -> do
      second <- Playwright.newPage browser {}
      let
        firstURL = Playwright.URL "data:text/html,<title>First</title><button onclick=\"document.title='Clicked'\">Apply</button>"
        secondURL = Playwright.URL "data:text/html,<title>Second</title><button onclick=\"document.title='Changed'\">Apply</button>"
        navigateFirst = Playwright.goto first
        firstDestination = navigateFirst firstURL
        firstNavigation = firstDestination {}
        navigateSecond = Playwright.goto second
      void firstNavigation
      void $ navigateSecond secondURL {}
      assert "first page receiver" =<< (eq "First" <$> Playwright.title first)
      assert "second page receiver" =<< (eq "Second" <$> Playwright.title second)
      void $ navigateFirst secondURL {}
      assert "reused receiver prefix takes new arguments" =<< (eq "Second" <$> Playwright.title first)
      void $ firstDestination {}
      assert "reused destination prefix retains its arguments" =<< (eq "First" <$> Playwright.title first)
      let
        findFirst = Locator.locator first
        findSecond = Locator.locator second
        findButton = Locator.getByRole first "button"
      firstButton <- liftEffect $ findFirst (Playwright.Selector "button")
      secondButton <- liftEffect $ findSecond (Playwright.Selector "button")
      firstAgain <- liftEffect $ findFirst (Playwright.Selector "text=Apply")
      byRole <- liftEffect $ findButton { name: "Apply", exact: true }
      byRoleAgain <- liftEffect $ findButton { name: "Apply", exact: false }
      Locator.click firstButton {}
      Locator.click secondButton {}
      Locator.click firstAgain {}
      Locator.click byRole {}
      Locator.click byRoleAgain {}
      assert "locator keeps first receiver" =<< (eq "Clicked" <$> Playwright.title first)
      assert "locator keeps second receiver" =<< (eq "Changed" <$> Playwright.title second)
      void firstNavigation
      assert "repeated completed Aff retains its arguments" =<< (eq "First" <$> Playwright.title first)
      assert "Effect method keeps first receiver" =<< (eq firstURL <$> liftEffect (Playwright.url first))
      assert "Effect method keeps second receiver" =<< (eq secondURL <$> liftEffect (Playwright.url second))

  test "native properties and events remain separately ordered locator actions" \page -> do
    void $ Playwright.goto page (Playwright.URL "data:text/html,<input id='text'><input id='check' type='checkbox'><select><option value='a'>A</option><option value='b'>B</option></select>") {}
    void $ Playwright.evaluate page
      """
      (() => {
        const input = document.querySelector('#text');
        globalThis.events = [];
        Object.defineProperty(input, 'value', {
          get() { return Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').get.call(this); },
          set() { throw new Error('own setter must not run'); }
        });
        document.body.addEventListener('input', event => globalThis.events.push(event.target.value));
      })()
    """
    input <- liftEffect $ Locator.locator page (Playwright.Selector "#text")
    checkbox <- liftEffect $ Locator.getByRole page "checkbox" {}
    select <- liftEffect $ Locator.getByRole page "combobox" {}
    let
      setValue = Locator.setNativeProperty input "HTMLInputElement" "value"
      setChecked = Locator.setChecked checkbox
      selectValue = Locator.selectOption select
    setValue $ unsafeToForeign "first"
    assertBrowser page "document.querySelector('#text').value === 'first' && events.length === 0"
    Locator.dispatchEvent input "input" { bubbles: true }
    setValue $ unsafeToForeign "second"
    assertBrowser page "document.querySelector('#text').value === 'second' && JSON.stringify(events) === '[\"first\"]'"
    Locator.dispatchEvent input "input" { bubbles: true }
    assertBrowser page "JSON.stringify(events) === '[\"first\",\"second\"]'"
    setChecked true {}
    assertBrowser page "document.querySelector('#check').checked"
    setChecked false {}
    assertBrowser page "!document.querySelector('#check').checked"
    selected <- selectValue "b" {}
    assert "selected option result" $ selected == [ "b" ]
    assertBrowser page "document.querySelector('select').value === 'b'"
    selectedAgain <- selectValue "a" {}
    assert "reused option selection" $ selectedAgain == [ "a" ]
    assertBrowser page "document.querySelector('select').value === 'a'"

  test "named effects wait for readiness and await completion or rejection" \page -> do
    void $ Playwright.evaluate page
      """
      (() => {
        globalThis.runEffect = false;
        setTimeout(() => {
          globalThis.runEffect = value => () => new Promise(resolve => {
            setTimeout(() => { document.title = value; resolve(value.length); }, 0);
          });
          globalThis.failEffect = value => () => Promise.reject(new Error(value));
        }, 0);
      })()
    """
    Playwright.waitForGlobalFunction page "runEffect"
    let runEffect = Playwright.evaluateEffect page "runEffect"
    result <- runEffect $ unsafeToForeign "Completed"
    assert "Effect promise result is returned" $ runExcept (readInt result) == Right 9
    assert "Effect promise is awaited" =<< (eq "Completed" <$> Playwright.title page)
    void $ runEffect $ unsafeToForeign "Repeated"
    assert "named Effect prefix is reusable" =<< (eq "Repeated" <$> Playwright.title page)
    failure <- try $ Playwright.evaluateEffect page "failEffect" $ unsafeToForeign "expected rejection"
    assert "browser rejection reaches Aff" $ isLeft failure
    missing <- try $ Playwright.evaluateEffect page "missingEffect" $ unsafeToForeign {}
    assert "missing global reaches Aff" $ isLeft missing

  test "routed requests are answered by the test, or let through" \page -> do
    Route.route page "http://lektor.test/**" \request -> launchAff_ do
      URL address <- Route.requestUrl request # liftEffect
      if address == "http://lektor.test/page" then Route.fulfill request { status: 200, contentType: "text/html", body: "<title>Routed</title><script type=\"module\">import { answer } from \"/answer.js\"; document.title = document.title + \" \" + answer;</script>" }
      else if address == "http://lektor.test/answer.js" then Route.fulfill request { status: 200, contentType: "text/javascript", body: "export const answer = 42;" }
      else Route.continue request
    void $ Playwright.goto page (URL "http://lektor.test/page") {}
    void $ Playwright.waitForFunction page "document.title === 'Routed 42'" {}
    assert "the page and its module came from the routes" =<< (eq "Routed 42" <$> Playwright.title page)
