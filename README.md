# Chatok · চাতক

**Climate-smart farming, field by field.**

Chatok is a bilingual (English / বাংলা) climate-adaptive agricultural decision-support app for smallholder farmers in Bangladesh. It combines field-level soil readings with simulated weather and climate intelligence to rank crops, warn about climate risks, plan idle land and test alternative decisions before a farmer invests.

<p align="center">
  <img src="docs/screenshots/fields-en.png" width="46%" alt="Fields dashboard"/>
  <img src="docs/screenshots/advice-en.png" width="46%" alt="Crop advice"/>
</p>

## The problem

Smallholder farmers make season-defining decisions with fragmented information: a soil test here, a weather forecast there, market guesswork everywhere. Climate change makes those decisions riskier. Chatok turns the pieces into one field-specific, explainable recommendation.

## What works in this build

- **Onboarding and language selection** in English and Bangla, switchable at any time.
- **Sign-in** with email or guest access since the prototype never sends credentials anywhere.
- **Field dashboard** with a 7-day weather card, soil health chips and quick actions.
- **Interactive field mapping**: tap to draw a polygon, remove corners, use the demo GPS location, and see area in decimals, acres and hectares.
- **Soil testing** with a simulated probe (saline coastal, healthy loam, waterlogged, dry spell) and validated manual entry. Every reading carries its source badge.
- **Transparent suitability engine** that scores crops from 0–100 against pH, salinity, moisture, temperature and forecast rainfall, with the exact positive and negative reasons.
- **Bilingual “Explain this result”** sheet. It restates engine inputs and reasons and falls back to a template if the (mock) explanation service fails.
- **Climate alerts** for heavy rainfall, waterlogging, dry spells and heat, with severity, time window and 2–4 recommended actions.
- **Unused-land planner** for short-duration crops, with total cost, income and likely-profit ranges, a budget/water filter and climate risk.
- **Climate what-if explorer** with rainfall, temperature and salinity sliders that re-rank crops instantly, plus per-crop ranking movement.
- **Profile and About** screens with language settings, data sources, uncertainty statements and the frontend-only notice.

## Demo flow

1. Choose **English** or **বাংলা**, then continue through onboarding.
2. Choose **Use demo account** and **Sign in** (or continue as guest).
3. On **Fields**, open **North paddy** → **Soil test**.
4. Pick **Saline coastal** or another preset → **Take reading** → **Save reading**.
5. Open **Advice** to see the new ranking; tap a crop to inspect its reasons, varieties and economics.
6. Tap **Explain this result** to open the AI-style explanation sheet.
7. From **More**, try the **Land planner** and **Climate what-if** tools.
8. Open **Alerts** to review forecast-driven warnings across every field.

## Voice input

Tap the microphone beside the field name in **Add field** or **Edit field**, or beside a measurement in **Soil test → Manual entry**. For a measurement, say one value at a time. Review the transcript and tap **Use text**, then edit or save it as usual.

Dictation uses English or Bangla based on the app language. It needs microphone permission and speech recognition support from the browser or Android device. The browser or device may process speech online. On the web, use HTTPS or localhost.

## Screens

| Fields | Field details | Planner | What-if |
| --- | --- | --- | --- |
| ![](docs/screenshots/fields-en.png) | ![](docs/screenshots/field-details.png) | ![](docs/screenshots/planner.png) | ![](docs/screenshots/what-if.png) |


## Tech stack

- **Flutter 3.50 / Dart 3.14**, Material 3
- **Riverpod 3** for state and dependency wiring
- **go_router 18** with hash routing (works on GitHub Pages without server rewrites)
- **intl** for locale-aware numbers and dates
- **Hind Siliguri** bundled font (SIL Open Font License) for complete Bangla coverage
- **No third-party map tiles**: the field map is a self-contained `CustomPainter`, so the prototype works offline and needs no API key

## Architecture

Feature-first clean architecture. Each feature owns its domain, data and presentation layers; only the domain and data layers are shared through provider interfaces.

```text
lib/
├── core/
│   ├── l10n/              bilingual text, locale controller
│   ├── router/            go_router configuration
│   ├── theme/             colors, spacing, Material 3 theme
│   ├── utils/             formatters, geometry, Bengali digits
│   └── widgets/           shared cards, buttons, chips, map frame
├── features/
│   ├── onboarding/        language choice + onboarding art
│   ├── auth/              mock auth domain/data/UI
│   ├── fields/            fields, polygon geometry, map, editor
│   ├── weather/           forecast entity, mock Open-Meteo-shaped data
│   ├── soil/              probe, manual readings, interpretation
│   ├── advice/            crop table, suitability engine, AI explanation
│   ├── alerts/            threshold-based alert engine
│   ├── planner/           unused-land planner
│   ├── whatif/            scenario sliders and ranking shift
│   ├── more/              profile, settings, about
│   ├── shell/             bottom navigation
│   └── splash/
├── l10n/                  app_en.arb, app_bn.arb
└── main.dart
```

The suitability engine and alert engine are pure Dart and unit tested. All crop requirements, economics and planting windows live in one mock repository, so a database-backed implementation can replace it without touching the UI.

## Run locally

```bash
flutter pub get
flutter run -d chrome        # or: flutter run
```

Build a release web bundle:

```bash
flutter build web --release
```

If your local Flutter install reports `IconTreeShakerException: The font-subset utility is missing`, build with `--no-tree-shake-icons` or run `flutter doctor` to repair the SDK. This is a local tooling issue, not an app error.

## Tests

```bash
flutter test
```

Covered:

- ranking changes across healthy, saline, waterlogged and dry readings
- planting-window exclusion
- simulated probe ranges and source labelling
- polygon area and centroid geometry
- bilingual landing-screen smoke test

## Vision

Climate vulnerability assessments, long-term soil and climate monitoring, community climate reports, crop-damage recovery guidance and rotation/multi-season planning are documented as future work. A real Bluetooth soil probe can replace the simulated probe behind the same domain contract.

## License

MIT. See [License](LICENSE).