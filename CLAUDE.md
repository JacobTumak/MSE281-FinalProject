# MSE281 Final Project

A small MATLAB project shared by four people on macOS and Windows. Keep git usage simple and predictable.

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
