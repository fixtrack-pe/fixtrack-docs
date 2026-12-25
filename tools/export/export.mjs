#!/usr/bin/env node
// Exports the FixTrack report (docs/*.md) to PDF.
//
//   npm run export                  -> build/FixTrack_Informe_preview.pdf (working copy, not versioned)
//   npm run export -- --release 1.0 -> exports/FixTrack_Informe_v1.0.pdf (versioned copy, never overwritten)
//
// Pipeline: Markdown -> HTML (markdown-it) -> paginated PDF (Paged.js on headless Chrome).
// Mermaid blocks are rendered to SVG with mermaid-cli before pagination.

import { readFileSync, writeFileSync, existsSync, mkdirSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { dirname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import MarkdownIt from 'markdown-it';
import anchor from 'markdown-it-anchor';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const HERE = join(ROOT, 'tools', 'export');
const BUILD = join(ROOT, 'build');
const config = JSON.parse(readFileSync(join(HERE, 'report.config.json'), 'utf8'));

const args = process.argv.slice(2);
const releaseIdx = args.indexOf('--release');
const release = releaseIdx >= 0 ? args[releaseIdx + 1] : null;
if (releaseIdx >= 0 && !/^\d+\.\d+$/.test(release ?? '')) {
  fail('Usa --release con un número de versión como 1.0 o 1.1');
}

mkdirSync(join(BUILD, 'mermaid'), { recursive: true });

// ---------- Markdown ----------
// Prefixed with "s-" because an HTML id that starts with a digit (1-1-...) is not a valid CSS selector.
const slugify = (s) =>
  's-' + s.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
    .replace(/[^a-z0-9]+/g, '-').replace(/(^-|-$)/g, '');

const headings = [];
const md = new MarkdownIt({ html: true, linkify: true, typographer: true })
  .use(anchor, {
    slugify,
    level: [1, 2, 3],
    callback: (token, { slug, title }) => headings.push({ level: Number(token.tag[1]), slug, title }),
  });

const defaultFence = md.renderer.rules.fence;
md.renderer.rules.fence = (tokens, idx, options, env, self) => {
  const token = tokens[idx];
  if (token.info.trim() !== 'mermaid') return defaultFence(tokens, idx, options, env, self);
  const svg = renderMermaid(token.content);
  return `<figure class="diagram"><img src="${svg}" alt="Diagrama"></figure>`;
};

// Code names may break after a dot, slash or underscore and between words, never in the middle of a word.
md.renderer.rules.code_inline = (tokens, idx) =>
  `<code>${escapeHtml(tokens[idx].content).replace(/([._/])(?=\w)|([a-z])(?=[A-Z])/g, '$&<wbr>')}</code>`;

function renderMermaid(source) {
  const hash = createHash('sha1').update(source).digest('hex').slice(0, 12);
  const input = join(BUILD, 'mermaid', `${hash}.mmd`);
  const output = join(BUILD, 'mermaid', `${hash}.svg`);
  if (!existsSync(output)) {
    writeFileSync(input, source);
    run('mmdc', ['-i', input, '-o', output, '-b', 'white', '-p', join(HERE, 'puppeteer.json')]);
  }
  return relative(BUILD, output).replaceAll('\\', '/');
}

// Figures: an image alone in its paragraph, followed by a caption paragraph in italics that
// starts with "Figura" (e.g. *Figura 1. Análisis 5W2H.*). On GitHub both lines show as written;
// in the PDF they become one <figure> and the caption goes to the list of figures.
const figures = [];
// Mermaid diagrams followed by a "Figura" caption are numbered the same way.
const FIGURE = /(?:<p>|<figure class="diagram">)<img src="([^"]+)" alt="([^"]*)">(?:<\/p>|<\/figure>)\s*<p><em>(Figura[^<]*)<\/em><\/p>/g;
function toFigures(html) {
  return html.replace(FIGURE, (_, src, alt, caption) => {
    const id = `fig-${figures.length + 1}`;
    figures.push({ id, caption });
    return `<figure class="figure" id="${id}"><img src="${src}" alt="${alt}"><figcaption>${caption}</figcaption></figure>`;
  });
}

// A level-3 heading never ends a page alone: it is wrapped with what introduces the section.
// Screens: heading, "User stories" line and first paragraph. Epics: heading and first story card.
function keepIntro(html) {
  const P = '<p>(?:(?!</p>)[\\s\\S])*</p>\\s*';
  const H3 = '<h3[^>]*>(?:(?!</h3>)[\\s\\S])*</h3>\\s*';
  const H4 = '<h4[^>]*>(?:(?!</h4>)[\\s\\S])*</h4>\\s*';
  const screen = `${H3}<p><strong>User stories:</strong>(?:(?!</p>)[\\s\\S])*</p>\\s*${P}`;
  const epic = `${H3}${H4}${P}${P}`;
  return html.replace(new RegExp(`${screen}|${epic}`, 'g'), (intro) => `<div class="intro">${intro}</div>\n`);
}

const chapters = config.chapters.map((file) => {
  const text = readFileSync(join(ROOT, 'docs', file), 'utf8');
  // Images in docs/ point to ../assets/...; the HTML lives in build/, which is also one level down.
  return `<section class="chapter">\n${keepIntro(toFigures(md.render(text)))}</section>`;
});

// ---------- Table of contents (with page numbers via Paged.js target-counter) ----------
const toc = headings
  .map((h) => `<li class="toc-l${h.level}"><a href="#${h.slug}">${escapeHtml(h.title)}</a></li>`)
  .join('\n');

const figureList = figures.length
  ? `<nav class="toc lof">\n  <h2 class="toc-title">Índice de figuras</h2>\n  <ol>\n${figures
      .map((f) => `<li class="toc-l2"><a href="#${f.id}">${f.caption}</a></li>`)
      .join('\n')}\n  </ol>\n</nav>`
  : '';

// ---------- Assemble ----------
const today = new Date().toLocaleDateString('es-PE', { day: 'numeric', month: 'long', year: 'numeric' });
const version = release ? `v${release}` : 'borrador';
const template = readFileSync(join(HERE, 'template.html'), 'utf8');
const html = template
  .replaceAll('{{title}}', config.title)
  .replaceAll('{{subtitle}}', config.subtitle)
  .replaceAll('{{author}}', config.author)
  .replaceAll('{{organization}}', config.organization)
  .replaceAll('{{mode}}', config.mode)
  .replaceAll('{{version}}', version)
  .replaceAll('{{date}}', today)
  .replace('{{toc}}', toc)
  .replace('{{figures}}', figureList)
  .replace('{{content}}', chapters.join('\n'));

const htmlPath = join(BUILD, 'report.html');
writeFileSync(htmlPath, html);

// ---------- PDF ----------
let pdfPath;
if (release) {
  mkdirSync(join(ROOT, 'exports'), { recursive: true });
  pdfPath = join(ROOT, 'exports', `${config.fileName}_v${release}.pdf`);
  if (existsSync(pdfPath)) fail(`${relative(ROOT, pdfPath)} ya existe. Las versiones exportadas no se sobrescriben: usa un número nuevo.`);
} else {
  pdfPath = join(BUILD, `${config.fileName}_preview.pdf`);
}
run('pagedjs-cli', [htmlPath, '-o', pdfPath, '--additional-script', join(HERE, 'repeat-headers.js')]);

console.log(`\nPDF listo: ${relative(ROOT, pdfPath)}`);
if (release) {
  console.log('Siguiente paso: agrega la fila de esta versión en exports/README.md y en CHANGELOG.md.');
}

// ---------- helpers ----------
function run(bin, binArgs) {
  const isWin = process.platform === 'win32';
  const exe = join(ROOT, 'node_modules', '.bin', isWin ? `${bin}.cmd` : bin);
  const quoted = isWin ? binArgs.map((a) => `"${a}"`) : binArgs;
  const result = spawnSync(isWin ? `"${exe}"` : exe, quoted, { stdio: 'inherit', shell: isWin });
  if (result.status !== 0) fail(`Falló ${bin}.`);
}

function escapeHtml(s) {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

function fail(message) {
  console.error(`Error: ${message}`);
  process.exit(1);
}
