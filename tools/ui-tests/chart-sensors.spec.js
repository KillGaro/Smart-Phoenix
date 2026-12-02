const { test, expect } = require('@playwright/test');

test('every chart area is painted before the first metric line', async ({ page }) => {
  await page.goto('/panel/');
  const painted = await page.evaluate(async () => {
    const { chart } = await import('/panel/main.js');
    const order = [];
    const context = {
      clearRect() {}, beginPath() {}, moveTo() {}, lineTo() {}, closePath() {},
      createLinearGradient: () => ({ addColorStop() {} }),
      fill: () => order.push('area'),
      stroke: () => order.push(context.strokeStyle),
    };
    const canvas = { clientWidth: 200, clientHeight: 100, getContext: () => context };
    chart(canvas, [
      { data: [78, 79, 78], color: '#ffcc00', max: 100 },
      { data: [80, 77, 80], color: '#00cc00', max: 100 },
    ]);
    return order;
  });
  expect(painted).toEqual(['area', 'area', '#ffcc00', '#00cc00']);
});

test('Pages shows Windows sensor setup and the state reported by the agent', async ({ page }) => {
  let info = { os: 'windows', sensors: { lhm: 'unavailable' }, devices: [], version: 'test' };
  await page.addInitScript((initial) => {
    const nativeFetch = window.fetch.bind(window);
    let inner = nativeFetch, depth = 0;
    window.__sensorInfo = initial;
    Object.defineProperty(window, 'fetch', { configurable: true, get() {
      return (input, init) => {
        const raw = input instanceof Request ? input.url : String(input);
        const path = new URL(raw, location.href).pathname;
        if (!depth && path === '/api/info') return Promise.resolve(Response.json(window.__sensorInfo));
        if (!depth && path === '/api/lan') return Promise.resolve(Response.json({ hosts: [] }));
        depth++;
        try { return inner(input, init); } finally { depth--; }
      };
    }, set(fetcher) { inner = fetcher; } });
  }, info);
  await page.goto('/settings/');
  // The settings bootstrap is asynchronous. Wait for changed() to publish the loaded config
  // into the JSON editor before touching cfg or forcing another info refresh.
  await page.waitForFunction(() => document.getElementById('json')?.value.includes('"pages"'));
  await page.evaluate(() => {
    const editor = document.getElementById('json');
    const config = JSON.parse(editor.value);
    config.libreHardwareMonitorPort = 8085;
    editor.value = JSON.stringify(config);
    document.getElementById('applyJson').click();
  });
  await expect(page.locator('#lhmPort')).toHaveValue('8085');
  await page.evaluate(() => loadInfo());
  const help = page.locator('#lhmHelp');
  await expect(help.locator('#lhmSetup')).toContainText('8085');
  await expect(help.getByRole('status')).toHaveText('Sensor source unavailable');
  const report = async (os, lhm) => {
    info = { os, sensors: { lhm }, devices: [], version: 'test' };
    await page.evaluate((value) => { window.__sensorInfo = value; }, info);
    await page.evaluate(() => loadInfo());
  };
  await report('windows', 'unavailable');
  await expect(help).toBeVisible();
  await expect(help.locator('#lhmSetup')).toContainText('Options › Remote Web Server › Run on port 8085');
  await expect(help.getByRole('link', { name: 'LibreHardwareMonitor' })).toHaveAttribute('href',
    'https://github.com/LibreHardwareMonitor/LibreHardwareMonitor/releases');
  const status = help.getByRole('status');
  await expect(status).toHaveText('Sensor source unavailable');
  await report('windows', 'connected');
  await expect(status).toHaveText('Sensor source connected');
  await report('linux', null);
  await expect(help).toBeHidden();
});

test('the Windows sensor port rejects invalid values and stays set after Save', async ({ page }) => {
  await page.goto('/settings/');
  const port = page.locator('#lhmPort');
  const hint = page.locator('#lhmSetup');
  const save = page.locator('#save');
  const savedPort = () => page.evaluate(async () => (await (await fetch('/api/settings')).json()).libreHardwareMonitorPort);
  await expect(port).toBeVisible();
  await expect(port).toHaveValue('8085');
  const originalPort = await savedPort();

  await port.fill('65536');
  await save.click();
  expect(await port.evaluate(input => input.validity.rangeOverflow)).toBe(true);
  await expect(save).toBeEnabled();
  expect(await savedPort()).toBe(originalPort);

  await port.fill('18085');
  await expect(hint).toContainText('port 18085');
  await save.click();
  await expect(save).toBeDisabled();
  expect(await savedPort()).toBe(18085);
  await page.reload();
  await expect(port).toHaveValue('18085');
  await expect(hint).toContainText('port 18085');
});
