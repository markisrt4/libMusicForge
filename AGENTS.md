# AGENTS.md — libMusicForge development guide

These instructions apply to automated coding agents and contributors working in this repository.

## Mission and scope

Build a reusable, provider-agnostic **music metadata, statistics, and discovery library**, with an optional HTTP API. The library is the product; a server is an adapter. Do not add a GUI, music player, copyrighted audio distribution, or OpenRoadCode-specific dependencies.

## Before changing code

1. Inspect the current tree, README, tests, and existing conventions. Do not assume planned modules already exist.
2. Search for an existing implementation or abstraction before creating a new one.
3. Keep changes small and scoped; document assumptions and unresolved provider limitations.
4. Obtain explicit approval before creating or switching to a new feature branch. Use pull requests for substantive changes. Do not directly modify `main` unless explicitly instructed.

## Track every development branch in Linear

- Every feature, fix, or other task-specific development branch must have a
  corresponding Linear issue in the appropriate project. Search for an existing
  issue first; create one if none exists and the task scope is clear.
- Before creating an approved branch or starting work on an existing branch,
  record the repository name, exact branch name, objective, and acceptance
  criteria in its Linear issue. Link the pull request when available.
- Maintain exactly one Linear task per task-specific development branch by
  default. Track additional work within that issue's checklist rather than
  creating separate tasks for the same branch. Any exception requires explicit
  user approval and a documented rationale in the affected Linear issues.
  Multiple branches may support one issue when their repository and branch
  references are explicitly recorded.
- Keep implementation progress, blockers, validation evidence, and branch
  retirement or merge status current at meaningful milestones. Mark Done only
  after verification and user approval.
- This tracking requirement does not authorize creating or switching branches.
  Obtain explicit user approval first. Long-lived default branches are not
  separate tasks; track substantive work on them in the relevant Linear issue.
- If Linear is unavailable, report the missing tracking information at handoff
  and reconcile it when access returns. Do not invent issue identifiers.

## Architecture

- Use a `src/musicforge/` Python package layout when implementation begins.
- Separate domain models, provider interfaces, adapters, core services, and optional API transport.
- Define interfaces by capability (metadata, search, statistics, discovery), not a mandatory universal provider base class.
- Keep the core importable and usable without FastAPI, an active server, or a database.
- Prefer async network I/O with explicit timeouts, rate limiting, and clear errors.
- Make credentials configurable through environment variables or explicit configuration; never commit tokens.
- Prefer MusicBrainz identifiers where available, but preserve source-native IDs and avoid assuming that one ID represents all editions or recordings.
- Preserve provenance, timestamps, units, and provider-specific meanings for statistics. Never label Last.fm scrobbles as Spotify streams.
- Do not scrape around provider restrictions or assume unavailable APIs/fields are accessible.
- Keep provider failures isolated when a partial response is useful; do not silently fabricate missing data.
- Cache responsibly according to provider terms; support operation without persistent storage where practical.
- Keep OpenRoadCode integrations in the OpenRoadCode repository or separate examples, not in the core package.

## Engineering standards

- Target a documented, currently supported Python version when packaging is introduced; do not invent version guarantees before tests exist.
- Add type hints for public APIs, clear docstrings for exported interfaces, and focused tests for new behavior.
- Use deterministic fixtures and mocked HTTP for unit tests. Live provider tests must be optional and clearly marked.
- Validate external responses and handle missing fields, ambiguous matches, quotas, timeouts, and errors.
- Avoid unnecessary dependencies and premature frameworks.
- Update README and examples whenever public behavior or setup changes.
- Never describe a planned feature as implemented.

## Quality environment

- Keep runtime dependencies in `.venv` and quality dependencies in `.venv-quality`.
- Use `bash scripts/setup_quality_env.sh` and `bash scripts/dev_check.sh` with pinned constraints.
- Use `ruff check`, `ruff format`, and `python -m pytest`; never invoke Ruff through Python.
- CI enforces lint, formatting, strict typing and packaging.
- On Termux, use native Ruff and mypy with `--no-native-parser`; retain strict typing and the pinned mypy version.

## Verification and reporting

- Run the tests, linting, and type checks relevant to changed files when those tools are configured.
- Report the exact commands and results. If checks were not run, say so; never claim a passing test without evidence.
- Provide the branch name, commit SHA, changed files, and any remaining limitations when finishing work.
- Do not merge into `main` without explicit authorization.

## Initial milestones

1. Packaging and typed models.
2. Provider contracts and mocked tests.
3. MusicBrainz metadata adapter.
4. Last.fm statistics adapter.
5. Optional HTTP API and integration examples.

Favor correctness, traceability, and maintainability over adding features quickly.

## Automatic Ruff correction before commits

- Before committing or pushing Python changes, run the pinned Ruff executable
  with `ruff check --fix` and then `ruff format` on the Python files changed
  by the task. Review the resulting diff and resolve remaining lint violations.
- Use safe fixes only; never enable `--unsafe-fixes` without explicit approval.
  Do not reformat unrelated files or overwrite unrelated user changes.
- Focused Ruff correction and formatting (including a focused read-only Ruff
  recheck) are explicitly authorized in the Codex VM as a narrow exception to
  the execution restrictions below. This does not authorize dependency installs,
  mypy, tests, builds, or broader quality checks.
- If working through an API without a checkout or pinned Ruff executable,
  review import ordering and formatting manually and disclose unrun checks.
- CI remains read-only: enforce `ruff check` and `ruff format --check`.
  Do not add workflows that automatically commit formatting corrections.

