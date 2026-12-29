# Static analysis rules

Every Java and TypeScript project runs these tools in the build. The build
fails on any finding. Fix the code. Never turn a rule off to pass. A
suppression needs a one-line reason next to it. Only generated code may be
excluded, by path.

## Java: Checkstyle

Base: `google_checks.xml`, with severity `error`. Maven: `maven-checkstyle-plugin`
with `failOnViolation=true` and `violationSeverity=warning`. Run in the
`verify` phase.

Add these checks on top of the base:

| Check | Setting | Why |
|---|---|---|
| `MagicNumber` | ignore -1, 0, 1, 2 | Named constants |
| `MultipleStringLiterals` | allowed 1, ignore empty string | Named constants |
| `IllegalCatch` | `Exception`, `Throwable`, `RuntimeException` | Catch specific errors |
| `IllegalThrows` | same list | Throw specific errors |
| `EmptyCatchBlock` | no exceptions | No hidden errors |
| `AvoidStarImport` | on | Clear imports |
| `UnusedImports` | on | Clean code |
| `MissingSwitchDefault` | on | Complete branches |
| `FinalClass`, `HideUtilityClassConstructor` | on | Safe classes |
| `HiddenField` | ignore constructor and setter | No shadowed names |
| `MethodLength` | max 60 | Small methods |
| `ParameterNumber` | max 5 | Small signatures |
| `CyclomaticComplexity` | max 10 | Few branches |
| `NPathComplexity` | max 100 | Few paths |
| `ReturnCount` | max 3 | Simple flow |
| `TodoComment` | format `TODO` | No dead notes |

SQL text, routes and messages sit in constants classes. Skip
`MultipleStringLiterals` for them with a `checkstyle-suppressions.xml` entry on
the class name pattern `.*(Constants|Sql)`.

`google_checks.xml` uses 2-space indent. Keep it.

## Java: SpotBugs

Maven: `spotbugs-maven-plugin` with `effort=Max`, `threshold=Medium` and
`failOnError=true`. Run in the `verify` phase.

Add the plugin `com.h3xstream.findsecbugs:findsecbugs-plugin`. It finds
injection, weak crypto, unsafe deserialization and path traversal.

All bug categories are on. Do not select a subset.

Exclusions go in `spotbugs-exclude.xml`. Allowed: generated classes by package.
Each exclusion has an XML comment with the reason.

For `EI_EXPOSE_REP` and `EI_EXPOSE_REP2`, copy the mutable value or return an
immutable one. Exclude the bug only for a class that a framework builds, and
write the reason.

## TypeScript: ESLint

Use flat config `eslint.config.mjs` with `typescript-eslint`. Run
`eslint . --max-warnings 0` in the build and in CI. Turn on type-aware rules
with `parserOptions.projectService: true`.

Extend these presets:

- `eslint.configs.recommended`
- `tseslint.configs.strictTypeChecked`
- `tseslint.configs.stylisticTypeChecked`
- `eslint-plugin-security` recommended preset

The presets already turn on `no-explicit-any`, `no-floating-promises`,
`no-misused-promises`, `no-non-null-assertion` and `no-unused-vars`. Keep them
at `error`.

Add these rules:

| Rule | Setting | Why |
|---|---|---|
| `@typescript-eslint/consistent-type-imports` | error | Clean imports |
| `@typescript-eslint/explicit-module-boundary-types` | error | Clear API |
| `@typescript-eslint/no-magic-numbers` | ignore -1, 0, 1, 2 | Named constants |
| `eqeqeq` | always | Safe compare |
| `no-console` | error | Use a logger |
| `no-eval`, `no-implied-eval`, `no-new-func` | error | Security |
| `complexity` | max 10 | Few branches |
| `max-lines-per-function` | max 60, skip blanks and comments | Small functions |
| `max-params` | max 5 | Small signatures |
| `max-depth` | max 3 | Flat code |

Tests may relax `@typescript-eslint/no-magic-numbers` and `max-lines-per-function` only. Set that
in a `files: ["**/*.test.ts"]` block.

## Where to run

1. Local build: `mvn verify` for Java, `npm run lint` for TypeScript.
2. CI: the same commands. A failure blocks the merge.
3. Before each PR: run both and post the result in the PR.
