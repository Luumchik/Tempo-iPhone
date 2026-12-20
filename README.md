<div align="center">

<img src="TempoPhone/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="128" alt="Tempo icon">

# Tempo for iPhone

**The iPhone companion to [Tempo for Mac](https://github.com/Luumchik/Tempo): the same design, goals, focus and history, in your pocket.**

![Platform](https://img.shields.io/badge/platform-iOS%2017%2B-lightgrey?logo=apple)
![Swift](https://img.shields.io/badge/Swift-5-orange?logo=swift)
![UI](https://img.shields.io/badge/UI-SwiftUI-blue)
![Languages](https://img.shields.io/badge/languages-10-brightgreen)
![Status](https://img.shields.io/badge/status-design%20preview-yellow)

English · [Русский](README.ru.md)

</div>

---

<p align="center">
  <img src="docs/overview.png" width="19%" alt="Overview">
  <img src="docs/apps.png" width="19%" alt="Apps">
  <img src="docs/focus.png" width="19%" alt="Focus">
  <img src="docs/history.png" width="19%" alt="History">
  <img src="docs/settings.png" width="19%" alt="Settings">
</p>

## ⚠️ Demo mode

iOS does not let a regular app measure how long you spend in other apps, and Tempo uses only public APIs. So in this version **the numbers, apps and charts are generated** to let you check the design, the layout and the interactions. Nothing is read from your phone, and no real usage is tracked.

The goals, focus session controls, block list, category overrides, theme and language all work in the interface, but blocking is not enforced on the system.

## What's inside

- **Overview.** A greeting with today's time and your daily goal ring, productive share, day streak, pickups, a category donut and top apps.
- **Apps.** Time per app for today, 7 or 30 days, search, a category chart, and the option to change any app's category.
- **Focus.** 25, 50, 90 and 120 minute sessions, rules for what to block, and a block list with suggestions based on distracting apps.
- **History.** Daily average, productive time per day, best day and total, plus a stacked chart by day for 7 or 30 days.
- **Settings.** System, light and dark themes, 10 interface languages that apply instantly, and the daily goal from 30 minutes to 12 hours.
- **10 languages.** English, 中文, हिन्दी, Español, Français, العربية, বাংলা, Português, Русский and اردو, with right-to-left layout for Arabic and Urdu.

## Requirements

- iOS 17 or newer (iPhone)
- Xcode 15 or newer to build

## Build and run

```bash
git clone https://github.com/Luumchik/Tempo-iPhone.git
cd Tempo-iPhone
open TempoPhone.xcodeproj
```

Pick an iPhone simulator or your device and press **⌘R**. There are no external dependencies.

> The bundle ID is the placeholder `com.example.TempoPhone`. To run on a real device, set your own bundle ID and team under *Signing & Capabilities*.

## Project structure

```
TempoPhone/
├── TempoPhoneApp.swift   App entry point and theme
├── Screens.swift         Overview, Apps, Focus, History, Settings and the tab bar
├── Components.swift      Cards, rings, charts and other shared views
├── PhoneStore.swift      State, goal, focus session, block list and generated demo data
├── Model.swift           Categories and productivity types
├── Theme.swift           Colors and styling
├── Lang.swift            Language selection and tr()
├── Strings.swift         Strings specific to the iPhone version, and ptr()
├── Translations.swift    Translation tables shared with the Mac app
└── Assets.xcassets       App icon
```

## Localization

Russian is the source language. Strings in code are Russian, wrapped in `tr("…")` or `ptr("…")`. The translation tables are the same as in the Mac app, and `Strings.swift` adds the strings that exist only on iPhone. A missing translation falls back to English, then to the Russian original.

## Related

- [Tempo for Mac](https://github.com/Luumchik/Tempo): the real tracker with focus blocking, system monitor and fan control.

## Author

Made by [@Luumchik](https://github.com/Luumchik).
