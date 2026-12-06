# OSCAR Digital Twin (MSE 281 final project)

A MATLAB digital twin of the OSCAR V2 mass-spring-damper rig. It models the system,
integrates its equations, identifies ζ and ωₙ, and validates against our Lab 1 and
Lab 2 data. The brief is in `Context/Project Outline.pdf`.

## Quick start

In MATLAB, from this folder:

```matlab
OscarTwin      % open the app
runChecks      % which math functions are done: PASS / TODO / FAIL
```

Everything also runs in GNU Octave (8+), which is handy without a MATLAB licence.

## How it's organized

| Folder | What's in it | Who writes it |
|---|---|---|
| `math/` | one function per equation (stubs to fill in) | **the team** |
| `checks/` | a hand-calculated check for each math function | Claude |
| `framework/` | GUI helpers, `ode45` runner, data import/export | Claude |
| `tests/` | the checks and a GUI smoke test, run by GitHub Actions | Claude |
| `data/` | our lab CSVs, with provenance | the team |
| `docs/` | [design](docs/design.md), [how to add math](docs/MATH_GUIDE.md), [demo notes](docs/demo-notes.md) | both |

Start with **[docs/MATH_GUIDE.md](docs/MATH_GUIDE.md)**: it covers the workflow and
who does which function.

## Pull requests

Every PR runs the checks in MATLAB on GitHub Actions. A stub shows as *incomplete*,
not failed. If a Claude secret is configured (see `.github/workflows/claude-review.yml`),
Claude also leaves a short review on new PRs.
