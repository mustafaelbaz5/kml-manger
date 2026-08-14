# CLAUDE.md — KML Manager (Flutter Desktop)

This file is read by Claude Code at the start of every session. Follow it exactly.
For the full phased roadmap, see @PLAN.md — do not re-derive scope from memory, read it.

## 1. What this project is

KML Manager is a **Windows desktop Flutter app** used after agricultural land
mapping in Google Earth. It imports a KML file (polygons = land parcels),
analyzes it, shows statistics and problems, lets the user inspect/fix
metadata and geometry on a satellite map, and exports a corrected KML.
The original KML file must **never** be modified in place.

This is a sibling app to an existing Flutter project (HiyazaFinder-style
structure). Reuse its `core/` conventions — do not reinvent them.

## 2. Architecture (do not deviate without asking)

- **Flutter** = UI, state (Bloc/Cubit), map rendering, user interaction, export trigger.
- **Python** (bundled as a standalone `.exe` via PyInstaller, launched as a local
  subprocess on app start) = KML parsing, geometry engine (shapely), gap/overlap
  detection, KML generation.
- Communication: **HTTP over `127.0.0.1:<port>`** (FastAPI on the Python side).
  Flutter talks to it through `core/api/dio_factory.dart` with a distinct base URL,
  not a new HTTP client.
- Flutter owns the Python process lifecycle: start it on app launch, health-check it,
  kill it on app close. Never assume it's already running.
- Never let Flutter parse KML/XML or do geometry math directly — that belongs in Python.

## 3. Project structure rules

- Follow the **existing `lib/core/` and `lib/features/<name>/` pattern exactly**
  (see `features/about/` as the reference example: `data/`, `ui/widgets/`, `ui/<name>_screen.dart`).
- New feature root: `lib/features/kml_manager/` — split further per phase
  (e.g. `import/`, `analysis/`, `map/`, `duplicates/`, `editing/`, `geometry_qc/`, `export/`)
  only if a sub-area grows large enough to need its own `data/domain/ui`. Don't
  pre-split prematurely — start flat inside `kml_manager/` and split when a
  folder exceeds ~6-8 files.
- Every Cubit gets its own `state` + `cubit` files, same as `app_settings_cubit.dart`.
- API calls go through a `data/` repository/datasource, never straight from UI.

## 4. File size & widget rules (hard rule, not a suggestion)

- **No file should try to do more than one job.** If a screen file grows past
  roughly ~150-200 lines because of widget markup, extract the widget.
- **Every reusable piece of UI is its own file** inside
  `lib/features/kml_manager/ui/widgets/` (feature-local) or `lib/core/widgets/ui/`
  (if genuinely shared across features, e.g. a generic stat card).
- One widget class per file. File name = snake_case of the widget name
  (e.g. `problem_stat_card.dart` → `ProblemStatCard`).
- Never inline a widget that's used more than once — extract it, even if small.
- Screens (`*_screen.dart`) should mostly assemble widgets, not build UI inline.
- Before creating a new widget, check `lib/core/widgets/` first — reuse or extend,
  don't duplicate.

## 5. Naming conventions

- `snake_case.dart` file names, matching existing project.
- Classes: `PascalCase`. Cubits: `<Name>Cubit` / `<Name>State`.
- Repositories: `<Feature>Repository` (interface in `domain/`, impl in `data/`).
- API endpoints/DTOs: name fields exactly as the Python service returns them —
  do not silently rename fields between layers without a documented mapping.
- Keep parcel/KML domain terms consistent with the terms in @PLAN.md
  (Title, ID, Description, polygon, placemark) — do not invent synonyms.

## 6. UI/UX requirements

- **App is Arabic-first**: RTL layout (`Directionality`), Arabic strings as the
  default locale, using `core/localization/localization_manager.dart` — do not
  hardcode Arabic strings inline in widgets.
- **Theming**: light and dark mode minimum, built on the existing
  `theme_data_light.dart` / `theme_data_dark.dart` pattern. Any new color must go
  through `app_colors.dart` / `custom_colors.dart`, never a raw hex in a widget.
- UI must look professional and organized: consistent spacing via `spacing.dart`,
  consistent text styles via `app_text_styles.dart`. No ad-hoc `TextStyle(...)` in widgets.
- Consult the `frontend-design` skill before building any new screen or widget
  for visual/layout decisions.

## 7. Safety rules (do not violate)

- Never overwrite or mutate the original imported KML file. All edits happen on
  an in-memory/working copy; export always writes a **new** file.
- Geometry auto-fix only applies to differences **below the configurable
  threshold** set in settings. Anything above threshold requires an explicit
  before/after preview and user approval before it's applied.
- Do not implement Phase N+1 functionality while working on Phase N. Finish and
  confirm a phase before moving on, per @PLAN.md.
- Do not implement database/Excel matching (the historical "198 ID" problem) —
  it is explicitly out of scope until told otherwise.

## 8. Working style

- If a requirement in @PLAN.md is ambiguous, ask before implementing — do not
  guess and silently proceed on anything touching architecture, data model, or
  destructive operations.
- Prefer small, reviewable commits/diffs per phase step over one giant change.
- When a phase is done, summarize what changed and what's left before starting the next one.
