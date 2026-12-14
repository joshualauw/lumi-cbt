# pdf-export Specification

## Purpose

Lets the user generate and save a readable, offline PDF report of their Thoughts, Diary, and Supplements for personal review or sharing with a therapist, optionally scoped to a date range.

## Requirements

### Requirement: Export as PDF asks for a date range before saving
Tapping Export as PDF SHALL open a dialog titled "Export as PDF" offering two choices: All time (selected by default) and Custom range, with Cancel and Export PDF actions. Choosing Custom range SHALL let the user pick a start date and an end date (start on or before end). Dismissing or cancelling SHALL write nothing and show no message.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PE-001 | Default selection | user taps Export as PDF | the dialog opens with All time selected by default |
| PE-002 | Custom range dates | user selects Custom range | start and end date fields are shown and editable |
| PE-003 | Invalid range prevented | user picks a start date after the end date | Export PDF is disabled or the range is constrained so start is on or before end |
| PE-004 | Cancelled | user taps Cancel, taps outside, or goes back | the dialog closes, nothing is written, and no message is shown |

### Requirement: Export as PDF saves a readable file without changing stored data
When the user confirms Export PDF, the app SHALL generate the PDF report, open Android's save dialog suggesting `lumi-report-YYYY-MM-DD.pdf` with today's date, write the PDF where the user chooses, and show "PDF report saved". Closing the save dialog SHALL show no message; write failure SHALL show "Could not save the PDF report". Export SHALL NOT modify any stored data and SHALL work even when nothing has been recorded yet.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PE-005 | Suggested filename | user exports a PDF on 14 December 2026 | the save dialog suggests lumi-report-2026-12-14.pdf |
| PE-006 | Saved | user chooses a save location | the PDF bytes are written and PDF report saved is shown |
| PE-007 | Save dialog dismissed | user closes the save dialog without saving | nothing is written and no message is shown |
| PE-008 | Save fails | writing the file fails | Could not save the PDF report is shown and stored data is unchanged |
| PE-009 | Empty database | no thoughts, diary entries, or supplements exist | a valid PDF report is still saved with empty-state notes |
| PE-010 | Data untouched | a PDF export finishes | all stored thoughts, ratings, exercises, diary entries, exposures, daily basics, and supplements remain unchanged |

### Requirement: Page 1 shows a combined Overview of Thoughts and Diary
The first page of the PDF report SHALL present the report header (Lumi CBT, export date, and selected date range) followed by a combined Overview containing a Thoughts summary (total thoughts, rescored count, average belief shift from baseline to latest rating across rescored thoughts, current belief-band counts, and exposure count with average score) and a Diary summary (days logged, mood distribution by mood label, mood-over-time visual trend, and daily basics averages and counts).

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PE-011 | Header metadata | user exports All time on 14 December 2026 | Page 1 shows Lumi CBT, the export date, and All time |
| PE-012 | Custom range header | user exports 1 November to 13 December 2026 | Page 1 shows the selected date range |
| PE-013 | Thoughts overview metrics | rescored thoughts and exposures exist in range | Page 1 shows thought counts, average belief shift, belief-band breakdown, and exposure count with average score |
| PE-014 | Diary overview metrics | diary entries and daily basics exist in range | Page 1 shows days logged, mood distribution, mood trend, and sleep average with movement and eating counts |

### Requirement: Thoughts appear regardless of date range while the range scopes their changes
The Thoughts section SHALL include every thought created on or before the range end (all thoughts for All time). For a custom range, each thought SHALL show its baseline belief rating entering the range followed by rescores within the range, and only exposures (with their exercise comparisons) whose day falls within the range. Attempted exercises SHALL show their current saved answers and doneness; unattempted exercises SHALL be omitted.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PE-015 | Earlier thought included | a thought was created before the custom range and rescored inside it | the thought appears with its entering baseline rating, the in-range rescore, and in-range exposures |
| PE-016 | Out-of-range exposures excluded | a thought has one exposure before the custom range and one inside it | only the in-range exposure and its comparisons appear under that thought |
| PE-017 | Future thought excluded | a custom range ends on 30 November and a thought was created on 5 December | that thought is not included in the report |
| PE-018 | Attempted exercises only | a thought has Detective filled and Control check unattempted | Detective with its answers and doneness is shown and Control check is omitted |

### Requirement: Diary section shows days in range without numeric mood scores
The Diary section SHALL list each day within the date range that has a diary entry, daily basics, or an exposure, showing the date, mood as a face icon and label (never as a number), daily basics values and notes, diary text, and a compact summary of exposures faced that day.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PE-019 | Mood shown without numbers | a day has mood Good | the PDF renders the Good face icon and label and no numeric mood score |
| PE-020 | Day with only basics or exposure | a day has daily basics or an exposure but no diary entry | the day still appears in the Diary section with its logged items |
| PE-021 | Diary filtered by range | a diary entry exists outside the custom range | it is omitted from the Diary section and Diary overview |

### Requirement: Supplements section includes all five supplements in full
The Supplements section SHALL include the user's current Coping kit, Knowing yourself (Good, Neutral, and Bad), People around me (grouped with comfort levels and notes), Assertiveness regulator (Passive, Assertive, and Aggressive), and all Positive goals (regardless of each goal's month or year period, ordered by creation time rather than goal period).

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PE-022 | All supplements included | user exports with a custom date range | all five supplements appear in full, including Positive goals from any month or year |
| PE-023 | Empty supplement handled | a supplement has no saved items | the section notes that nothing is recorded yet instead of failing |

### Requirement: Export as PDF dialog is accessible
Each choice row and action button in the Export as PDF dialog SHALL be at least 48 high and carry clear accessible labels.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PE-024 | Touch targets | the Export as PDF dialog is open | All time, Custom range, date pickers, Cancel, and Export PDF are each at least 48 high |
