# Security and privacy rules

Two things could genuinely hurt us: **leaking a LeagueApps credential**, and **leaking
member data**. Most of this document is about keeping those two things out of git.

The thing to understand about git: **it never forgets.** Committing a file and then deleting
it in the next commit does not remove it — the original is still in the history, and if it
was ever pushed to GitHub, assume it has been copied. That is why the rules below are about
*not putting it in* rather than *taking it out*.

## Never goes in a repository

**Credentials**
- `.p12`, `.pfx`, `.pem`, `.key` files — the LeagueApps private API keys
- `.env` files (the `.env.example` template is fine — it holds no real values)
- API keys, tokens, or passwords pasted into code, a README, or a comment

**Member data — this is the one that matters most**

We run programs for kids. Exports from LeagueApps contain names, birthdates, home addresses,
parent emails, phone numbers, and payment records for minors. **None of that goes into
GitHub — not in a repo, not in an issue, not in a pull request comment, not as a
screenshot, not "just for a test."** Not even in a private repo: private repos get shared,
forked, and made public by accident, and access is far broader than it feels.

If you need real data to test something, work with the file on your own machine outside any
repo folder, and delete it when you're done. If you need to show someone a bug, invent a
fake registration rather than pasting a real one.

**Also no:** anything a parent gave us in confidence, financial account details, or vendor
contracts.

## Where credentials actually live

| Thing | Where it belongs |
| --- | --- |
| Your LeagueApps `.p12` key file | `~/.leagueapps/` on your own machine, `chmod 600` |
| Local settings pointing at that key | `.env` in the repo folder — already gitignored |
| A secret that GitHub Actions needs | Repo **Settings → Secrets and variables → Actions** |
| A key another staff member needs | Their own key from their own LeagueApps console |

**Never send a key over email, text, or Slack.** LeagueApps issues keys per person and per
site — everyone gets their own from **Connect → API Settings** in the console. A shared key
can't be revoked for one person, and there's no way to tell who used it.

## The safety nets we have

You don't have to catch everything by hand — but know exactly which nets exist, because one
of the obvious ones doesn't apply to us:

- **`.gitignore`** in `gobears` blocks `*.p12`, `*.pem`, `*.pfx`, and `.env` from being
  staged in the first place.
- **The `guard-key-material` job in CI** fails the build if a key file or an inline private
  key is ever committed. This is our strongest automated protection.
- **A local pre-commit hook** (see [`scripts/`](scripts)) runs the same check on your own
  machine *before* the commit exists, which is the easiest point to fix it. Install it once
  per repo — instructions in [`SETUP-CHECKLIST.md`](SETUP-CHECKLIST.md).

**What we do *not* have: GitHub's push protection.** It's free on public repositories only;
on private ones it's a paid add-on we haven't bought. So there is no server-side net that
stops a credential mid-push. The CI guard catches it after the fact, on a branch, before it
reaches `main` — good, but by then the key is in a commit and must be rotated.

And all of these catch *credential patterns*. **Not one of them will recognize a spreadsheet
of rosters.** Member data protection is entirely a matter of you not pasting it in.

## If a credential leaks

Order matters here. **Rotate first, clean up second.**

1. **Revoke and reissue the key** in the LeagueApps console, immediately. Until you do, the
   leaked key still works, and nothing else you do matters.
2. **Tell Emma** (emma@coloradobears.com) — even if you fixed it, even if it was only for a
   minute, even if the repo is private. No blame; we just need to know what was exposed.
3. **Then** worry about scrubbing it from git history. Ask for help with this one — the
   commands are easy to get wrong and it's rarely urgent once the key is dead.

Do not skip step 1 to do step 3 first. A key removed from history is still a live key.

## If member data leaks

Same shape, different first step:

1. **Make it inaccessible** — delete the comment, delete the file, make the repo private.
2. **Tell Emma immediately.** Exposure of minors' personal information may carry legal
   notification obligations, and that decision needs to be made quickly and by a person, not
   guessed at.
3. Write down what was exposed and for how long, while you still remember.

## Access

- **Two-factor authentication is required** for every member of the organization. No
  exceptions, including for accounts that "only read things."
- Give people the **least access that lets them do their job**. Most people need Read.
  Someone actively building needs Write. Admin is for Emma.
- **Remove people the week they leave.** Put it on the offboarding list next to the email
  account.
- Personal accounts should never own club assets. Repos live in the `Colorado-Bears`
  organization, not in an individual's account — otherwise they leave with that person.

## Reporting a problem

Email **emma@coloradobears.com**. If it involves a live credential or member data, say so in
the subject line so it isn't sitting unread. Don't open a public issue for a security
problem — that broadcasts it.