## Codex execution and CI cost policy

- Do **not** run tests, lint, type checks, builds, quality gates, benchmarks, or validation scripts in the Codex cloud VM by default. This includes indirect invocations via Make, Gradle, npm, shell scripts, pre-commit hooks, or other wrappers.
- Write and update meaningful tests alongside code changes, but delegate their execution to GitHub Actions. For device-dependent verification, give the user exact commands for their Linux, Raspberry Pi, or Android/Termux environment.
- Read GitHub Actions logs, statuses, and downloadable reports to diagnose failures. Make targeted fixes and push them for CI to rerun. Do not rerun tests in the agent VM simply because CI fails.
- Do not execute tests locally even when an existing repository instruction says to run focused checks. This section overrides such instructions for Codex cloud sessions. Static review of source and diffs without running validation tools is allowed.
- Except for focused Ruff operations authorized above, only run a check in the Codex VM if the user **explicitly authorizes that specific execution**. General requests such as 'fix it', 'verify', or 'make sure it works' are not authorization to consume Codex cloud execution for tests.
- Clearly report which checks CI actually ran, which checks are pending, and which require physical hardware. Never imply unexecuted tests passed.
- Do not install dependencies in the Codex VM solely to run checks, tests, builds, or other validation. Dependency installation needed for actual implementation must be justified separately.
- Prefer concise CI failure summaries, JUnit XML artifacts, and the failing job's relevant log excerpt over reading entire workflow logs repeatedly.
- Request or inspect the GitHub Actions result for the exact commit before declaring verification complete. Use the workflow's manually dispatched full gate before merge where configured; do not claim the full gate ran just because fast CI passed.

## Asynchronous GitHub Actions policy

- Open a draft PR early for ongoing work when useful. Push incremental commits without waiting for each CI run.
- Automated builds, dependency installs, lint, and unit tests belong in GitHub Actions rather than the Codex execution environment, unless explicitly requested. Hardware/device tests belong on the user's own devices.
- Do not poll CI after routine commits. Inspect checks when diagnosing failures, marking a PR ready for review, or preparing to merge.
- Do not claim merge readiness until the latest commit has passed all required checks. Never merge failing checks or without explicit user authorization.

## Termux diagnostic output and clipboard

- Show actual stdout and stderr for diagnostics pasted into chat; copy output (not command text) with `termux-clipboard-set`.
- Use `mktemp "${TMPDIR:-$PREFIX/tmp}/diagnostic.XXXXXX"` for temporary Termux logs, not `$HOME` or hardcoded `/tmp`. Remove them after clipboard copying. Keep files in `$HOME` only for explicitly requested persistent recordings, captures, or logs.
- For non-hardware diagnostics, live clipboard pipelines may be used, but can obscure exit status. Prefer sequential temporary-file logging when status matters.
- **Never use a live clipboard pipeline with USB-sensitive commands**, including `termux-usb` handoff and RTL-SDR capture. This can hang USB handoff.
- Wait for hardware commands to finish before copying logs; preserve hardware exit status independently of clipboard status.
- Generic safe example:
  ```bash
  LOG="$(mktemp "${TMPDIR:-$PREFIX/tmp}/diagnostic.XXXXXX")"
  trap 'rm -f "$LOG"' EXIT
  hardware_command > "$LOG" 2>&1
  STATUS=$?
  cat "$LOG"
  echo "Hardware exit status: $STATUS"
  timeout 5 termux-clipboard-set < "$LOG"
  echo "Clipboard exit status: $?"
  exit "$STATUS"
  ```
- For libSDRForge IQ captures, prefer `bash scripts/run_rtlsdr_termux_logged.sh examples/rds_iq_replay.py capture --frequency 94.7 --seconds 3 --acquisition-mode async --output "$HOME/probe.iq"` in libSDRForge. The explicitly saved IQ file is a persistent artifact; do not wrap the launcher in a live clipboard pipeline.
- Complete Termux:API GPS lookups before USB-authorized capture. Never expose GPS coordinates in diagnostic logs by default.
- On Termux, RTL-SDR acquisition must use **async** mode, never sync.

- On Termux, use the packaged native NumPy through the quality setup script;
  do not enable general system-site-packages access or rebuild NumPy solely for quality checks.

### Shared clipboard diagnostics

- Prefer the installed Forge CI v0.8.0 `forge-clipboard` command for cross-platform diagnostic copying. Do not duplicate clipboard backend detection in scripts.
- Display actual stdout and stderr, use a temporary file outside the home directory, and preserve the original command exit status independently of clipboard success.
- For USB-sensitive commands, copy only after the hardware command finishes. Use `termux-clipboard-set` as the Termux fallback when Forge CI is not installed.

### In-progress merge safety

- Before running or recommending `git switch`, check for an unfinished merge using `git rev-parse -q --verify MERGE_HEAD`. If a merge is in progress, do not switch branches or pull; remain on the current branch and inspect `git status`.
- This rule overrides the normal requirement to include `git switch` and `git pull --ff-only` before testing. Resolve and complete the existing merge first, or obtain explicit approval before aborting it. Never automatically reset, stash, or discard merge work to permit a branch switch.

## Python packaging standard

- Use setuptools with `setuptools.build_meta` and `setuptools>=68` in
  `pyproject.toml`. Do not introduce alternative build backends without approval.
- For libraries using a src layout, use setuptools package discovery scoped to
  the intended package. Preserve source distribution contents with MANIFEST.in.
- Validate wheel and source distribution contents and installation, including
  offline builds using the provisioned Forge CI environment.
