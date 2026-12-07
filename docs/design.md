# OSCAR Digital Twin: software design

_Written 2026-12-06. This is the agreed plan for how the code is organized._

## Why it is built this way

The project (see `Context/Project Outline.pdf`) is graded mostly on the **math**:
equations, integration, identification, and the team's ability to explain them in a
5-minute demo. AI may write code, but the team must understand every equation.

So the work is split:

- **Framework (written by Claude):** the GUI, plotting, animation, data import/export,
  and the code that calls `ode45`. It has no physics equations in it.
- **Math (written by the team):** each equation lives in its own small, commented
  function in `math/`. Each one starts as an empty stub that errors with
  `OSCAR:notImplemented`.

While a stub is empty, the GUI shows "not implemented yet" in the panels that need it
instead of crashing. Every math function has a check in `checks/` that compares it with
an answer worked out by hand, so a team member can fill in one function, run its
check, and then see it working in the GUI.

## Goals

- One file per equation, so four people rarely edit the same file.
- A fast loop: edit a function → run `runChecks` → open the GUI.
- Every subsystem can run on its own (an outline requirement).
- Pull requests run the checks in MATLAB on GitHub Actions.
- Demo talking points are collected as we go in `docs/demo-notes.md`.

## Non-goals

- Fake or placeholder curves. An empty function shows a message, never made-up data.
- Automatic nonlinear fitting (not required by the outline).
- App Designer. `.mlapp` files are binary and can't be merged, so the GUI is plain `.m`
  code instead.

## Approaches considered

| Approach | Trade-off | Picked? |
|---|---|---|
| **A. Empty functions plus a check each** | Clear ownership; nothing fake reaches the demo | **Yes** |
| B. Stubs that return fake data | GUI looks alive sooner, but a fake curve could reach the demo | No |
| C. Claude writes the math, team verifies it | Fastest, but the team understands less | Fallback only, per function, if time runs out |

## Structure

```
OscarTwin.m          launch the GUI
runChecks.m          run every math check and print a status table
math/                THE TEAM'S EQUATIONS (one function each)
checks/              one check per math function (plain MATLAB, runs in Octave too)
framework/           GUI helpers, simulation runner, data import (no physics)
tests/               matlab.unittest wrappers used by CI
data/                lab data (CSV) with provenance
docs/                design, math guide, demo notes
analysis/            one-off scripts that make report/video figures from math/ + data/ (not used by the GUI)
```

### Math functions (the team's work)

| Checkpoint | Function | What it computes |
|---|---|---|
| 1 | `naturalParams(p)` | ωₙ and ζ from m, c, k (disengaged and engaged) |
| 1 | `cartDisengagedDeriv(t,s,p,F)` | state derivative of m ẍ + c ẋ + k₀x = F(t) − F_f |
| 1 | `logDecrement(t,x)` | ω_d, δ, ζ, ωₙ from the peaks of a free response |
| 2 | `cartEngagedDeriv(t,s,p,ym)` | state derivative of m ẍ + c ẋ + (k₀+k_c)x = k_c y_m(t) − F_f |
| 2 | `motorDeriv(t,s,p,u)` | first-order motor speed, with angle found by integration |
| 2 | `stepMetrics(t,x,tStep)` | PO, T_d, ζ, ωₙ from a step, plus whether the method applies |
| 3 | `tfCart(p,input)` | transfer-function polynomials for force input or y_m input |
| 3 | `tfMotor(p)` | Y_m/U |
| 3 | `evalFRF(num,den,w)` | H(jω) |
| 3 | `pointwiseEstimate(w,H)` | ωₙ, ζ from one FRF point (outline §7.3) |
| 3 | `likelyOrder(w,H)` | likely model order plus the reasoning |
| 4 | `frictionForce(v,p)` | equivalent-viscous friction plus optional smooth Coulomb friction |
| 4 | `accelerometerDeriv(t,s,p,a)` | z̈ + 2ζₐωₐż + ωₐ²z = −ẍ |
| 4 | `rcFilterDeriv(t,vf,p,vin)` | RC v̇_f + v_f = v_in |
| 4 | `tfAccelerometer(p)` | â/ẍ |
| 4 | `tfRCFilter(p)` | V_f/V_in |

Units are SI everywhere inside the code. The GUI shows mm for plots and readouts.

### Parameters

All parameters live in one struct `p` built by `framework/defaultParams.m`. The
defaults come from our own Lab 1 run D1: m = 1.2816 kg, k₀ = 702 N/m, c₀ = 7.32 N·s/m.
Values we never measured (k_c, motor, accelerometer, RC) are marked **assumed** in the
GUI.

### Simulation flow (framework/runTwin.m)

1. Build the input: free, step or sine. This is a force F(t) when the motor is
   disengaged, or y_m(t) when engaged. Optionally y_m comes from the motor model
   (idealized: no cable-load feedback).
2. Integrate the cart with `ode45` using the team's derivative function.
3. Find the true acceleration by evaluating that derivative at each output time.
4. Integrate the accelerometer, driven by the true acceleration, giving â = −ωₐ²z.
5. Integrate the RC filter, driven by â.

Each stage is independent. If a function is still a stub, that stage is skipped and
reported.

### Pull-request automation

- `.github/workflows/matlab-tests.yml` runs `tests/` in real MATLAB (free for public
  repos). A check for an empty stub is reported as *incomplete*, not failed, so pull
  requests stay green while work is in progress.
- `.github/workflows/claude-review.yml` asks Claude for a review when a PR is opened.
  It needs a repository secret; see that file.

## Decisions left to whoever writes each function

- The method inside each math function (for example, peaks versus half-swings for the
  log decrement), as long as the outputs match the documented fields and the check passes.
- Whether to add optional extensions (Coulomb friction is already supported by
  `frictionForce`).
