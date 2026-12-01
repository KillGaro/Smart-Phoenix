// Smart-Phoenix interface translations for the offline Prayer times widget. See docs/DEVELOPMENT.md for locale checks.
// Merged deeply into the other packs (check-release.py parses the JSON literal below).
function pbPrayerMerge(prev, extra) {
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
window.SmartPhoenixLocaleData = Object.assign(pbPrayerMerge(window.SmartPhoenixLocaleData || {}, {
  "ru": {
    "panel": {
      "Prayer times": "Время намаза",
      "Fajr": "Фаджр",
      "Sunrise": "Восход",
      "Dhuhr": "Зухр",
      "Asr": "Аср",
      "Maghrib": "Магриб",
      "Isha": "Иша",
      "Set a location in Weather or widget options": "Укажите местоположение в Погоде или параметрах виджета",
      "Estimated (polar day/night)": "Оценочно (полярный день/ночь)",
      "Invalid coordinates in Weather or widget options": "Неверные координаты в Погоде или параметрах виджета"
    },
    "catalog": {
      "Prayer times": "Время намаза",
      "Daily Islamic prayer times calculated offline with a live countdown to the next prayer.": "Ежедневное расписание намаза, рассчитываемое офлайн, с обратным отсчётом.",
      "Calculation method": "Метод расчёта",
      "Muslim World League": "Всемирная исламская лига",
      "ISNA": "ISNA",
      "Egyptian General Authority": "Египетское генеральное управление",
      "Umm al-Qura": "Умм аль-Кура",
      "Karachi": "Карачи",
      "Asr method": "Метод Асра",
      "Standard (Shafi'i / Maliki / Hanbali)": "Стандартный (шафиитский / маликитский / ханбалитский)",
      "Hanafi": "Ханафитский",
      "High-latitude rule": "Правило высоких широт",
      "Angle-based": "По углу солнца",
      "Middle of the night": "Середина ночи",
      "Show Sunrise": "Показывать восход",
      "Latitude override (blank = Weather location)": "Своя широта (пусто = локация Погоды)",
      "Longitude override (blank = Weather location)": "Своя долгота (пусто = локация Погоды)",
      "Diyanet": "Диянет"
    }
  }
}));
