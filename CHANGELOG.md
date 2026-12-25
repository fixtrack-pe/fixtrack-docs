# Changelog

All notable changes to the FixTrack report are recorded here. Each released version is also exported as a PDF to [`exports/`](exports/) and tagged in Git as `docs-vX.Y`.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.0] - 2026-12-24

First complete version of the report: chapters 1 to 6 and annexes, before the development starts. PDF: [`FixTrack_Informe_v1.0.pdf`](exports/FixTrack_Informe_v1.0.pdf).

### Added

- Repository structure: six chapters plus annexes in `docs/`, `assets/`, `diagrams/` and `exports/`.
- PDF export tooling (`npm run export`) with cover page, table of contents with page numbers and page footer.
- Chapter 1, Introducción: project summary, problem statement (5W2H and success metrics), project decisions and project setup (repositories, Jira, Scrum, sprint length, AI-assisted development).
- Annex A, Fuentes: sources cited in the report.
- List of figures (Índice de figuras) in the PDF, built from figure captions; first figure: 5W2H wheel in section 1.2.2.
- Chapter 2, Requirements Elicitation & Analysis: needfinding with voice-of-customer themes (C1–C6), hypotheses to validate (H1–H8), user personas, empathy maps, as-is user journey map and Ishikawa diagram (figures 2–7).
- Chapter 3, section 3.1: to-be user journey map with moments of truth marked (figure 8); the remaining chapter 3 sections move to 3.2–3.8.
- Chapter 3, sections 3.2–3.8: ubiquitous language, order and quote lifecycles (figures 9 and 10), the 87 stories with their scenarios (40 functional, 14 non-functional, 20 technical, 13 evil; 232 SP) and the product backlog with Jira keys, epics, story points and sprints, with screenshots of the full Jira backlog (figures 11–15).
- PDF export: Mermaid diagrams with a «Figura» caption are numbered and listed in the list of figures; story cards keep their heading, metadata and table together.
- Chapter 4, Product Design (outline): style guide, information architecture, landing page, web app for the shop and for the customer, and navigable prototype. Software Design and Implementation & Delivery move to chapters 5 and 6.
- Chapter 4, section 4.1: design principles and standards applied (Nielsen heuristics, Shneiderman golden rules, Laws of UX, WCAG 2.2 AA, Material Design 3, form guidelines, project rules and reading patterns); section 4.8 for the heuristic evaluation; sources S57–S63.
- Chapter 4, sections 4.2–4.8: style guide, information architecture (figure 16), wireframes and mockups of the 68 views of the landing page, shop app and customer views, including loading, empty, error and success states, the order detail dialogs and actions menu, password reset and mobile versions (figures 17–123), user flows (figures 148 and 149), heuristic evaluation with 34 findings fixed and a story coverage table (table 4.9); design system in `design/DESIGN.md`, screen HTML in `design/screens/`, grouped by landing, shop and customer with one folder per screen (from the Stitch export in `design/stitch-export.zip`, with the real logo and product screenshots added) and a navigable prototype of the customer and shop flows in `design/prototype/`; the 68 mockups and a clickable prototype with fourteen flows are also in a Figma file linked from section 4.7.
- PDF export: wireframe and mockup figures are limited to 150 mm wide so two fit on a page.
- US38 Reset password (FT-97, EP05, 2 SP, sprint 7), found while designing the sign-in screen.
- US39 Register warranty return (FT-98, EP02, 3 SP, sprint 8); chapter 1 and chapter 3 totals updated to 86 stories and 230 SP.
- Order lifecycle (figure 9): an order can be returned when the customer withdraws before the quote or when the repair fails halfway, and a warranty return goes from diagnosis to repair without a quote (US09, US11, US39).
- US04 and US23 open in the browser language with Spanish as fallback; US19 shows the upcoming steps; US30 lists every WhatsApp notice promised by US06, US13, US25 and US33; the to-be journey map (figure 8) matches US18 and US30.
- Chapter 1: cross-references to deployment, costs and Definition of Done now point to chapter 6.
- Annex A: sources S7, S11, S12, S16, S17, S18, S24 and S54–S56, cited in chapters 2 and 3.
- ES03 in the design: tracking by code or QR shows the quote as read-only or offers to resend the link; only the notice link can approve or reject (figures 105, 114 and 149).
- Design fixes from the external review: diagnosis cost, privacy notice and WhatsApp consent when creating an order (figures 38 and 43); order detail with only the actions each status allows (figures 46–75); acceptance of alternative or used parts before approving (figure 111); new order on mobile (figures 43–45); US05 and US06 state the WhatsApp consent and whether the diagnosis cost stops being charged separately on approval.
- 19 new views that complete the order lifecycle and the customer account: received and in-diagnosis orders, withdrawal, return, abandonment, warranty return (US39), account deactivation, expired and rejected quotes, email verification, empty list, link confirmation code and shop not found; «Sigue tu reparación» on the landing page.
- Sign-in, registration and password reset screens: light brand panel with a fluted glass background that blends into the form, larger form fields and a separate box for customers (figures 20–29).
- US40 Switch between light and dark mode (FT-99, EP05, 2 SP, sprint 9); totals updated to 87 stories and 232 SP.
- Dark mode for the landing page, shop app and customer views: mode icon next to the language selector, appearance options in settings (figures 92 and 93), dark palette in table 4.5, dark mockups of the landing page and the four main screens (figures 124–129) and a working light/dark switch in the prototype.
- Landing page redesigned with the style of the sign-in screens: fluted glass hero, one-time animated demo of an order, click-to-play video box and a single dark palette shared with the app (figures 17–19, 128 and 129); US01 and US40 updated.
- Links to the public Figma file and its prototype in section 4.7, and three design videos recorded again with the new design: customer flow, shop flow, and light and dark mode (table 4.7).
- Figma is now the only online link to the prototype; the web version stays in `design/prototype/`.
- The web prototype now keeps the menu, the frame and the light or dark mode in sync when `index.html` is opened directly from the file system.
- Warranty return: the technician records the reason for the decision, and the customer sees it in the quote when the warranty does not cover the fault (US39, scenario 3; figures 68, 69 and 130–134).
- Tracking shows the quote as expired after its due date (figure 135).
- Tracking code can be entered on the landing page or on the shop public page (sections 4.3 and 4.6.1, figure 16).
- PDF export: table headers repeat on every page, screen headings stay with their text, landing captures are split in parts (figures 17–19, 128 and 129), and each wireframe fits with its mockup.
- Prototype: the back arrow of the warranty quote no longer opens a shop screen.
- Chapter 5, Software Design: event storming with 41 domain events, the seven bounded contexts and their integration patterns, C4 diagrams (context, containers, components and a dynamic view), layers and repository structure, class diagrams, PostgreSQL data model with one schema per context, API design, multi-tenant isolation, security, architecture decisions and how the design was checked (figures 150–189, tables 5.1–5.16).
- `diagrams/`: C4 model in Structurizr, class diagram of each bounded context, and the database schema (29 tables) with 91 tests that name the stories they check.
- Annex B: traceability of the 88 stories to components, classes, tables and tests. Annex A: sources S64–S80.
- US41 Change password (FT-100, EP05, 2 SP, sprint 7); totals updated to 88 stories and 234 SP.
- Chapter 6, Implementation & Delivery: path of a story, Definition of Ready and Done, GitFlow and conventions, Azure deployment, costs, sprint calendar with risks, and Sprint 0 (figures 190–193, tables 6.1–6.11).
- ADR-12 (Gmail SMTP now, Resend with an own domain) and ADR-13 (scheduled jobs inside the API). Annex A: sources S81–S93.
- C4 deployment views with the Azure regions of the project.
- Seven new screens (section 4.6.25, figures 136–147): customer sign-in, account menus, staff invitation, correcting the contact data of a customer, registering a pickup call and changing the password. The Figma file and the prototype have 75 views. The heuristic evaluation adds findings 38–49 (table 4.8).

### Changed

- Quote lifecycle (figure 10): new Draft status; a sent quote cannot be edited, only replaced by a new version (US13, US29).
- Order lifecycle (figure 9): when an additional quote is not approved or expires, the repair continues with what was already approved (US26, TS19).
- US25: a registered phone call counts as a pickup notice, so customers without email or WhatsApp also reach the two notices.
- US05: correcting the contact data of a customer cancels the pending approval links and sends new ones.
- US21, US22, US36 and US38: session, invitation, code and reset link lifetimes set according to OWASP ASVS 5.0.
- US30: WhatsApp notices are sent from a FixTrack number shared by all shops; “STOP” applies to all of them.
- Two ASVS level 2 requirements are recorded as accepted risks in section 5.11.3: second factor (6.3.3) and the list of open sessions (7.5.2).
- PDF export: names in code style break between words, and chapter 5 diagrams can use almost the whole page.
