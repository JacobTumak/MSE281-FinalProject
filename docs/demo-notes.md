# Demo video notes (5 minutes)

A running list of things worth saying in the video. **Add to it as you go.** When you
finish a function or find something surprising, add a line under "Talking points" with
where the evidence is. Before recording, trim this down to the outline below.

## Suggested outline (about 5:00)

| Time | Segment | Show |
|---|---|---|
| 0:00–0:30 | What OSCAR is, what the twin does | GUI overview, animation |
| 0:30–1:30 | Model: FBD → equations → states → ode45 | `math/cartDisengagedDeriv.m`, free response vs Lab 1 overlay |
| 1:30–2:15 | Under / critical / over-damped, friction ON vs OFF | preset buttons, friction checkbox |
| 2:15–3:15 | FRF, poles, likely order, click a point → ζ, ωₙ | FRF panel, readout |
| 3:15–4:00 | Accelerometer and RC filter: what the sensor "sees" vs true motion | acceleration panel |
| 4:00–4:45 | Validation: comparison table, honest disagreements | model comparison table |
| 4:45–5:00 | Limitations and how AI was used | |

### One-click scenes for filming

The GUI's **Demo scenes** panel (bottom left) sets up and runs each shot. Pick a scene and
press **Play scene**; the caption under it is a one-line talking point. Scenes marked
"vs" run twice and draw the first run in grey, so the before/after is on screen at once.
Edit or add scenes in `framework/demoScenes.m`.

| Segment | Scene |
|---|---|
| Model and Lab 1 overlay | 1 Free response vs Lab 1 (D1) |
| Damping regimes | 2a / 2b / 2c (watch the s-plane poles move) |
| Friction | 3 Friction OFF (grey) vs ON |
| Engaged cart | 4 Engaged: 10 mm step on y_m |
| Motor | 5 Motor drives y_m: not a servo |
| FRF point | 6 FRF point at the −90° crossing (then click 2–3 other points) |
| Sensor vs physics | 7 Slow accelerometer, 8 RC filter (x(t) unchanged, measured signal lags) |

Scenes 3, 4 and 5 use **assumed** parameters (Fc, k_c, the motor constants). They show
how the model behaves, not measurements, so say that if you use them.

Tips: press **Play animation** after a scene to show the cart moving. Maximize the window
before recording. Scenes 7 and 8 are the outline's "one parameter that only affects the
reported acceleration".

The outline (§10.5) says the demo must: run each subsystem, show the complete twin,
**explain a selected FRF point**, and answer questions about the governing equations.

## Talking points

### Model and integration
- States are x₁ = x (displacement) and x₂ = ẋ (velocity). Each math function returns
  [ẋ; ẍ] and `ode45` integrates it (`framework/runTwin.m`). The true acceleration
  plotted is our own derivative function evaluated at each time step.
- Each subsystem runs on its own ("Simulate:" menu: cart, motor, accelerometer and RC
  filter), as the outline requires before they're assembled.

### Lab 1 (disengaged, free response)
- Every report figure is regenerated from our `math/` functions by `analysis/makeFigures.m`
  (default parameters, ode45 via `runTwin`). Fig. 2's red markers are the 7 transcribed D1
  extremes, not a full trace; Fig. 7 uses the ideal normalized X/F prototype.
- Run D1 (1.2 kg added, medium springs, 40.9 mm release): ζ = 0.122, ωₙ = 23.4 rad/s,
  k₀ = 702 N/m, c₀ = 7.32 N·s/m. These are the GUI defaults. *(Lab 1 report, Table 1)*
- Run D2, same setup but a smaller 21.8 mm release: apparent ζ = 0.171. Damping that
  depends on amplitude is the signature of **dry (Coulomb) friction**. A pure viscous
  model would give the same ζ. *(Lab 1 report)*
- The cart came to rest anywhere from −2.8 mm to +10.4 mm instead of 0. That also points
  to dry friction: a viscous model always returns to zero. *(Lab 1 report)*
- **Limitation:** our Coulomb term `Fc*tanh(v/vEps)` (`math/frictionForce.m`) has no
  stiction, so the simulation always settles at x = 0. With Fc = 0.5 N from 40.9 mm it
  settles at 0.00 mm, while the real cart stopped between −2.8 and +10.4 mm. It does
  reproduce the near-constant loss per swing. *(Demo scene 3; report §4.1 and §5.2)*
- `logDecrement` uses the same method as our Lab 1 report: peak-to-peak heights of
  half-swings, so the resting offset cancels. On the transcribed peaks it reproduces the
  report exactly: D1 δ = 0.772, ζ = 0.122, T_d = 0.271 s; D2 δ = 1.09, ζ = 0.171 (D2 has
  only two half-swings, so it is a less reliable half-cycle estimate). *(`data/lab1_D*_peaks.csv`)*
- Overlay of D1/D2 peaks on the simulated free response (ζ = 0.122, friction OFF): the
  period matches; D1's real swings are bigger early and the cart stops dead near 0.8 s;
  D2 decays faster than the model. One viscous ζ cannot fit both, which points to dry friction.
