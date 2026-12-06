# How to add the math

Every equation in the digital twin is a short function in `math/`. Each one starts as
an empty stub. The GUI, simulation and plots are already built around them, so filling
in a function makes its part of the app work.

## The loop: fill in, check, see it

1. **Branch:** `git switch -c <yourname>/<function>`, for example `caitlin/cart-free`
   (see `CLAUDE.md`).
2. **Open the function**, e.g. `math/cartDisengagedDeriv.m`. The header tells you the
   equation, the states, the inputs and outputs, and their units. Delete the
   `notImplemented(mfilename);` line and write the math.
3. **Check it** in the MATLAB command window, from the project folder:
   ```matlab
   runChecks cartDisengagedDeriv     % just yours
   runChecks                         % everything: PASS / TODO / FAIL
   ```
   Each check compares your function with an answer worked out by hand (read the
   `checks/check_<name>.m` file to see the numbers). On a FAIL, the message says what
   was expected and what you returned.
4. **See it:** run `OscarTwin`, press **Run simulation**, and the panel that said
   "waiting on math/..." now shows your result.
5. **Commit, push, open a PR.** GitHub runs the same checks in MATLAB.

## Who does what (suggested split by checkpoint)

| Person | Checkpoint | Functions |
|---|---|---|
| A (Bryson) | 1: Unpowered OSCAR | `naturalParams`, `cartDisengagedDeriv`, `logDecrement` |
| B | 2: Engaged OSCAR | `cartEngagedDeriv`, `motorDeriv`, `stepMetrics` |
| C | 3: FRF and identification | `tfCart`, `tfMotor`, `evalFRF`, `pointwiseEstimate`, `likelyOrder` |
| D | 4: Friction and sensors | `frictionForce`, `accelerometerDeriv`, `rcFilterDeriv`, `tfAccelerometer`, `tfRCFilter` |

Start with `naturalParams`, `cartDisengagedDeriv` and `evalFRF`: they unlock most of the
GUI. Each person should also be able to **explain** the other checkpoints, since the
demo asks about every equation.

## Rules that keep everything working

- **SI units inside the code** (m, s, N, kg, rad/s). The GUI converts to mm for display.
- **Derivative functions return a column vector:** `ds = [x_dot; x_ddot];`
- **Don't change a function's inputs or outputs.** The framework and the checks rely on
  them. If one really needs to change, change the framework and the check in the same PR.
- **No fake numbers.** If something can't be identified (e.g. no overshoot), return
  `NaN` with `valid = false` or `applicable = false`, and explain in `.note`. The
  outline rewards "not reliably identifiable" over an invented result.
- Friction: `cartDisengagedDeriv` and `cartEngagedDeriv` should call
  `frictionForce(v, p)` only when `p.frictionOn` is true. Until `frictionForce` is
  written, the friction part of those checks shows "waiting on frictionForce".

## Where your function is used

| Function | Used by |
|---|---|
| `cartDisengagedDeriv`, `cartEngagedDeriv` | `framework/runTwin.m` → time response, animation, true acceleration |
| `motorDeriv` | "DC motor only", and "Drive y_m from DC motor model" |
| `accelerometerDeriv`, `rcFilterDeriv` | acceleration panel (sensor and filtered signals) |
| `tf*.m`, `evalFRF` | FRF magnitude/phase, s-plane poles (`framework/frfForSubsystem.m`) |
| `pointwiseEstimate`, `likelyOrder` | "Identification at selected frequency" readout |
| `logDecrement`, `stepMetrics`, `naturalParams` | "Model comparison" table |

## Verifying independently (required by outline §12)

The outline asks us to verify **one time-domain simulation and one FRF by hand**:

- **Time domain:** with friction OFF and a free response, compare the simulated peak
  times and ratios with ω_d = ωₙ√(1−ζ²) and the decay e^(−ζωₙt). The "Digital twin:
  simulated free resp." row of the comparison table should match the "parameters" row.
- **FRF:** pick one frequency, compute |H(jω)| and ∠H(jω) by hand (or on a calculator)
  from your transfer function, and compare with the readout under the plots.

Write both down for the report, and mention them in the video (see
`docs/demo-notes.md`).
