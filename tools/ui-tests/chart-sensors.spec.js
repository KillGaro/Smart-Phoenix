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
  await page.goto('/settings/');
  // The demo replaces window.fetch and serves /api/* from its in-page handler,
  // so a Playwright route cannot intercept those calls. Wrap that demo fetch
  // after initialization and override only /api/info for this test.
  await page.evaluate(() => {
    const demoFetch = window.fetch.bind(window);
    window.__sensorTestInfo = { os: 'windows', sensors: { lhm: 'unavailable' }, devices: [], version: 'test' };
    window.fetch = async (input, init) => {
      const url = new URL(typeof input === 'string' ? input : input.url, location.href);
      if (url.pathname.endsWith('/api/info')) {
        return new Response(JSON.stringify(window.__sensorTestInfo), {
          status: 200, headers: { 'Content-Type': 'application/json' },
        });
      }
      return demoFetch(input, init);
    };
    return loadInfo();
  });
  const port = page.locator('#lhmPort');
  await expect(port).toHaveValue('8085');
  const help = page.locator('#lhmHelp');
  await expect(help).toBeVisible();
  await expect(port).toBeVisible();
  await expect(page.locator('#lhmSetup')).toContainText('8085');
  const status = help.getByRole('status');
  await expect(status).toHaveText('Sensor source unavailable');
  const report = async (os, lhm) => {
    await page.evaluate(async ({ os, lhm }) => {
      window.__sensorTestInfo = { os, sensors: { lhm }, devices: [], version: 'test' };
      await loadInfo();
    }, { os, lhm });
  };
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
