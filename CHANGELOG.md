# Changelog

All notable changes to the FixTrack report are recorded here. Each released version is also exported as a PDF to [`exports/`](exports/) and tagged in Git as `docs-vX.Y`.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Repository structure: six chapters plus annexes in `docs/`, `assets/`, `diagrams/` and `exports/`.
- PDF export tooling (`npm run export`) with cover page, table of contents with page numbers and page footer.
- Chapter 1, Introducción: project summary, problem statement (5W2H and success metrics), project decisions and project setup (repositories, Jira, Scrum, sprint length, AI-assisted development).
- Annex A, Fuentes: sources cited in the report.
- List of figures (Índice de figuras) in the PDF, built from figure captions; first figure: 5W2H wheel in section 1.2.2.
- Chapter 2, Requirements Elicitation & Analysis: needfinding with voice-of-customer themes (C1–C6), hypotheses to validate (H1–H8), user personas, empathy maps, as-is user journey map and Ishikawa diagram (figures 2–7).
- Chapter 3, section 3.1: to-be user journey map with moments of truth marked (figure 8); the remaining chapter 3 sections move to 3.2–3.8.
- Chapter 3, sections 3.2–3.8: ubiquitous language, order and quote lifecycles (figures 9 and 10), the 84 stories with their scenarios (37 functional, 14 non-functional, 20 technical, 13 evil; 225 SP) and the product backlog with Jira keys, epics, story points and sprints, with screenshots of the full Jira backlog (figures 11–15).
- PDF export: Mermaid diagrams with a «Figura» caption are numbered and listed in the list of figures; story cards keep their heading, metadata and table together.
- Chapter 4, Product Design (outline): style guide, information architecture, landing page, web app for the shop and for the customer, and navigable prototype. Software Design and Implementation & Delivery move to chapters 5 and 6.
- Chapter 4, section 4.1: design principles and standards applied (Nielsen heuristics, Shneiderman golden rules, Laws of UX, WCAG 2.2 AA, Material Design 3, form guidelines and project rules); section 4.8 for the heuristic evaluation; sources S57–S62.
- Annex A: sources S7, S11, S12, S16, S17, S18, S24 and S54–S56, cited in chapters 2 and 3.

