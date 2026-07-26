# How we work

Short version: **`main` always works. Everything else happens on a branch and comes in
through a pull request.**

Nobody here is a full-time engineer, so these rules are deliberately few. Each one exists
to prevent a specific bad afternoon.

## 1. Never commit straight to `main`

`main` is the version that staff actually install and run. If it breaks, someone's
registration lookup breaks in the middle of a season.

Everything — including a one-line typo fix — goes:

```bash
git checkout main
git pull
git checkout -b short-description-of-the-change
```

Then make the change, and open a pull request.

**Why a branch even for a typo?** Because "it's just a typo" is how every outage starts,
and because the pull request is what runs the automated checks. The cost is about fifteen
seconds.

## 2. Name branches after the change

Lowercase, hyphens, no spaces. Describe the change, not the file:

- `fix-roster-pagination` ✅
- `add-boulder-site-support` ✅
- `emma-changes` ❌ (says nothing)
- `fix` ❌ (says nothing)

Branches Claude Code creates on its own look like `claude/some-description-abc123`. That's
fine — leave the prefix, it makes the origin obvious.

## 3. Open a pull request, let the checks run, then merge

A pull request ("PR") is GitHub's "I'd like to make this change" page. Opening one
automatically runs our tests. **Wait for the green check before merging.** If it goes red,
the change would have broken something — read what it says, fix it, push again.

```bash
git push -u origin your-branch-name
gh pr create
```

**If someone else is working with you:** ask them to look before merging. Not a formality —
a second pair of eyes catches the thing you stopped being able to see an hour ago.

**If you're the only one working:** merge your own PR once checks pass. The PR still earns
its keep: it runs the tests, and it leaves a written record of *why* the change happened.

Delete the branch after merging. GitHub offers a button.

## 4. Write commit messages that finish the sentence "This change will…"

Look at what's already in the history — it's the house style:

- `Fix list_programs failing on a bare call` ✅
- `Build one bundle per site` ✅
- `updates` ❌
- `fixed stuff` ❌

Present tense, no period, and say what changed rather than which file you touched. In six
months this history is the only record of why anything is the way it is.

If the *why* isn't obvious from the one-liner, add a blank line and a short paragraph
explaining it. Future-you will be grateful.

## 5. One repository per thing that stands alone

Don't create a new repo for every idea, and don't pile unrelated things into one.

A new repository is warranted when the thing has its own reason to exist, its own release
schedule, or a different audience. A new folder inside an existing repo covers everything
else.

Right now: [`gobears`](https://github.com/Colorado-Bears/gobears) holds the LeagueApps MCP
server. A second repo would make sense for, say, a public website — not for a helper script
that only that server uses.

Naming: lowercase with hyphens, describing what it *is* — `gobears`, `bears-website`.

## 6. Every repo gets these three files

When you create a new repository, before anything else:

- **`README.md`** — what this is, and how to set it up from scratch. Write it for someone
  who has never seen the project. That person is usually you, eight months later.
- **`.gitignore`** — the list of files git must never pick up. Copy the one from `gobears`;
  it already blocks credentials.
- **A license, or a note that it's private** — if a repo is public, people need to know what
  they may do with it.

## 7. Use issues as the shared to-do list

If something needs doing and it isn't happening today, file an issue rather than keeping it
in your head or in a text thread. It's free, it's searchable, and it means the work survives
you being on vacation.

## What "done" means

A change is done when it's merged into `main` with checks passing — not when it works on
your laptop.
