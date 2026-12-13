---
status: done
depends_on: [T001]
---

# Design

## Context

`T001` implemented Knowing yourself behavior inside the existing `things_i_like*` files and `ThingsILike*` symbols. To keep code and `GLOSSARY.md` naming consistent (`ARCHITECTURE.md` Naming rule), `T002` renames the source files, test files, Dart symbols, and in-app route slug to `knowing_yourself` / `KnowingYourself` while keeping the persisted `'things_i_like'` key value untouched.

## Goals / Non-Goals

**Goals:**
- Rename `things_i_like*` source and test files to `knowing_yourself*`.
- Rename `ThingsILike*` / `thingsILike*` Dart symbols and `slug: 'things-i-like'` to `KnowingYourself*` / `knowingYourself*` and `slug: 'knowing-yourself'`.
- Preserve `'things_i_like'` as the persisted `SupplementKeys.knowingYourself` string value so existing local DB rows and JSON backups remain 100% compatible.

**Non-Goals:**
- Changing behavior, UI, or persisted `'things_i_like'` database/backup values.

## Decisions

1. **Keep `'things_i_like'` as the persisted value:**
   Rename `SupplementKeys.thingsILike` to `SupplementKeys.knowingYourself = 'things_i_like'` with a comment noting the stored string must stay `'things_i_like'` for DB and backup compatibility.

2. **File and symbol renames:**
   - `lib/features/supplements/logic/things_i_like.dart` -> `knowing_yourself.dart`
   - `lib/features/supplements/screens/things_i_like_screen.dart` -> `knowing_yourself_screen.dart` (`KnowingYourselfScreen`)
   - `lib/features/supplements/screens/things_i_like_edit_screen.dart` -> `knowing_yourself_edit_screen.dart` (`KnowingYourselfEditScreen`)
   - `thingsILikeProvider` -> `knowingYourselfProvider`
   - `thingsILikeSupplement` -> `knowingYourselfSupplement` (`slug: 'knowing-yourself'`), `thingsILikeEditTitle` -> `knowingYourselfEditTitle`
   - Matching test files in `test/features/supplements/logic/` and `test/features/supplements/screens/` renamed to `knowing_yourself*`.
