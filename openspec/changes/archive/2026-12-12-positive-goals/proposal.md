# Proposal

## Why

The source CBT workbook (*CBT Toolbox for Children & Adolescents*) includes a positive goal-setting activity, but Lumi currently has no place to record and check off personal goals. Adding a calm, checklist-based **Positive goals** supplement scoped strictly to **Monthly** and **Yearly** periods lets the user plan ahead and review completed goals over time without turning Lumi into a noisy daily task manager.

## What Changes

- **Add `Positive goals` to the Supplements list**: list a fifth supplement card after `Assertiveness regulator`, with a flag/goal icon, the name `Positive goals`, and the hint `"Monthly and yearly goals you can check off"`.
- **Add the `Positive goals` screen**:
  - Title bar reading `Positive goals` with a back arrow and the standard supplement info icon (`SupplementInfoButton`).
  - A two-option `Monthly` / `Yearly` selector at the top, defaulting to `Monthly` on the current month (and `Yearly` on the current year).
  - Simple previous (`<`) and next (`>`) arrows flanking the selected period (`December 2026` in Monthly mode; `2026` in Yearly mode), allowing navigation into both past and future months and years.
  - A checklist of goals for the selected period (title + checkbox only), where tapping a checkbox toggles completion immediately in view mode.
  - A floating `+` button (`Add goal`) opening a single-field dialog (`Add goal`) to create a goal for the currently selected period; an ellipsis menu on each goal row with `Edit` (opening `Edit goal`) and `Delete` (using the standard delete confirmation).
- **Store goals in `supplement_items`**: persist goals under a new `positive_goals` supplement key with structured JSON (`scope`, `period`, `done`) in `details`, so JSON Backup export/import and Delete everything include Positive goals automatically with no database migration.

## Capabilities

### New Capabilities

- `positive-goals`: monthly and yearly positive goal checklists with period navigation, 1-tap completion toggling, add/edit dialogs, delete confirmation, and accessibility.

### Modified Capabilities

- `supplement-list`: list `Positive goals` as the fifth card after `Assertiveness regulator` and open its screen when tapped.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | positive-goals | — | Add `SupplementKeys.positiveGoals`, goal serialization/period helpers, Riverpod providers, `PositiveGoalsScreen` + goal card/dialog widgets, register `Positive goals` in `supplementCatalog`, and add unit and widget tests |

## Impact

- **Users and features** (`GLOSSARY.md`): Me and Therapist; adds a fifth entry to the `Supplements` table (`Positive goals`: monthly and yearly checklists of goals the user sets and checks off). No new standalone term needed in `Terms`.
- **Out of scope**: daily or weekly goals, goal notes/descriptions, due-date reminders/notifications, month/year jump picker dialog, or tying goals to thoughts.
- **Code**: `lib/features/supplements/` (`logic/supplement_keys.dart`, new `logic/positive_goals.dart`, `providers/supplement_providers.dart`, `widgets/supplement_catalog.dart`, new `widgets/positive_goal_card.dart`, new `widgets/positive_goal_dialog.dart`, new `screens/positive_goals_screen.dart`), plus tests under `test/features/supplements/`.
- **Data**: reuses existing `supplement_items` table (`supplement = 'positive_goals'`, `title = goal text`, `details = JSON {scope, period, done}`). No Drift schema change, no migration, and Backup export/import + Delete everything work automatically.
- **UI**: yes, so `mockup.html` is expected. It covers the `Positive goals` card in Supplements, the Monthly filled view, the Yearly empty view, and the `Add goal` dialog in both Light and Dark themes.
