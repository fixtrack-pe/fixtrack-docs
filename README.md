# fixtrack-docs

Project report of **FixTrack**, a multi-tenant web platform for phone and laptop repair shops. The report is written in Spanish; the repository files and tooling are in English.

## Contents

| Chapter | File |
|---|---|
| 1. Introducción | [docs/01-introduction.md](docs/01-introduction.md) |
| 2. Requirements Elicitation & Analysis | [docs/02-requirements-elicitation.md](docs/02-requirements-elicitation.md) |
| 3. Requirements Specification | [docs/03-requirements-specification.md](docs/03-requirements-specification.md) |
| 4. Product Design | [docs/04-product-design.md](docs/04-product-design.md) |
| 5. Software Design | [docs/05-software-design.md](docs/05-software-design.md) |
| 6. Implementation & Delivery | [docs/06-implementation.md](docs/06-implementation.md) |
| Anexos | [docs/annexes.md](docs/annexes.md) |

Exported PDF versions: [exports/](exports/) · Change history: [CHANGELOG.md](CHANGELOG.md)

## Repository structure

```
fixtrack-docs/
├─ docs/                Report chapters in Markdown (source of truth)
├─ assets/              Logo and images used by the report
├─ design/              Design system, screens and navigable prototype
├─ diagrams/
│  ├─ structurizr/      C4 model (workspace.dsl)
│  ├─ classes/          Class diagram of each bounded context
│  ├─ database/         PostgreSQL schema and its tests
│  └─ model/            Events, classes and traceability as data, with their tests
├─ tools/export/        Markdown → PDF export (template, stylesheet, script)
├─ exports/             Exported PDF versions (read-only history)
├─ CHANGELOG.md
└─ README.md
```

## Exporting the report to PDF

Requirements: Node.js 20 or newer.

```bash
npm install                      # once
npm run export                   # working copy  -> build/FixTrack_Informe_preview.pdf
npm run export -- --release 1.0  # new version   -> exports/FixTrack_Informe_v1.0.pdf
```

Chapter 5 can be checked against its sources: [diagrams/README.md](diagrams/README.md) explains how to open the C4 model and run the checks.

The table of contents is generated from the chapter headings (levels 1 to 3), with page numbers. Figures are written as an image alone in its paragraph followed by an italic caption that starts with "Figura", for example `*Figura 1. Análisis 5W2H de la problemática.*`; the export turns them into numbered figures and builds the list of figures (Índice de figuras). A released version is never overwritten; after exporting it, add its row to `exports/README.md` and its entry to `CHANGELOG.md`.

## Related repositories

| Repository | Content |
|---|---|
| [fixtrack-landing](https://github.com/fixtrack-pe/fixtrack-landing) | Landing page |
| [fixtrack-frontend](https://github.com/fixtrack-pe/fixtrack-frontend) | Web application for shops and customers |
| [fixtrack-api](https://github.com/fixtrack-pe/fixtrack-api) | RESTful API and background jobs |
| fixtrack-docs | This report |

## Development with AI assistance

FixTrack is developed by its author with the assistance of an AI coding assistant (Claude). The AI proposes content and code; the author reviews, understands, corrects and approves every change before committing it. Nothing is merged without that review. The way AI is used, and the rules that apply to it, are described in section 1.4.5 of the report.

## Author

Harold Benigno · [github.com/fixtrack-pe](https://github.com/fixtrack-pe)

## License

[MIT](LICENSE)
