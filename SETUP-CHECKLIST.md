# One-time setup checklist

These are settings only an organization owner can change, in GitHub's web interface. They
take about twenty minutes total and they're the difference between "we have rules" and "the
rules are enforced."

Work top to bottom. Each item says where to click and why it's worth doing.

---

## Organization settings

Start at **https://github.com/organizations/Colorado-Bears/settings**

### ☐ Require two-factor authentication

**Settings → Authentication security → Require two-factor authentication**

Turns on 2FA for everyone in the org. This is the single highest-value setting on the page:
a stolen password alone stops being enough to get in.

> ⚠️ Anyone who hasn't set up 2FA gets removed from the org when you enable this. Give
> people a heads-up first, then re-invite anyone who gets dropped.

### ☐ Understand what secret scanning does *not* cover for us

**Settings → Code security**

GitHub can watch for committed credentials two ways: **secret scanning** (finds them after
the fact) and **push protection** (blocks the push before the credential lands). Push
protection is the one that actually saves you.

**Both are free on public repositories only.** On private repositories they require
**GitHub Secret Protection**, a paid add-on you can buy on GitHub Team or Enterprise — it is
not included in any plan by default. Since our repos are private, **assume we do not have
this net** unless someone has purchased it.

What we have instead, and should keep leaning on:

- The **`guard-key-material` job in CI**, which fails the build if a `.p12`, `.pem`, `.key`,
  or an inline private key is ever committed. This is our real backstop.
- **`.gitignore`**, which stops the common cases from being staged at all.
- Optionally, a **local pre-commit hook** that runs the same check before the commit is even
  made. Worth adding — ask and it can be set up in a few minutes.

One thing you can still do for free: organizations on GitHub Team and Enterprise can run a
one-off **secret risk assessment** from this settings page, which scans existing code for
leaked credentials and reports what it finds. Worth running once as a baseline.

### ☐ Know your GitHub Actions budget

Private repositories draw from a monthly allowance of Actions minutes — **2,000/month on
GitHub Free for organizations, 3,000/month on Team.** (Public repos run free and unlimited
on standard runners, which is one of the things you gave up by going private. That's a fine
trade; just know it's there.)

Our CI runs five jobs per push — three Node versions plus the bundle build and the key
guard — and it runs on both the pull request and the merge to `main`. At normal club
activity that lands comfortably inside the allowance, but it's not free anymore.

Check usage at **Settings → Billing → Actions**. If it ever gets close, the cheapest trim is
dropping the Node version matrix in
[`ci.yml`](https://github.com/Colorado-Bears/gobears/blob/main/.github/workflows/ci.yml) from
three versions to just `22.x`. Don't disable the `guard-key-material` job to save minutes —
it's seconds of runtime and it's the thing standing between you and a leaked key.

### ☐ Restrict who can create and delete repositories

**Settings → Member privileges → Repository creation**

Set repository creation to **Owners only** while the org is small, and leave repository
deletion restricted to owners. Nothing gets created off in a corner without a README, and
nothing disappears by accident.

### ☐ Set the default repository visibility to Private

**Settings → Member privileges → Base permissions** and the repository creation section.

Default new repos to **Private**. Making a private repo public later is one click; making a
public repo private after it's been indexed and cloned is not.

### ☐ Review who's in the organization

**People** tab.

Everyone should be someone you can name and who still works with the club. Set base
permissions to **Read** — people who need more get it per repository.

### ☐ Confirm the org has a second owner

**People → filter by Owner.**

If Emma's account is the only owner and that account is lost, the organization is
effectively gone. Add a second person you trust as an owner. This is boring and it is the
item most likely to save you.

---

## Per-repository settings

For `gobears`, and every repo you create after it:
**https://github.com/Colorado-Bears/gobears/settings**

### ☐ Protect the `main` branch

**Settings → Branches → Add branch ruleset** (or "Add rule" on the classic screen), targeting
`main`:

- ☑ **Require a pull request before merging**
- ☑ **Require status checks to pass** — select `Test`, `Build and verify Claude Desktop
  bundles`, and `Guard against committed key material`
- ☑ **Block force pushes**

This is what makes [`CONTRIBUTING.md`](CONTRIBUTING.md) real instead of aspirational — it
becomes impossible to accidentally push broken code straight to `main`.

> If you're working solo, leave "Require approvals" set to **0**. Requiring an approval you
> can't give yourself just teaches you to click "bypass," which defeats the whole thing.
> Turn it on the day a second person starts committing.

### ☐ Auto-delete branches after merge

**Settings → General → Pull Requests → Automatically delete head branches**

Keeps the branch list to things actually in flight instead of two years of finished work.

### ☐ Limit what GitHub Actions can do

**Settings → Actions → General → Workflow permissions**

Set to **Read repository contents permission** by default. Our workflows already ask for the
extra permissions they need, exactly where they need them.

### ☑ Repository visibility — decided: private

`gobears` stays **private**, owned by the organization rather than by an individual account.

Two consequences to keep in mind, both covered above: secret scanning and push protection
are not available to us, so the CI key guard is our real protection; and Actions minutes are
metered rather than free.

If this is ever revisited — say, if the LeagueApps conversation makes a public repo useful
as evidence of what we built — going public is one click at **Settings → General → Danger
Zone**. Going back is not: assume anything published has been cloned and indexed.

---

## On your own machine

### ☐ Re-authenticate the GitHub CLI

Your `gh` login token has expired — commands like `gh pr create` will fail with a 401 until
you refresh it:

```bash
gh auth login
```

Choose GitHub.com → HTTPS → "Login with a web browser" and follow the prompts.

### ☐ Install the pre-commit secret check

This is the closest free replacement for the push protection we don't get on private repos.
It refuses to create a commit that contains a key file, a `.env`, an inline private key, or
a credential-shaped string, and it warns you before you commit a spreadsheet.

Run this once inside each repo you work in — from `~/Developer/gobears`, for example:

```bash
cp ~/Developer/bears-org-github/scripts/pre-commit-secret-check.sh .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
```

Hooks live in `.git/hooks/`, which git deliberately doesn't track — so this is per-person
and per-clone. Anyone else who clones the repo has to run it themselves, and it's worth
putting in the onboarding note for whoever comes next.

To confirm it's live, try to commit a fake key and watch it refuse:

```bash
touch test.p12 && git add -f test.p12 && git commit -m "should be blocked"; git restore --staged test.p12 && rm test.p12
```

### ☐ Check your key file permissions

Your LeagueApps keys should be readable only by you:

```bash
ls -l ~/.leagueapps/
```

Every line should start with `-rw-------`. If one doesn't:

```bash
chmod 600 ~/.leagueapps/*
```
