globalThis.readFixture = async (key, credentials) => {
  const config = await fetch('/fixture-config.json').then(response => response.json());
  const routes = {
    allow: config.api + '/allow',
    cors: config.api + '/cors',
    csp: config.blocked + '/read',
    set: config.api + '/demo/set',
    check: config.api + '/demo/check',
  };
  try {
    const response = await fetch(routes[key], { credentials });
    return response.ok ? response.text() : 'HTTP ' + response.status;
  } catch {
    return 'Tarayici erisimi reddetti';
  }
};
