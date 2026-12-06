# Lab data

Put our own Lab 1 and Lab 2 recordings here as CSV files. The GUI's **Import** button
and `framework/loadLabData.m` read them.

## File format

```
# Free-text provenance lines start with '#': OSCAR ID, configuration,
# mass and springs, release displacement, PWM amplitude, date, who recorded it.
t [s], x [mm], a [m/s^2]
0.000, 40.9, 0.12
0.001, 40.9, 0.15
...
```

- The first non-`#` line is the header: `name [unit]`, separated by commas.
- **Time-series files** (free release, powered step) need `t` and `x`. The optional
  columns are `a` (acceleration) and `u`/`pwm` (command).
- **Frequency-sweep files** need `f [Hz]` (or `w [rad/s]`) and `X [mm]` (steady-state
  amplitude). The optional columns are `U`/`pwm` (command amplitude), `phase [deg]`
  and `dt [s]` (time delay; a positive value means a lag).
- Units are converted to SI on import: mm, cm, ms and g are understood.
- Lab 2 data is **PWM-to-displacement** (X/U). It is not X/F or X/Y_m, so the GUI
  compares its *normalized shape* only (outline §3, §7.4).

## Files

| File | What it is |
|---|---|
| `lab1_D1_peaks.csv` | Run D1 peaks only, typed in from Lab 1 report Table 6 (7 points) |
| `lab1_D2_peaks.csv` | Run D2 peaks only, typed in from Lab 1 report Table 7 (4 points) |

Replace these with the full recorded traces when we find the original CSV files.
