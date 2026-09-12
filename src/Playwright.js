import { chromium } from '@playwright/test';

export const launchChromium = options => () => chromium.launch({
  executablePath: options.executablePath === null ? undefined : options.executablePath,
  args: options.args,
});
export const close = browser => () => browser.close();
export const newPage = browser => options => () => browser.newPage(options);
export const goto = page => url => () => page.goto(url).then(() => {});
export const locator = page => selector => page.locator(selector);
export const getByRole = page => role => options => page.getByRole(role, options);
export const click = target => () => target.click();
export const setChecked = target => checked => () => target.setChecked(checked);
export const selectOption = target => value => () => target.selectOption(value).then(() => {});
export const screenshot = page => options => () => page.screenshot(options).then(() => {});
export const waitForGlobalFunction = page => name => () => page.waitForFunction(
  name => typeof window[name] === 'function', name,
).then(() => {});

export const invokeGlobal = page => name => applications => () => page.evaluate(
  ({ name, applications }) => {
    let receiver = window;
    let result = receiver[name];
    for (const args of applications) {
      result = result.apply(receiver, args);
      receiver = undefined;
    }
    return result;
  }, { name, applications },
).then(() => {});

export const performImpl = target => operations => () => target.evaluate(
  (element, operations) => {
    for (const operation of operations) {
      switch (operation.operation) {
        case 'setNativeProperty': {
          const prototype = window[operation.prototypeName].prototype;
          Object.getOwnPropertyDescriptor(prototype, operation.propertyName).set.call(element, operation.value);
          break;
        }
        case 'dispatchEvent':
          element.dispatchEvent(new Event(operation.name, operation.options));
          break;
        default:
          throw new Error(`Unknown element operation: ${operation.operation}`);
      }
    }
  }, operations,
);
