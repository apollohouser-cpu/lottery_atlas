// A calendar change alone supplies no verified retailer activity.
export function latestActivityYear(activities, previousDate, now = new Date()) {
  const dates = activities.map(({drawDate}) => {
    const date = new Date(drawDate);
    if (!Number.isFinite(date.getTime()) ||
        date.toISOString().slice(0, 10) !== String(drawDate).slice(0, 10)) {
      throw new Error('Invalid New York activity date');
    }
    return date.getTime();
  });
  const latest = Math.max(...dates);
  const previous = previousDate == null ? -Infinity : Date.parse(previousDate);
  if (!Number.isFinite(latest) || !(latest >= previous)) {
    throw new Error('Invalid or regressed New York activity date');
  }
  const years = new Set(dates.map(date => new Date(date).getUTCFullYear()));
  const lastYear = new Date(latest).getUTCFullYear();
  const currentYear = now.getUTCFullYear();
  if (lastYear > currentYear || lastYear < currentYear - 1) {
    throw new Error('Unexpected New York activity year');
  }
  for (let year = 2024; year <= lastYear; year++) {
    if (!years.has(year)) throw new Error('Missing New York activity for ' + year);
  }
  return lastYear;
}

// A missing archive page cannot establish that a published release was withdrawn.
export function checkPressArchive(previous, entries) {
  const ids = new Set(entries.map(entry => String(entry.nid)));
  const missing = new Set();
  for (const row of previous) {
    const id = row.sourceUrl.match(/^https:\/\/nylottery\.ny\.gov\/press\/(\d+)$/)?.[1];
    if (id && !ids.has(id)) missing.add(id);
  }
  if (missing.size) throw new Error('Missing prior NY press releases: ' + missing.size);
}
