# Speedometer

An iPhone app that shows how fast the phone moves, in the unit the user picks, and where it is. It is free on the App Store; a tip unlocks the other themes. The app stays on sale and gets bug fixes and maintenance only, no new features.

@CODING_STANDARDS.md

A push to `develop` makes Xcode Cloud test that state and distribute it through TestFlight as an internal build to the owner's devices; beyond `develop` it builds at most a release branch, never `main`, the released state. The app follows git flow.

An idea not yet picked up lies in `.scratch/idea-workshop.md`.

## Agent skills

### Issue tracker

Issues and specs live as local markdown files under `.scratch/`; none of them go to GitHub. See `docs/agents/issue-tracker.md`.

### Triage labels

The five canonical roles, each label equal to its name. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `GLOSSARY.md` and `docs/adr/` at the repository root. See `docs/agents/domain.md`.
