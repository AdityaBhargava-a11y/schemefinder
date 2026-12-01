# schemefinder

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# SchemeFinder

**Never miss a government benefit.** SchemeFinder helps Indian citizens—students, farmers, women, senior citizens, and low-income families—discover Central and State government schemes, scholarships, subsidies, and pensions they qualify for.

## Features
- **Simple, High-Contrast Bilingual UI:** Full English and Hindi (`हिंदी`) interface toggle, large tap targets, and system light/dark theme support.
- **Voice Input (`hi_IN` & `en_IN`):** Speak your situation directly into the eligibility form on supported mobile/desktop devices.
- **Live & Mock Modes:** Works offline out-of-the-box with realistic mock schemes (`USE_MOCK=true`) or connects to a live FastAPI + AI search backend (`USE_MOCK=false`).
- **Source Verification & Document Checklist:** Highlights official `.gov.in` / `.nic.in` sources, flags urgent deadlines within 15 days, and saves personal document checklists locally per scheme.

## Quick Setup
1. Install the Flutter SDK and run `flutter doctor`.
2. Install dependencies:
   ```bash
   flutter pub get