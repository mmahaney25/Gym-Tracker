

⏺ Updated version:

  ---
  Gym Tracker - App Plan BAREBONES

  Design

  - Minimalist, dark/brutalist aesthetic (mostly black)

  Core Feature: Workout Log (Spreadsheet View)

  A Google Sheets-style spreadsheet for logging workouts. The
   exercise name sits above the table as a header, and the
  table below tracks the data per set:
  ┌─────┬──────┬─────────┬──────┐
  │ Set │ Reps │ Weight  │ Time │
  ├─────┼──────┼─────────┼──────┤
  │ 1   │ 10   │ 135 lbs │ N/A  │
  ├─────┼──────┼─────────┼──────┤
  │ 2   │ 8    │ 145 lbs │ N/A  │
  ├─────┼──────┼─────────┼──────┤
  │ 3   │ 6    │ 155 lbs │ N/A  │
  └─────┴──────┴─────────┴──────┘

  Cell Flexibility

  - Reps and Weight cells can each be switched between their
  default value, Time, or N/A
  - This allows logging exercises like planks (time-based, no
   weight) or bodyweight movements (no weight) cleanly

  Goals Box

  - At the end of each exercise (after all sets), there is a
  Goals box
  - Required field the user fills out after completing their
  sets
  - Purpose: capture intent/targets for next session (e.g.,
  "increase weight by 5 lbs", "hit 12 reps next time")

  Reports Page

  A single Reports page with four report views:

  1. Weekly - summary of the past week
  2. Monthly - summary of the past month
  3. Yearly - summary of the past year
  4. All-Time - cumulative stats across all recorded workouts

  ---
  Phase 2 (phase2.md)

  AI Auto-Fill Goals

  - The Goals box should be auto-filled by AI based on past
  performance and progression trends
  - Phase 1 uses manual input; Phase 2 replaces it with
  intelligent suggestions

  Motivation Page

  - A dedicated page with AI-generated motivational content

  Future Photo Projection

  - Users upload a photo of themselves
  - AI generates a projected image of what they could look
  like in the future based on their training goals

  ---
  Want me to write these to the files now?

should be open source costume loads phase 2

  ---
  Platform: iOS Native (SwiftUI)

  Tech Stack by Layer

  Layer 1: Data Model — SwiftData
  - @Model classes: Workout, Exercise, SetEntry, Goal
  - Relationships between models
  - On-device storage, no backend for Phase 1
  - CloudKit sync available later if needed

  Layer 2: Spreadsheet View — LazyVGrid + @Bindable
  - LazyVGrid for the spreadsheet layout
  - Editable TextField/Picker per cell type (reps/weight/time/N/A)
  - Cell-type switching via context menu or tap-to-toggle
  - Goals box as TextEditor pinned below the grid

  Layer 3: Session Flow — NavigationStack
  - NavigationStack: workout list → active session → exercise detail
  - Sheet presentation for exercise picker
  - Minimal navigation, possibly single-screen tab-less design

  Layer 4: Design System — Custom Theme
  - Theme struct: colors, fonts, spacing
  - SF Mono or custom industrial typeface
  - Pure black background, white/gray text, one accent color
  - Custom ButtonStyle, TextFieldStyle

  Layer 5: Reports — Swift Charts
  - Apple Charts framework for visualizations
  - Or raw number tables (brutalist style) via Grid layouts
  - @Query with date predicates for week/month/year/all-time

  Layer 6: AI (Phase 2)
  - Option A: Apple on-device Foundation Models (local, free, private)
  - Option B: Claude API for smarter goal suggestions
  - Photo projection via external image generation API