# Colorado Bears — GitHub ground rules

This folder holds the rules that apply to **every** repository in the
[`Colorado-Bears`](https://github.com/Colorado-Bears) organization.

GitHub gives one repo in an org special powers: if it is named exactly `.github`, then
the `CONTRIBUTING.md`, `SECURITY.md`, and issue/PR templates in it automatically apply to
every other repo that doesn't have its own. That is what this is. Write a rule once here
and every future repo inherits it.

**This repo is public on purpose, and it is the only one that is.** GitHub does not support
private `.github` repos — the inheritance simply doesn't happen — so making it public is
what allows one set of rules to cover our private code repositories. Nothing sensitive
belongs in here: no code, no credentials, no member data. Just how we agree to work.

## What's in here

| File | What it does |
| --- | --- |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | How we make changes — branches, pull requests, commit messages |
| [`SECURITY.md`](SECURITY.md) | What must never go in GitHub, and what to do if it does |
| [`SETUP-CHECKLIST.md`](SETUP-CHECKLIST.md) | One-time org settings to turn on (do this first) |
| [`scripts/`](scripts) | A pre-commit hook that blocks credentials before they're committed |
| [`profile/README.md`](profile/README.md) | The public landing page for the organization |
| [`.github/PULL_REQUEST_TEMPLATE.md`](.github/PULL_REQUEST_TEMPLATE.md) | Pre-filled when anyone opens a pull request |
| [`.github/ISSUE_TEMPLATE/`](.github/ISSUE_TEMPLATE) | Pre-filled when anyone files an issue |

## Editing these rules

Change them the same way we change anything else: a branch and a pull request
(see [`CONTRIBUTING.md`](CONTRIBUTING.md)). These are working agreements, not stone
tablets — if one of them is slowing us down, that's a reason to change it, not to ignore it.
