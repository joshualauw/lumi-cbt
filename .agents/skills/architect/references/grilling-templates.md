# Grilling templates (ARCHITECTURE.md)

Question bank. New mode: run top to bottom. Existing mode: ask only what the repo did not answer.

**Rules**
- One theme per turn, 3–5 questions.
- State each **Default** as a recommendation with a reason: "I'd suggest X because Y. OK?"
- "You decide" is allowed: decide, mark `Decided by Claude`.
- After each theme, restate decisions in 1–3 lines.
- When a library is named, ask why and record it in one line.
- Feature or rule talk goes to `GLOSSARY.md` / specs; steer back to technical choices.
- Stop when every template section has an answer or `TBD`.

## 0. Frame
1. One sentence: what is it? (Read `GLOSSARY.md` instead if it exists.)
2. Product type? (mobile, web, API, CLI, library, desktop)
3. Builder's experience with the likely stack? (sets explanation depth and how conservative to be)
4. Hard constraints? (offline, budget, team size, compliance, deadlines, existing infra)

## 1. Platform & language
1. Target platforms?
2. Preferred language/framework, or recommend one? **Default:** fewest moving parts covering all platforms.
3. Is one codebase across platforms important?
4. Anything to avoid?

## 2. Libraries
Per role; skip what does not apply.

| Role | Ask | Default |
|---|---|---|
| Data / ORM | How does code reach storage? | One typed ORM with migrations |
| UI | Scratch or library? | Maintained library for the platform |
| State | Local or store? | Built-ins first, store when needed |
| Navigation | File-based or code-defined? | Framework convention |
| Validation | Which schema library? | One, shared across layers |
| Networking | Fetch or query/cache library? | Only if there is a remote API |
| Testing | Unit, integration, E2E? | Unit + integration; E2E for key journeys only |
| Tooling | Lint, format, types, package manager? | Strict types, one formatter, one manager |

## 3. Structure
1. Layout: by feature, by layer, hybrid? **Default:** by feature + small shared folder.
2. Where do tests live? (file-based routers treat every file in the routes folder as a route)
3. Where do config, scripts, docs live?
4. Naming conventions?
5. Single package or monorepo? **Default:** single unless there is a second deployable.

## 4. Storage
1. What kinds of data? (names only, no domain rules)
2. On-device, server, or both?
3. Which engine? **Default:** simplest that meets offline/sync needs.
4. How are schema changes migrated?
5. Sync, backup, export, encryption at rest?
6. Where are secrets and tokens kept?

## 5. Deployment
1. Where does it run in production?
2. Environments: dev only, or dev/staging/prod?
3. How is a build released? **Default:** the framework's own build/release service.
4. Versioning and cadence?
5. Monitoring or crash reporting now, or later?

## 6. UI
Skip if no UI.
1. Look and feel in a few words?
2. Primary color; light/dark?
3. Type and spacing: system or custom?
4. Component library or custom?
5. Accessibility baseline?
6. Reference apps?

## 7. Open
1. What is undecided, and what unblocks it?
2. What is deliberately postponed?

Close: name missing foundations (testing, state, navigation, error handling, security, CI/CD,
observability) and ask which matters next.
