/* global exports */

export const exposeBinding_ = x => name => cb => opts => () => {
  return x.exposeBinding(
    name,
    function (info, arg) {
      return cb(info)(arg)()
    },
    opts
  )
}

export const emulateMedia_ = page => options => () => page.emulateMedia(options);

export const waitForGlobalFunction_ = page => name => async () => {
  const handle = await page.waitForFunction(
    name => typeof globalThis[name] === "function",
    name
  );
  await handle.dispose();
};

export const evaluateEffect_ = page => name => argument => () =>
  page.evaluate(
    ({ name, argument }) => globalThis[name](argument)(),
    { name, argument }
  );
