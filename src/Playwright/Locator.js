export const setNativeProperty_ = target => constructorName => propertyName => value => () =>
  target.evaluate(
    (element, { constructorName, propertyName, value }) => {
      const prototype = globalThis[constructorName].prototype;
      const setter = Object.getOwnPropertyDescriptor(prototype, propertyName).set;
      setter.call(element, value);
    },
    { constructorName, propertyName, value }
  );
