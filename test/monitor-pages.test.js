import { test } from "node:test";
import assert from "node:assert/strict";
import { existsSync, readFileSync } from "node:fs";

const site = new URL("../site/", import.meta.url);
const read = (path) => readFileSync(new URL(path, site), "utf8");

const pages = [
  { path: "monitor/index.html", lang: "en", url: "https://mergewarden.de/monitor/", other: "/de/monitor/", home: "index.html" },
  { path: "de/monitor/index.html", lang: "de", url: "https://mergewarden.de/de/monitor/", other: "/monitor/", home: "de/index.html" },
];

const count = (text, needle) => text.split(needle).length - 1;

for (const page of pages) {
  test(`${page.path}: language, canonical address and language switch`, () => {
    const html = read(page.path);
    assert.match(html, new RegExp(`<html lang="${page.lang}">`));
    assert.match(html, new RegExp(`<link rel="canonical" href="${page.url}">`));
    assert.match(html, /hreflang="de" href="https:\/\/mergewarden\.de\/de\/monitor\/"/);
    assert.match(html, /hreflang="en" href="https:\/\/mergewarden\.de\/monitor\/"/);
    assert.match(html, /hreflang="x-default" href="https:\/\/mergewarden\.de\/monitor\/"/);
    assert.match(html, new RegExp(`<a href="${page.other}"[ >]`), "language switch");
  });

  test(`${page.path}: one download block and one effort block for the release pipeline`, () => {
    const html = read(page.path);
    for (const marker of ["download", "effort"]) {
      assert.equal(count(html, `<!-- ${marker}:start -->`), 1, marker);
      assert.equal(count(html, `<!-- ${marker}:end -->`), 1, marker);
      assert.ok(html.indexOf(`<!-- ${marker}:start -->`) < html.indexOf(`<!-- ${marker}:end -->`), marker);
    }
  });

  test(`${page.path}: downloads, release notes and checksums point to the monitor's repository`, () => {
    const html = read(page.path);
    assert.ok(html.includes("https://github.com/HenryJobst/mergewarden-monitor-releases/releases/latest"));
    assert.match(html, /mergewarden-monitor-releases\/blob\/main\/CHANGELOG(\.de)?\.md/);
    assert.ok(html.includes("SHA256SUMS"));
  });

  test(`${page.path}: every link within the site leads to a page`, () => {
    const html = read(page.path);
    const targets = [...html.matchAll(/href="(\/[^"#]*)(#[^"]*)?"/g)].map((match) => match[1]);
    assert.ok(targets.length > 0);
    for (const target of targets) {
      const file = target.endsWith("/") ? `${target}index.html` : target;
      assert.ok(existsSync(new URL(`.${file}`, site)), `${page.path} -> ${target}`);
    }
  });

  test(`${page.home} links the monitor in navigation and body`, () => {
    const html = read(page.home);
    const link = page.lang === "en" ? '<a href="/monitor/">' : '<a href="/de/monitor/">';
    const nav = html.slice(html.indexOf("<nav>"), html.indexOf("</nav>"));
    assert.ok(nav.includes(link), "navigation");
    assert.ok(html.includes('<section id="monitor">'), "section");
  });
}

test("the sitemap names both monitor pages with their language pair", () => {
  const sitemap = read("sitemap.xml");
  assert.ok(sitemap.includes("<loc>https://mergewarden.de/monitor/</loc>"));
  assert.ok(sitemap.includes("<loc>https://mergewarden.de/de/monitor/</loc>"));
  assert.equal(count(sitemap, 'hreflang="de" href="https://mergewarden.de/de/monitor/"'), 2);
});

test("/en/monitor/ forwards to /monitor/ and stays out of the index", () => {
  const html = read("en/monitor/index.html");
  assert.match(html, /<meta http-equiv="refresh" content="0; url=\/monitor\/">/);
  assert.match(html, /<meta name="robots" content="noindex">/);
});

test('every image a monitor page shows is shipped with the site', () => {
  for (const page of ['site/monitor/index.html', 'site/de/monitor/index.html']) {
    const sources = [...readFileSync(page, 'utf8').matchAll(/<img src="\/([^"]+)"/g)].map((m) => m[1]);
    assert.equal(sources.length, 2, page);
    for (const source of sources) assert.ok(existsSync(`site/${source}`), source);
  }
});
