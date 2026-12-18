# Architecture

> <One sentence: what the project is.> Domain: `GLOSSARY.md`. Behavior: specs.

## Overview

| | |
|---|---|
| Product | <mobile app / web app / API / CLI / library> |
| Platforms | <iOS, Android, web, ...> |
| Stack | <language + framework> |
| Constraints | <offline-first, small team, budget, ...> |

## Libraries

| Role | Library | Why |
|---|---|---|
| Framework | | |
| Data / ORM | | |
| UI | | |
| State | | |
| Navigation | | |
| Validation | | |
| Testing | | |
| Tooling | | |

<!-- Drop rows that do not apply. Mark unconfirmed items TBD or Inferred. -->

## Structure

```
<root>/
├── <folder>/    # purpose
└── <folder>/    # purpose
```

| Rule | Decision |
|---|---|
| Organization | <by feature / by layer / hybrid> |
| Tests | <location; framework restrictions> |
| Naming | <files, components, modules> |

## Storage

| | |
|---|---|
| Engine | <database/storage> |
| Location | <on-device / server / both> |
| Access | <ORM or client> |
| Migrations | <how> |
| Sensitive data | <where secrets live; encryption> |
| Sync / backup | <approach or None> |

## Deployment

| | |
|---|---|
| Target | <app stores / host / containers> |
| Environments | <dev / staging / prod> |
| Build & release | <tooling, process> |
| Versioning | <scheme, cadence> |
| Monitoring | <tool or Deferred> |

## UI

<!-- Omit if no UI. -->

| | |
|---|---|
| Look & feel | <few words> |
| Color | <primary; light/dark> |
| Type & spacing | <approach> |
| Components | <library or custom> |
| Accessibility | <touch targets, contrast, screen readers> |

## Future plans

> Ideas to discuss, not decisions. Nothing here is a requirement: do not build, design around, or cite it as a constraint until it moves into the sections above.

| Idea | Why it might matter | Notes |
|---|---|---|
| <possible later direction> | <what it would give> | <doubts, links, or "—"> |

## Open

| Item | Status | Needs |
|---|---|---|
| <decision> | Open / Deferred | <what unblocks it> |

Not yet covered: <testing, state, navigation, error handling, security, CI/CD, ...>
