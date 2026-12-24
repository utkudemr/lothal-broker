# Test-Driven Development (TDD) Workflow

This document explains the working process followed by agents and developers in the
`lothal-broker` project. Binding rules are in `AGENTS.md`.

## Roles

| Role | Type | Permissions | Responsibility |
| --- | --- | --- | --- |
| Main agent | primary | Read, write, run commands | Explains the plan, manages tests and production code, verifies, and reports |
| `tdd-planner` | subagent | Read-only | Splits acceptance criteria into the smallest testable slices |
| `test-author` | subagent | `*_tests.blood` only | Writes failing tests first and reports RED evidence |
| `reviewer` | subagent | Read-only | Reviews TDD evidence, correctness, regressions, and Blood rules |

Core rule: **the authority to write tests and the authority to write production code are separate.**
`test-author` cannot touch production code; the main agent makes the smallest change to turn tests green.

## TDD loop

### 0. Discovery and API verification

Before writing code, verify the Blood syntax and APIs to be used with the local toolchain:

```powershell
blood guide language
blood guide testing
blood guide ownership
blood guide std
blood show --docs <symbol>
blood map --sig '<pattern>'
```

### 1. Plan

`tdd-planner` or the main agent splits the requirement into single-behavior slices. For each slice,
record:

- Test name (English, behavior-focused)
- Test file (`*_tests.blood`)
- Expected failure reason during the RED stage

### 2. RED — write the failing test first

Write the test before production code and run it with a targeted command:

```powershell
blood test -k "<test name>" main_tests.blood
```

Verify that the test is red for the **expected reason** (missing function, wrong behavior, missing
edge case). Compile errors or typos are not sufficient red evidence; fix the test.

### 3. GREEN — smallest production change

Write the smallest code that makes the test pass. Do not add unnecessary abstractions, unrequested
requirements, or "maybe we'll need it" code at this stage.

```powershell
blood test -k "<test name>" main_tests.blood
```

### 4. REFACTOR — improve while tests are green

Improve naming, remove duplication, and clarify structure. Behavior does not change during
refactoring; tests remain green.

### 5. Full verification gate

```powershell
pwsh -File scripts/verify.ps1
```

This script runs, in order:

1. `blood test`
2. `blood check`
3. `blood lint`
4. `blood build broker.main -o broker.exe`

If any step exits with a non-zero status, the script stops and reports the failure.

### 6. Report

The main agent explains the following to the user clearly:

- What changed and why
- Which test was red first and what output proved it
- Which commands passed and with what result
- Known limitations or open points for the next phase

## Test layers

As the message broker grows, tests grow from small to large in this order:

1. **Pure logic tests:** functions without `needs`; deterministic behavior such as message validation,
   queue rules, and sequence numbers.
2. **Service-backed behavior tests:** external dependencies are replaced with fakes via `provide`
   (e.g. an in-memory file system, a fixed clock). Verify every service API first with
   `blood show --docs` and `blood guide testing`.
3. **Property tests:** generated inputs via `verify.property` where suitable.
4. **Model checking:** intended for state machines such as delivery/ack/redelivery; the `pkg/verify`
   model is the target. Verify the package API before adding it.

## Notes

- Never run Blood commands in parallel in the same project; the store lock requires sequential execution.
- Test files are separate from production files: `main_tests.blood`, and later `<module>_tests.blood`.
- Do not delete `assert` statements, weaken tests, or lower expectations just to make a test pass.
- Never use unverified Blood syntax or APIs; ask the toolchain when in doubt.
- Do not move to a new phase or add message broker features without user approval.
