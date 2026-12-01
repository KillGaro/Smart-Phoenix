// Smart-Phoenix interface translations for the "night" rule action. See docs/DEVELOPMENT.md for the locale checks.
// Merged deeply into the other packs: a plain top-level assign would replace whole language entries, and this file
// loads last among the locale-*.js files (check-release.py parses the literal below).
function pbNightMerge(prev, extra) {
  const next = { ...prev };
  for (const [lang, pack] of Object.entries(extra)) {
    const old = next[lang] || {};
    next[lang] = {
      ...old,
      ...(pack.strings && { strings: { ...old.strings, ...pack.strings } }),
      ...(pack.catalog && { catalog: { ...old.catalog, ...pack.catalog } }),
      ...(pack.panel && { panel: { ...old.panel, ...pack.panel } }),
    };
  }
  return next;
}
window.SmartPhoenixLocaleData = Object.assign(pbNightMerge(window.SmartPhoenixLocaleData || {}, {
  "en": {
    "strings": {
      "s.r.onlyWhileNight": "Only while it lasts (then the night screen turns off)"
    }
  },
  "ru": {
    "strings": {
      "s.r.onlyWhileNight": "Только пока оно длится (затем ночной экран отключается)"
    },
    "catalog": {
      "show the night screen": "показать ночной экран",
      "🌑 Away → night screen": "🌑 Отошел → ночной экран"
    }
  }
}));
