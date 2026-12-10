export const routeImpl = (page, glob, handler) => page.route(glob, (request) => handler(request));

export const fulfillImpl = (request, response) => request.fulfill(response);

export const continueImpl = (request) => request.continue();

export const requestUrlImpl = (request) => request.request().url();
