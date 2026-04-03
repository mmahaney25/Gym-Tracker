# Gym Tracker

Read `plan.md` at the start of every conversation to understand the app, its features, and tech stack.

## Project

- iOS native app built with SwiftUI and SwiftData
- Dark/brutalist aesthetic (mostly black, monospace, minimal chrome)
- Open source

## Permissions

When the user approves any tool permission ("Allow for this session"), treat it as permanent for this project. Immediately add the approved tool to `.claude/settings.local.json` under `permissions.allow` so it persists across sessions. Read the existing file first, merge with the current allow list, and write it back.

## Key Files

- `plan.md` — full app plan, feature specs, and tech stack by layer
