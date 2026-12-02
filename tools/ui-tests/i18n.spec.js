const { test, expect } = require('@playwright/test');

test('only English and Russian are offered, and unsupported system locales fall back safely', async ({ page }) => {
  await page.goto('/panel/');
  const result = await page.evaluate(() => {
    const i = window.SmartPhoenixI18n;
    const select = document.createElement('select');
    i.populateSelect(select, false);
    const options = [...select.options].map(option => option.value);
    const unsupported = ['ar', 'de', 'tr', 'vi', 'pt-BR', 'el', 'zh-TW', 'in'].map(locale => i.resolveLang(locale));
    i.setLang('ru');
    const russian = { lang: i.getLang(), locale: i.getLocale(), htmlLang: document.documentElement.lang, direction: document.documentElement.dir };
    i.setLang('en');
    return { options, unsupported, russian };
  });
  expect(result.options).toEqual(['en', 'ru']);
  expect(result.unsupported).toEqual(Array(8).fill('en'));
  expect(result.russian).toEqual({ lang: 'ru', locale: 'ru-RU', htmlLang: 'ru', direction: 'ltr' });
});

test('all shared dictionaries contain only the supported languages', async ({ page }) => {
  await page.goto('/panel/');
  const keys = await page.evaluate(() => {
    const i = window.SmartPhoenixI18n;
    return Object.fromEntries(['STRINGS', 'CATALOG', 'PANEL'].map(name => [name, Object.keys(i[name]).sort()]));
  });
  expect(keys.STRINGS).toEqual(['en', 'ru']);
  for (const [name, languages] of Object.entries(keys)) {
    expect(languages.every(code => code === 'en' || code === 'ru'), name).toBe(true);
  }
});

test('the Russian dictionary covers English keys and preserves placeholders', async ({ page }) => {
  await page.goto('/panel/');
  const result = await page.evaluate(() => {
    const { STRINGS } = window.SmartPhoenixI18n, en = STRINGS.en, ru = STRINGS.ru;
    const missing = Object.keys(en).filter(key => typeof ru[key] !== 'string' || !ru[key].trim());
    const slots = value => (value.match(/\{[\w.]+\}/g) || []).sort().join();
    const changed = Object.keys(en).filter(key => typeof ru[key] === 'string' && slots(ru[key]) !== slots(en[key]));
    return { missing, changed };
  });
  expect(result.missing).toEqual([]);
  expect(result.changed).toEqual([]);
});

test('the Russian widget catalog translates known entries and leaves unknown entries in English', async ({ page }) => {
  await page.goto('/panel/');
  const result = await page.evaluate(() => {
    const i = window.SmartPhoenixI18n;
    i.setLang('ru');
    const translated = i.tc('Clock'), untouched = i.tc('not in the catalog');
    i.setLang('en');
    return { translated, untouched, english: i.tc('Clock') };
  });
  expect(result.translated).not.toBe('Clock');
  expect(result.translated).toMatch(/[А-Яа-яЁё]/);
  expect(result.untouched).toBe('not in the catalog');
  expect(result.english).toBe('Clock');
});

