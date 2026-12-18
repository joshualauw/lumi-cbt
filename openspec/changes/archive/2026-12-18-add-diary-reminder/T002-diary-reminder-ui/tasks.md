# Tasks

## 1. Notification Section & Settings Integration

- [x] 1.1 [feat] Add optional `Widget? trailing` to `SettingsTile` (`lib/features/settings/widgets/settings_tile.dart`) without altering existing Interface, Storage, or About tiles — verify `flutter analyze` passes
- [x] 1.2 [feat] Create `NotificationSection` (`lib/features/settings/widgets/notification_section.dart`) with the `Notification` header, `Diary reminder` tile (`Icons.notifications_outlined`, `Off` or formatted clock time, `Switch`), permission check + `showTimePicker` flow, permission-denied snackbar messages, and wire it into `SettingsScreen` (`lib/features/settings/screens/settings_screen.dart`) between `InterfaceSection` and `StorageSection` (mockup: f1, f2, f3) — verify `flutter analyze` passes
- [x] 1.3 [test] Update `test/features/settings/screens/settings_screen_test.dart` (and add `test/features/settings/widgets/notification_section_test.dart`) to cover section order, default Off state, enabling with `showTimePicker`, cancelling picker, notification/exact-alarm permission denial messages, changing time while On, turning Off, remembering last time, usable while Storage actions are busy, touch target, and semantics — verify `flutter test test/features/settings/ test/app/ test/theme/` passes (covers SE-001, SE-002, DR-001, DR-002, DR-003, DR-004, DR-005, DR-006, DR-007, DR-008, DR-009, DR-010, DR-011, DR-012)

## Workflow follow-up

- Delete the throwaway `test/mockups/add_diary_reminder_mockup.dart`, keeping `mockup.html` and `frames/*.png`.
- Run `flutter analyze` and the full `flutter test` suite before archiving.
- Run `/opsx-archive` once all tasks are complete. After archive, hand the proposed `GLOSSARY.md` (`Settings` feature row) and `ARCHITECTURE.md` (`flutter_local_notifications`, `timezone`, `flutter_timezone`, Gradle desugaring) updates to `/domain-expert` and `/architect`.
