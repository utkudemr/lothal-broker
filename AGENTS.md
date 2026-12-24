# lothal-broker — Agent Development Guide

This file defines the binding rules for all agents working in the `lothal-broker` project.
Order of precedence: user instruction → this file → `docs/tdd-workflow.md`.

## Mission and boundaries

- Goal: build a message broker step by step with Blood while learning the language.
- Do not move to a new phase or start new message broker features without explicit user approval.
- All project documents, comments, agent prompts, and script messages are in English.
  Blood identifiers and code comments are in English as well.
- Blood 0.0.20 is pre-alpha. Never use unverified syntax or APIs.
  When in doubt, verify with `blood guide`, `blood guide std`, `blood show --docs`, or `blood map --sig`.

## Non-negotiable TDD rules

1. **Test first:** every behavior change starts with a failing test
   (`main_tests.blood` or `<module>_tests.blood`).
2. **Red evidence:** run `blood test -k "<test name>" <target>`; confirm the test fails
   for the expected reason.
3. **Green:** make the smallest production change that passes the test.
4. **Refactor:** improve the structure while tests are green; do not change behavior.
5. **Full gate:** work is not done until `pwsh -File scripts/verify.ps1` (test + check + lint + build) is green.
6. **Evidence:** report which command produced which result; never claim "passed" without evidence.

Test files are separate from production code. Tests go in `*_tests.blood` files; production code
goes in `main.blood` and future `<module>.blood` files.

## Commands

From the project root in PowerShell (`blood` is the WSL wrapper):

```powershell
blood test
blood test -k "hello_world" main_tests.blood
blood check
blood lint
blood build broker.main -o broker.exe
pwsh -File scripts/verify.ps1
```

- Never run Blood commands in parallel in the same project; the store lock requires sequential execution.
- `broker.exe` is a Linux ELF binary produced inside WSL:
  run it with `wsl -d Ubuntu -- ./broker.exe`.
- For API discovery: `blood guide language`, `blood guide testing`, `blood guide ownership`,
  `blood guide effects`, `blood show --docs <symbol>`, `blood map --sig '<pattern>'`.

## Layout

```text
lothal-broker/
├── AGENTS.md                  # This guide (binding for all agents)
├── package.blood              # Package name and entry point
├── main.blood                 # Production code
├── main_tests.blood           # Tests (written first)
├── queue.blood                # Message + InMemoryQueue (FIFO, in-flight tracking)
├── queue_tests.blood          # Queue tests
├── scripts/verify.ps1         # Full verification gate
├── docs/tdd-workflow.md       # TDD process and roles
├── docs/broker-scope.md       # Phase 2A scope and non-goals
├── docs/phase-2b-scope.md     # Phase 2B scope and non-goals
├── docs/roadmap.md            # Phases and status
└── .opencode/agents/          # Project subagents (tdd-planner, test-author, reviewer)
```

## Agent roles

- **Main agent:** explains the plan to the user, manages tests and production code, collects
  verification evidence, and reports the result clearly.
- **`tdd-planner` (subagent, read-only):** splits acceptance criteria into the smallest testable
  slices; for each slice, specifies the test to write first and the expected RED reason.
- **`test-author` (subagent):** writes only failing tests in `*_tests.blood` files first;
  never modifies production code.
- **`reviewer` (subagent, read-only):** reviews TDD evidence, correctness, regressions,
  Blood rules, and security.

Agents never silently overwrite each other's changes; conflicts or ambiguities are reported to the main agent.

## Definition of Done

- [ ] The new behavior had a failing test first, with evidence (unless explicitly a pure refactor).
- [ ] `pwsh -File scripts/verify.ps1` is green.
- [ ] `blood lint` reports 0 findings.
- [ ] `AGENTS.md`, `README.md`, and `docs/` are updated when needed.
- [ ] User receives a clear report: what changed, why, command results, known limitations.

## Prohibited

- Inventing unverified syntax or standard library APIs.
- Weakening tests, deleting `assert` statements, or skipping tests.
- Skipping phases, adding broker features, or changing the system toolchain without user approval.
- Reading `.env` files or committing secrets.
- Claiming "done" without evidence.
