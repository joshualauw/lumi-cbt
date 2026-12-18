# Architecture

> <One sentence: what the project is.> Domain: `GLOSSARY.md`. Behavior: specs.

## Overview

| | |
|---|---|
| Product | <mobile app / web app / API / CLI / library> |
| Platforms | <iOS, Android, web, ...> |
| Stack | <language + framework> |
| Constraints | <offline-first, small team, budget, ...> |

## Capabilities

<!-- One ### subsection per capability. Omit Strategy when Library/Docs/Why is enough. Mark unconfirmed items TBD or Inferred. -->

### <Framework / Language>
- **Library:** <name + version/variant>
- **Docs:** <MCP/Agent Tool name | URL | TBD>
- **Why:** <one-line reason>

### Storage
- **Library:** <ORM / client / engine>
- **Docs:** <MCP/Agent Tool name | URL | TBD>
- **Why:** <one-line reason>
- **Strategy:**
  - Engine & location: <database/storage, on-device / server / both>
  - Access: <ORM or client>
  - Migrations: <how>
  - Sensitive data: <where secrets live; encryption>
  - Sync / backup: <approach or None>

### Deployment
- **Library:** <tooling / none>
- **Docs:** <MCP/Agent Tool name | URL | TBD | —>
- **Why:** <one-line reason>
- **Strategy:**
  - Target: <app stores / host / containers>
  - Environments: <dev / staging / prod>
  - Build & release: <tooling, process>
  - Versioning: <scheme, cadence>
  - Monitoring: <tool or Deferred>

### UI
<!-- Omit if no UI. -->
- **Library:** <component library or custom>
- **Docs:** <MCP/Agent Tool name | URL | TBD>
- **Why:** <one-line reason>
- **Strategy:**
  - Look & feel: <few words>
  - Color: <primary; light/dark>
  - Type & spacing: <approach>
  - Accessibility: <touch targets, contrast, screen readers>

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
