---
status: done
depends_on: [T002]
---

# Design

## Context

After T002 the Coping kit screen shows the list or the empty message from `copingMethodsProvider`, and `SupplementItemsDao.addItem` exists. Dialogs in the app are `AlertDialog`s shown with `showDialog`, such as `RescoreDialog` and `confirmDelete`. The thought forms keep their rules in pure Dart under `logic/` and show an error under the field until the user types. See the specs `coping-kit` and the mockup frames "Add coping method dialog".

## Goals / Non-Goals

**Goals:**
- A floating Add coping method button and a dialog that adds a method under the rules in the spec, reusable by Edit in T004.

**Non-Goals:**
- No edit or delete yet, and no limit on the length of a name or details.

## Decisions

- **Input and rule**: `features/supplements/logic/coping_method_input.dart` holds `CopingMethodInput(name, details)` (both trimmed) and `copingMethodNameError(String)` returning `copingMethodNameRequiredMessage` ("Name your coping method") for text that is empty after trimming, otherwise null. Rationale: pure Dart, tested without Flutter, and the same rule serves Add and Edit (CK-014, CK-015, CK-023).
- **Dialog**: `widgets/coping_method_dialog.dart` with `showCopingMethodDialog(context, {String heading, CopingMethodInput? initial})` returning the saved input or null. It is an `AlertDialog` titled by `heading` ("Add coping method" here, "Edit coping method" in T004) with a single-line outlined `Coping method` field (`maxLines: 1`, sentence capitalisation, `textInputAction: next`) and a multi-line outlined `Details` field (`minLines: 3`, `maxLines: null`) inside a `SingleChildScrollView`, then Cancel and Save. Save checks the rule: on an error it shows the message under the name field and stays open; typing in the name clears it. Cancel, tapping outside and Back return null (CK-017). Alternative: a full-screen form, rejected because the request is a dialog.
- **Add button**: `CopingKitScreen` gets `floatingActionButton: FloatingActionButton(tooltip: 'Add coping method', child: Icon(Icons.add))`. A result from the dialog is passed to `addItem(copingKit, name, details)`, and the new card shows at the top through the stream. The list gets bottom padding so the button never covers the last card.
- **Empty details**: saved as empty text, so the card shows no details line (CK-013).
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [The dialog stays open if the database write fails] → The write is a local insert; failure is not expected, and nothing partial is saved because it is one insert.
- [Long text makes the dialog tall] → The content scrolls, and the dialog is limited by the screen.
