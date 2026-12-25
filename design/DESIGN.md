# FixTrack — Design System

FixTrack is a multi-tenant web platform for small phone and laptop repair shops in Lima, Peru. Shop staff register repair orders, diagnose, quote and deliver devices. Customers track their repair with a code or QR, approve or reject quotes, and get notices by WhatsApp and email. All UI text is in Spanish (Peru). Use fictitious data only.

## Principles
- Material Design 3. Nielsen's 10 heuristics. WCAG 2.2 AA.
- One primary action per screen. Calm, trustworthy, practical; never flashy.
- Customer views are mobile-first (360–412 px wide). Shop views are desktop-first (1280–1440 px) with a mobile version.
- Color rule 60-30-10: 60 % neutral surfaces, 30 % secondary neutrals, 10 % brand color.
- Every order or quote status uses a chip with icon + text + color, never color alone.

## Color — light mode
| Role | Hex |
|---|---|
| primary / on-primary | #006B5F / #FFFFFF |
| primary-container / on-primary-container | #2DD4BF / #00574D |
| secondary / on-secondary | #4A635E / #FFFFFF |
| secondary-container / on-secondary-container | #CAE6DF / #4E6862 |
| tertiary / on-tertiary | #855300 / #FFFFFF |
| tertiary-container / on-tertiary-container | #FFAD3A / #6D4400 |
| error / on-error | #BA1A1A / #FFFFFF |
| error-container / on-error-container | #FFDAD6 / #93000A |
| surface / on-surface | #F4FBF8 / #171D1B |
| on-surface-variant | #3C4946 |
| surface-container-low / container / high | #EFF5F2 / #E9EFEC / #E3EAE7 |
| outline / outline-variant | #6C7A76 / #BBCAC5 |
| success-container / on-success-container | #64FCBF / #002114 |
| warning-container / on-warning-container | #FFDF9F / #261A00 |

The turquoise #2DD4BF is never a button fill in light mode (low contrast); buttons use #006B5F.

## Color — dark mode (landing page, shop app and customer views)
Graphite greys with very little green: color is kept for the main action, links, completed steps and status chips. Values live in `screens/assets/theme-dark.css`.

| Role | Hex |
|---|---|
| primary / on-primary | #7FD8CA / #0B2F2A |
| primary-container / on-primary-container | #294640 / #B4E8DE |
| error / on-error | #F2B8B0 / #5A1512 |
| error-container / on-error-container | #4A2523 / #F6D3CE |
| surface / on-surface | #121514 / #E3E7E5 |
| on-surface-variant | #B9C1BE |
| surface-container-low (cards) / fields / high | #1C201F / #222827 / #2A302E |
| outline / outline-variant | #8A9390 / #343A38 |
| success-container / on-success-container | #2B3A33 / #9FE3BF |
| warning-container / on-warning-container | #3B3424 / #EBD3A0 |

## Typography
- Font: Inter (Google Fonts) for everything; tabular numbers for codes, prices and dates.
- Scale (Material 3): display 56/62 (desktop) and 38/44 (mobile), headline 28/36 and 24/32, title 22/28 and 16/24 semibold, body 16/24 and 14/20, label 14/20 and 12/16 medium.
- Order codes (e.g. 7K2M-9QXA-C4RB1) in a monospaced style: JetBrains Mono, 16 px, letter-spacing 0.5 px.

## Layout and spacing
- 8 dp grid; 4 dp for fine adjustments.
- Window size classes: compact < 600 px (4 columns, 16 px margins), medium 600–839 px (8 columns, 24 px margins), expanded ≥ 840 px (12 columns, 24 px margins, max content width 1200 px).
- Touch targets at least 48 × 48 px with 8 px between them.
- Corner radius: 12 px cards, 20 px buttons (full pill), 8 px text fields, 8 px chips.
- Elevation: flat surfaces with tonal containers; shadows only on dialogs and menus.

## Components
- Buttons: filled (primary action, one per screen), outlined (secondary), text (tertiary). Destructive actions use error color and live away from the primary button.
- Text fields: outlined, label always visible above or floating, helper text below, error message below the field in error color with an icon.
- Cards: surface-container-low with 12 px radius and 16–24 px padding; group related info (customer, device, quote).
- Status chips (order): Recibido, En diagnóstico, Esperando aprobación (warning), En reparación, Listo para recoger (success), Entregado, Por devolver, Devuelto sin reparar, Abandonado (error).
- Status chips (quote): Pendiente (warning), Aprobado (success), Rechazado (error), Vencido (neutral), Reemplazado (neutral).
- Timeline (vertical stepper) for the order status history: done steps filled primary, current step highlighted, future steps outline.
- Snackbar for confirmations. After a status change it offers "Cancelar" for 5 seconds; the change is sent when that time ends. Dialogs for confirmations with consequences.
- Navigation: shop app uses a navigation rail on desktop and a bottom navigation bar on mobile (max 5 items). Customer views use a simple top app bar with the shop's name and logo.
- Every screen shows its empty, loading (skeleton) and error states when relevant.
- Sign-in and registration screens (exception to the sizes above): light brand panel with a fluted glass background on the left half that blends into the white right half; form in a 28 px radius card with a soft shadow; 52 px tall fields with 12 px radius; titles 32/40 and tagline 40/48. The glass is never used inside the app.
- Landing page: same style as the sign-in screens. Hero with fluted glass behind a phone that plays a one-time demo of an order (under 5 s, final state shown with reduced motion); click-to-play video box; closing band with fluted glass; cards with 20 px radius and soft shadow; hero title 56/62 on desktop and 38/44 on mobile.
- Mode switch: moon icon (go dark) or sun icon (go light) next to the language selector; settings offer "Igual que mi equipo", "Claro" and "Oscuro". QR codes keep a white background in dark mode.

## Brand and tenancy
- Each shop (tenant) shows its own name and logo in customer views; "FixTrack" appears small in the footer ("Con la tecnología de FixTrack").
- Fictitious sample data: shop "Taller Electro Lima", customer "Lucía Torres", technician "Jorge Huamán", device "Samsung Galaxy A54", order code "7K2M-9QXA-C4RB1", prices in soles (S/ 180.00).

## Voice and copy
- Spanish (Peru), "tú" form, short and plain. Say what happened and what comes next.
- Use the domain terms: orden, presupuesto, diagnóstico, repuesto original / alternativo, listo para recoger, código de seguimiento.
- Error messages say the problem and the fix: "El teléfono debe tener 9 dígitos."
- Optional fields are marked "(opcional)"; no asterisks.
