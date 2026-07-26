# One-time setup checklist

These are settings only an organization owner can change, in GitHub's web interface. They
take about twenty minutes total and they're the difference between "we have rules" and "the
rules are enforced."

Work top to bottom. Each item says where to click and why it's worth doing.

---

## Organization settings

Start at **https://github.com/organizations/coloradobears/settings**

### ☐ Require two-factor authentication

**Settings → Authentication security → Require two-factor authentication**

Turns on 2FA for everyone in the org. This is the single highest-value setting on the page:
a stolen password alone stops being enough to get in.

> ⚠️ Anyone who hasn't set up 2FA gets removed from the org when you enable this. Give
> people a heads-up first, then re-invite anyone who gets dropped.

### ☐ Turn on secret scanning and push protection

**Settings → Code security → enable for all repositories:**
- **Secret scanning** — watches for credentials already committed
- **Push protection** — blocks the push *before* the credential lands

Push protection is the one that saves you. It's free on public repos and included with
GitHub Team on private ones. If you get a "this looks like a secret" block, don't override
it — the key is already compromised at that point. Rotate it.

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
**https://github.com/coloradobears/gobears/settings**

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

### ☐ Decide, deliberately, whether `gobears` should be public

It contains no credentials — the CI guard and `.gitignore` see to that — so publishing it is
*safe*. Whether it's *wise* is a separate question:

- **Public** is a real asset in the LeagueApps conversation you're already having. "Here's
  the thing we built" lands harder than a description of it, and other clubs finding it
  strengthens the case that this gap is worth their attention.
- **Private** keeps your options open if this turns into something you'd rather license than
  give away.

There's no wrong answer, but pick it on purpose rather than by default. Check the current
setting at the bottom of **Settings → General → Danger Zone**.

---

## On your own machine

### ☐ Re-authenticate the GitHub CLI

Your `gh` login token has expired — commands like `gh pr create` will fail with a 401 until
you refresh it:

```bash
gh auth login
```

Choose GitHub.com → HTTPS → "Login with a web browser" and follow the prompts.

### ☐ Check your key file permissions

Your LeagueApps keys should be readable only by you:

```bash
ls -l ~/.leagueapps/
```

Every line should start with `-rw-------`. If one doesn't:

```bash
chmod 600 ~/.leagueapps/*
```