- Adjusting the equivalent viscous damping (outline section 5): from each run's own log
  decrement, c = 2ζ√(mk₀) gives **c = 7.32 N·s/m for D1** but **c = 10.24 N·s/m for D2**.
  With its own c, D2 fits much better. So no single viscous c fits both releases: the
  smaller swing needs more damping, which is dry friction. *(`analysis/lab1_overlay.m`,
  `analysis/lab1_overlay.png`)*
  - Caveat: D2's c rests on very little data. The transcribed D2 record has only three
    turning points (release, one bottom, one top) plus the rest position, so just two
    half-swings and the less reliable half-cycle estimate. The full trace would firm it up.
  - Assumption: the simulation starts from the first recorded point (40.9 mm / 21.8 mm)
    at rest. That is a measured point, matching the release distances in the CSV headers,
    not an independently known release instant.

### Lab 2 (engaged)
- Physical step: friction stopped the cart before it completed one oscillation, so PO
  and T_d could not be measured. The engaged ζ and ωₙ are **"not reliably
  identifiable"**, which is a legitimate result per the outline. *(Lab 2 report, Exp. B)*
- The physical sine sweep showed stick-slip (the cart advanced in steps and stuck), so
  there is no steady-state FRF from hardware. *(Lab 2 report, Part C)*
- Lab 2 data is PWM-to-displacement (X/U). That is not X/F or X/Y_m, so the GUI only
  compares the normalized shape.

### Motor
- A first-order speed model plus angle integration is **not a position servo**: a
  constant command makes y_m ramp forever. Show "Drive y_m from DC motor model" with a
  step. The motor drive is idealized, with no cable-load feedback, so it is not a
  quantitative PWM-to-cart prediction.

### FRF and identification
- For the ideal normalized 2nd-order model, the pointwise ωₙ and ζ estimates should be
  the **same at every frequency** you click. That's a good on-camera check.
  *(checks/check_pointwiseEstimate.m, tested at 3, 10 and 25 rad/s)*
- At the −90° phase crossing: ω = ωₙ and ζ = 1/(2M).
- The pointwise formulas do not apply to the motor (it has an integrator) or the RC
  filter (first order), and the GUI says so.
- `likelyOrder` is only a hypothesis from the high-frequency slope and end phase. The motor has an integrator (pole at 0), so its phase starts at -90° instead of 0°. The low-pass rules of thumb don't fit it cleanly. *(math/likelyOrder.m, the .reason text; checks/check_likelyOrder.m)*

### Sensor vs physics (outline §9 asks for one of each)
- Changes the real motion: friction ON/OFF, or c₀.
- Changes only the reported acceleration: accelerometer ωₐ/ζₐ, or the RC filter R and C.
- RC trade-off: a lower f_c removes more noise but adds more phase lag.
- With the default (assumed) values: the RC filter has f_c = 1/(2πRC) = 15.9 Hz, so at
  5 Hz (inside OSCAR's range) it already passes only 95.4% of the amplitude with 17.4° of
  lag. The accelerometer model (ωₐ = 800 rad/s = 127 Hz) is flat there (|H| = 1.000), so
  in this range the filter, not the sensor, is what distorts the reported signal.
  *(`math/tfRCFilter.m`, `math/tfAccelerometer.m`)*
- Friction model (`math/frictionForce.m`): F_f = c_f·v + F_c·tanh(v/v_ε). The first term is
  the required equivalent-viscous friction; the second is the optional smooth Coulomb
  (dry) friction, where tanh is a smooth sign(v) so ode45 doesn't hit a jump at v = 0.
  Defaults (`framework/defaultParams.m`): **c_f = 5 N·s/m is an assumed value, not fitted**
  to our data, and **F_c = 0, so the Coulomb term is off by default** (switching friction ON
  only adds the viscous c_f). Our Lab 1 runs hint at the real size of the extra damping:
  D2 needed c ≈ 10.2 vs 7.3 for D1, i.e. about 2.9 N·s/m more at the smaller release, not 5.
  Say this if asked why the numbers differ.

### Parameters we did not measure
- k_c, the motor constants, the accelerometer and the RC values are **assumed** and are
  marked that way in the GUI. Say so if asked.

### How we used AI
- Claude wrote the GUI, the simulation runner and the checks. The team wrote the
  equations in `math/`. Each check compares against a hand calculation.
- Verified by hand: one time simulation and one FRF point (outline §12).
  - Time domain (done): D1 defaults, friction OFF, released from 40.9 mm. By hand,
    ω_d = 23.40·√(1−0.122²) = 23.23 rad/s, so T_d = 2π/23.23 = 0.2705 s. The ode45 free
    response, put back through `logDecrement`, gives T_d = 0.2705 s, ζ = 0.1221,
    ωₙ = 23.404 rad/s. That matches the parameters (ζ = 0.1220, ωₙ = 23.404). The tiny
    leftover gap comes from reading peaks off sampled points (every 0.1 ms) and ode45's
    small numerical error, not from the physics. (The older positive-peak version of
    `logDecrement` gave 0.123, because it measured from the last point rather than
    top-to-bottom.)
  - FRF point: *(TODO once `tfCart` and `evalFRF` are written)*
