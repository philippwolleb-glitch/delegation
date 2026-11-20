// Prüft, dass der Delegations-Check lädt, rechnet und ohne Script-Fehler läuft. Nur lesend.
const { test, expect } = require('@playwright/test');

test('Seite lädt und berechnet eine Stufe', async ({ page }) => {
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  await page.goto('/');
  await expect(page.locator('h1')).toHaveText('Delegations-Check live');
  await expect(page.locator('#vNum')).toHaveText(/^Stufe [1-5]$/);
  await expect(page.locator('#cases .case-btn')).toHaveCount(7); // 6 Beispiele + «Neuer Fall»
  await expect(page.locator('#trail li').first()).toBeVisible();
  expect(errors).toEqual([]);
});

test('Eingabe ändert das Ergebnis', async ({ page }) => {
  await page.goto('/');
  await page.locator('#cases .case-btn', { hasText: 'Internes Projekt' }).click();
  const vorher = await page.locator('#vNum').textContent();
  await page.locator('#folgen label', { hasText: 'hoch' }).click();
  await page.locator('#korr label', { hasText: 'schwer' }).click();
  await expect(page.locator('#vNum')).not.toHaveText(vorher);
});

test('Quellen öffnen sich', async ({ page }) => {
  await page.goto('/');
  await page.locator('#openSources').click();
  await expect(page.locator('#drawer')).toBeVisible();
  await page.locator('.sitem').first().click();
  await expect(page.locator('#dBody .sblock')).toBeVisible();
});

test('Suchmaschinen ausgesperrt', async ({ request }) => {
  const r = await request.get('/robots.txt');
  expect(r.ok()).toBeTruthy();
  expect(await r.text()).toContain('Disallow: /');
});
