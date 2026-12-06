# MSE281 Final Project

A small MATLAB project shared by four people on macOS and Windows: a digital twin of the
OSCAR mass-spring-damper rig (see `Context/Project Outline.pdf`). Keep things simple and
predictable.

## Project rules

- **The team writes the math.** Equations live in `math/*.m`, one function each. The
  team must be able to explain every one in the demo, so don't fill in a `math/`
  function unless the person explicitly asks you to. Explain, review and give hints
  instead. Everything else (GUI, `framework/`, `checks/`, `tests/`) is fair game.
- **No fake data.** Never add made-up curves or hard-coded results. A stub shows
  "not implemented yet"; something unidentifiable returns `NaN` and says why.
- **Check before committing:** run `runChecks` (MATLAB or Octave). CI runs the same
  checks through `tests/` on every PR.
- SI units inside the code. Don't change a `math/` function's inputs or outputs without
  updating its check and the framework in the same change.
- Read `docs/design.md` for the structure and `docs/MATH_GUIDE.md` for the workflow.

## Demo notes

The team records a 5-minute demo video. Keep `docs/demo-notes.md` up to date as you work:
whenever a change produces something worth saying on camera (a result, a surprising
model-experiment disagreement, a limitation, a check done by hand), add a short line
under "Talking points" with where the evidence is. Mention the update when you finish.

## Git workflow

**Start of a session**
1. Find out whose session this is from `git config user.name`. If that is unclear, ask.
2. Run `git fetch origin`.
3. If you are already on the person's branch, rebase it onto main: `git rebase origin/main`. Resolve any conflicts with the person; don't guess.
4. Otherwise create a branch from main (see Branches below).

**Branches**
- Name each branch `<firstname>/<short-description>`, for example `jacob/pid-controller` or `sam/fix-plot-labels`. Use lowercase and hyphens.
- Use one branch per piece of work. Never commit directly to `main`.

**Commits**
- Make small, focused commits with descriptive messages in the imperative mood, such as `Add step-response plot for Lab 3 model`, not `update` or `fixes`.
- Add a short body when the reason for the change isn't obvious.
- Don't commit generated or personal files; `.gitignore` covers most of them. Check `git status` before committing.

**Pushing and pull requests**
- Push with `git push -u origin <branch>`.
- Open a pull request into `main` when a piece of work is finished and runs, not for every commit. Give it a clear title and a few lines on what changed and how it was checked.
- Never force-push to `main`. Force-push your own branch only after a rebase, using `git push --force-with-lease`.
- Ask the person before merging, deleting branches, or rewriting shared history.
