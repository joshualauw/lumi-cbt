---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and `specs/people-around-me/spec.md` and `specs/supplement-list/spec.md` for behavioral requirements.

Supplements are registered in `supplementCatalog` (`lib/features/supplements/widgets/supplement_catalog.dart`), which wires the Supplements list card, the intro info sheet, and the open route (`/supplements/<slug>/open`). Existing supplements (`coping_kit`, `things_i_like`) persist items in the generic `supplement_items` Drift table (`id`, `supplement`, `title`, `details`, `createdAt`, `updatedAt`), which is already backed up by `BackupDao` / `backup_codec.dart` and wiped by `Delete everything`.

## Goals / Non-Goals

**Goals:**
- Add `People around me` as the third supplement in `supplementCatalog` (`key: 'people_around_me'`, `slug: 'people-around-me'`, `icon: Icons.groups_outlined`).
- Persist each person in `supplement_items` using `title` for the person's trimmed name and compact JSON in `details` (`{"group":"family","comfort":5,"notes":"..."}`), requiring zero database schema migration.
- Render `PeopleAroundMeScreen` grouped under fixed headings (`Family`, `Friends`, `Work`, `Community`, `Others`), hiding empty groups, newest first within each group, with a floating `Add person` button and `PersonCard` ellipsis menu (`Edit`, `Delete`), showing comfort as `n/5`.
- Provide a dedicated `PersonFormScreen` (`/supplements/people-around-me/open/add` and `/supplements/people-around-me/open/:id/edit`) with `Name`, `Group` `ChoiceChip` wrap, `Comfort level` 1–5 slider (`Low` -> `High`, starting unset), optional `Notes`, and full-width `Save`.

**Non-Goals:**
- No new Drift table or schema migration.
- No word labels for comfort scores, custom free-text groups, or cross-links to Thoughts or Diary.

## Decisions

1. **Reuse `supplement_items` with JSON `details` vs. new Drift table**
   - **Decision:** Store each person as a `SupplementItem` with `supplement = SupplementKeys.peopleAroundMe`, `title = name`, and `details = jsonEncode({'group': group.name, 'comfort': comfort, 'notes': notes})` where `comfort` is an integer `1..5` (5 = highest comfort).
   - **Rationale:** Matches how `exercise_records.answers` stores structured JSON, avoids a schema bump (`schemaVersion` stays 12), and automatically inherits Backup export/import (`DB-031` already preserves supplement items) and `Delete everything` atomicity.
   - **Fallback safety:** Pure-Dart decoder (`PersonDetails.fromJsonString`) gracefully falls back to `PersonGroup.others`, comfort `3`, and empty notes if malformed JSON or an out-of-range value is encountered.

2. **Dedicated form screen vs. modal dialog**
   - **Decision:** Use a dedicated `PersonFormScreen` pushed via `go_router` (`/supplements/people-around-me/open/add` and `/supplements/people-around-me/open/:id/edit`) rather than an `AlertDialog`.
   - **Rationale:** With 5 wrapped Group chips, 3 Comfort `ChoiceBoxes`, and 2 text inputs (Name + multiline Notes), a full screen handles scrolling and the on-screen keyboard cleanly without cramped dialog overflow.

3. **Group selector widget**
   - **Decision:** Render the 5 groups (`Family`, `Friends`, `Work`, `Community`, `Others`) as Material 3 `ChoiceChip`s inside a `Wrap` with `Spacing.sm` spacing (each meeting 48dp touch height via `materialTapTargetSize: MaterialTapTargetSize.padded`).
   - **Rationale:** Five choices do not fit comfortably in a single horizontal `ChoiceBoxes` row on a 360dp phone screen; wrapped `ChoiceChip`s are native Material 3 and readable in both light and dark themes.

4. **Comfort level slider (`1–5`, `Low` -> `High`)**
   - **Decision:** Build a small `ComfortSlider` widget in `lib/features/supplements/widgets/comfort_slider.dart` modeled after `RatingPicker` / `SleepSlider` (`min: 1, max: 5, divisions: 4`). Header shows `Comfort level` on the left and the chosen score (`n/5`) or muted `Not set` on the right; ends are labelled `Low` and `High` with no word labels for individual scores. When `value == null`, the slider rests muted at `3` until moved.
   - **Rationale:** Matches Lumi's established unset-slider idiom while keeping comfort strictly numeric (`1` = harder to connect, `5` = highest comfort).

5. **Group vs. intra-group spacing**
   - **Decision:** Use a tighter gap (`Spacing.sm`) between person cards within the same group and a noticeably larger gap (`Spacing.xl`) before each subsequent group heading.
   - **Rationale:** Makes group boundaries visually scannable at a glance.

5. **ARCHITECTURE.md alignment**
   - No deviations from `ARCHITECTURE.md`. Pure-Dart model/codec lives in `lib/features/supplements/logic/people_around_me.dart`, widgets in `widgets/`, screens in `screens/`, and zero hard-coded colors outside `lib/theme/`.

## Risks / Trade-offs

- **[Corrupt JSON in manually edited backup]** -> `PersonDetails.fromJsonString` catches `FormatException` / type errors and falls back to safe defaults (`others`, `3`, `''`) instead of crashing the list screen.
- **[Edit route for deleted/missing id]** -> `PersonFormScreen` checks whether the target `SupplementItem` exists for `people_around_me`; if missing, it safely pops back to `/supplements/people-around-me/open`.
