import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";

const site = new URL("../site/", import.meta.url);
const read = (path) => readFileSync(new URL(path, site), "utf8");
const sponsors = "https://github.com/sponsors/HenryJobst";

const pages = [
  { path: "support/index.html", lang: "en", url: "https://mergewarden.de/support/", other: "/de/unterstuetzen/" },
  { path: "de/unterstuetzen/index.html", lang: "de", url: "https://mergewarden.de/de/unterstuetzen/", other: "/support/" },
];

for (const page of pages) {
  test(`${page.path}: language, canonical address, language switch and sponsor link`, () => {
    const html = read(page.path);
    assert.match(html, new RegExp(`<html lang="${page.lang}">`));
    assert.match(html, new RegExp(`<link rel="canonical" href="${page.url}">`));
    assert.match(html, /hreflang="de" href="https:\/\/mergewarden\.de\/de\/unterstuetzen\/"/);
    assert.match(html, /hreflang="en" href="https:\/\/mergewarden\.de\/support\/"/);
    assert.match(html, new RegExp(`<a href="${page.other}"[ >]`));
    assert.ok(html.includes(`href="${sponsors}"`));
  });
}

test("every page links the support page from its footer", () => {
  for (const path of ["index.html", "monitor/index.html", "imprint/index.html", "privacy/index.html", "workflow-preview/index.html"]) {
    assert.ok(read(path).includes('<a href="/support/">Support</a>'), path);
  }
  for (const path of ["de/index.html", "de/monitor/index.html", "de/impressum/index.html", "de/datenschutz/index.html", "de/workflow-vorschau/index.html"]) {
    assert.ok(read(path).includes('<a href="/de/unterstuetzen/">Unterstützen</a>'), path);
  }
});

test("the sitemap names both support pages", () => {
  const sitemap = read("sitemap.xml");
  assert.ok(sitemap.includes("<loc>https://mergewarden.de/support/</loc>"));
  assert.ok(sitemap.includes("<loc>https://mergewarden.de/de/unterstuetzen/</loc>"));
});

test("every page with the navigation links the support page there too", () => {
  for (const path of ["index.html", "monitor/index.html", "imprint/index.html", "privacy/index.html", "workflow-preview/index.html", "support/index.html"]) {
    assert.ok(read(path).includes('<a class="gh sponsor" href="/support/"'), path);
  }
  for (const path of ["de/index.html", "de/monitor/index.html", "de/impressum/index.html", "de/datenschutz/index.html", "de/workflow-vorschau/index.html", "de/unterstuetzen/index.html"]) {
    assert.ok(read(path).includes('<a class="gh sponsor" href="/de/unterstuetzen/"'), path);
  }
});