test('i18n.js does not define duplicate keys in supported dictionaries', () => {
  const fs = require('fs'), path = require('path');
  const lines = fs.readFileSync(path.join(__dirname, '..', '..', 'android', 'app', 'src', 'main', 'assets', 'www', 'i18n.js'), 'utf8').split('\n');
  const TABLE = /^ {2}const ([A-Z_]+) = \{\s*$/;
  const NAME = String.raw`'(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*"|[A-Za-z_$][\w$]*`;
  const BLOCK = new RegExp(String.raw`^ {4}(${NAME}):\s*\{\s*$`);
  const KEY = new RegExp(String.raw`^ {6}(${NAME}):`);
  const name = token => (/^['"]/.test(token) ? Function(`"use strict"; return (${token});`)() : token);
  const dupes = [], spaces = new Map();
  let table = null, block = null;
  lines.forEach((line, i) => {
    const tb = TABLE.exec(line);
    if (tb) { table = tb[1] === 'EXTRA' ? 'STRINGS' : tb[1]; block = null; return; }
    const b = BLOCK.exec(line);
    if (b) {
      block = `${table} ${name(b[1])}`;
      if (['STRINGS en', 'STRINGS ru', 'CATALOG en', 'CATALOG ru'].includes(block)) {
        if (!spaces.has(block)) spaces.set(block, new Map());
      } else block = null;
      return;
    }
    const k = block && KEY.exec(line);
    if (!k) return;
    const key = name(k[1]), seen = spaces.get(block);
    if (seen.has(key)) dupes.push(`${block} ${k[1]} (lines ${seen.get(key)} and ${i + 1})`);
    else seen.set(key, i + 1);
  });
  expect(spaces.has('STRINGS en')).toBe(true);
  expect(spaces.has('STRINGS ru')).toBe(true);
  expect(dupes).toEqual([]);
});

test('translations preserve literal dollar tokens in session names', async ({ page }) => {
  await page.goto('/panel/');
  const result = await page.evaluate(() => {
    const i = window.SmartPhoenixI18n;
    i.setLang('en');
    return ['Build', 'Budget $&', '$$', '$`', "$'", '', 0, null].map(name => i.t('panel.sessionFinished', { name }));
  });
  expect(result).toEqual(['Build finished', 'Budget $& finished', '$$ finished', '$` finished', "$' finished", ' finished', '0 finished', ' finished']);
});

test('both settings language selectors stay in sync and Revert restores the saved language', async ({ page }) => {
  await page.goto('/panel/');
  await page.evaluate(async () => {
    localStorage.clear();
    const config = await (await fetch('/api/settings')).json();
    config.display.language = 'en';
    config.controls.actions = [];
    config.controls.profiles = [];
    localStorage.setItem('pb-demo-config', JSON.stringify(config));
  });
  await page.goto('/settings/#general');
  await expect(page.locator('#langSel')).toHaveValue('en');
  await page.locator('#displayLangSel').selectOption('ru');
  await expect(page.locator('#langSel')).toHaveValue('ru');
  await expect(page.locator('#save')).toBeEnabled();
  await page.locator('#revert').click();
  await expect(page.locator('#langSel')).toHaveValue('en');
  await expect(page.locator('#displayLangSel')).toHaveValue('en');
  await expect(page.locator('#save')).toBeDisabled();
});


test('every llama-swap panel string is translated, not copied English, and keeps its number slots', async ({ page }) => {
  await page.goto('/panel/');
  const problems = await page.evaluate(() => {
    const I18n = window.SmartPhoenixI18n;
    const keys = [
      'In flight', 'Today', 'Speed', 'Last request',
      'Set the server address in Settings › General › llama-swap.',
      'llama-swap is offline.',
      '{a} in / {b} out',
    ];
    // a translation that happens to be byte-identical to English and is nevertheless the right word in that language
    const SAME_IS_FINE = new Set(['nl:llama-swap is offline.']); // Dutch "is offline" == English "is offline"
    return I18n.LANGUAGES.filter(({ code }) => code !== 'en').flatMap(({ code }) => {
      const dict = I18n.PANEL[code] || {};
      return keys.flatMap((k) => {
        const v = dict[k];
        const why = [];
        if (typeof v !== 'string' || !v.trim()) why.push('missing');
        else if (v === k && !SAME_IS_FINE.has(`${code}:${k}`)) why.push('copied english');
        if (k === '{a} in / {b} out' && (typeof v !== 'string' || !v.includes('{a}') || !v.includes('{b}')))
          why.push('lost a number slot');
        return why.length ? [`${code}:${k} (${why.join(', ')})`] : [];
      });
    });
  });
  expect(problems, 'llama-swap panel strings not properly translated:\n' + problems.join('\n')).toEqual([]);
});

// The MQTT widget: its catalog text (widgets.json) and its panel literals (tp), in every non-English dictionary.
test('every MQTT widget string is translated and not copied English', async ({ page }) => {
  await page.goto('/panel/');
  const problems = await page.evaluate(() => {
    const I18n = window.SmartPhoenixI18n;
    const catalog = [
      "The MQTT connection's state and the time of its last message, the values your subscriptions put into pushed values and, if you allow it, buttons, toggles and sliders for the actions set on the computer. The broker, the subscriptions and the actions are set in Settings › General › MQTT.",
      'Keys of the pushed values to show, separated by commas (the keys of your MQTT subscriptions)',
      'Actions to show, by their IDs, separated by commas (Settings › General › MQTT › Actions)',
      'Allow MQTT actions from the phone',
    ];
    const panel = ['Last message', 'Turn on MQTT in Settings › General › MQTT.', 'Tap again to send', 'Send {value}', 'Could not send it',
      // the agent's refusals by their code
      'This widget may not send this action.', 'MQTT is not connected.', 'The state of this toggle is not known yet.', 'Too many taps. Try again in a moment.', 'The broker did not take the message.'];
    return I18n.LANGUAGES.filter(({ code }) => code !== 'en').flatMap(({ code }) => {
      const check = (dict, k) => {
        const v = (dict || {})[k];
        if (typeof v !== 'string' || !v.trim()) return [`${code}:${k} (missing)`];
        if (v === k) return [`${code}:${k} (copied english)`];
        if (k.includes('MQTT') && !v.includes('MQTT')) return [`${code}:${k} (lost the name MQTT)`];
        if (k.includes('{value}') && !v.includes('{value}')) return [`${code}:${k} (lost the {value} slot)`];
        return [];
      };
      return [...catalog.flatMap((k) => check(I18n.CATALOG[code], k)), ...panel.flatMap((k) => check(I18n.PANEL[code], k))];
    });
  });
  expect(problems, 'MQTT widget strings not properly translated:\n' + problems.join('\n')).toEqual([]);
});


test('only English and Russian locale assets are loaded by both pages', () => {
  const fs = require('fs'), path = require('path');
  const root = path.join(__dirname, '..', '..');
  const www = path.join(root, 'android', 'app', 'src', 'main', 'assets', 'www');
  const expected = ['locale-existing.js', 'locale-zz-night.js', 'locale-zz-prayer.js'].sort();
  for (const file of [
    path.join(www, 'index.html'),
    path.join(root, 'agent', 'SmartPhoenix.Agent', 'settings.html'),
  ]) {
    const html = fs.readFileSync(file, 'utf8');
    const loaded = [...html.matchAll(/<script src="(?:\.\.\/panel\/)?(locale-[\w-]+\.js)"><\/script>/g)]
      .map(match => match[1]).sort();
    expect(loaded, file).toEqual(expected);
  }
  const present = fs.readdirSync(www).filter(file => /^locale-.*\.js$/.test(file)).sort();
  expect(present).toEqual(expected);
  for (const file of present) {
    const source = fs.readFileSync(path.join(www, file), 'utf8');
    const start = source.indexOf('{', source.indexOf('{', source.indexOf('Object.assign')) + 1);
    const data = JSON.parse(source.slice(start, source.lastIndexOf('}') + 1));
    expect(Object.keys(data).every(code => code === 'en' || code === 'ru'), file).toBe(true);
  }
});
