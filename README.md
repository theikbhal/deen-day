# Deen Day 🌙
macOS SwiftUI app for daily / weekly / monthly deen habits. Blue theme, dark mode.

## Install
```bash
cd ~/workspace/DeenDay
bash scripts/install.sh     # build, icon, /Applications, Desktop shortcut
bash scripts/publish.sh     # needs gh; creates PUBLIC repo deen-day and pushes
```
Open in Xcode: `open Package.swift` (⌘R to run).

Date standard (ISO 8601): `2026-12-12`, `2026-W50` (Mon–Sun), `2026-12`, `2026`.
Extra Arabic words: `~/workspace/DeenDay/vocab.txt` (`arabic|transliteration|meaning`).
See Roadmap inside the app. Data: `~/Library/Application Support/DeenDay/state.json`.
