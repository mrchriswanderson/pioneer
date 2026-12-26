---
name: upstream-merge-and-review
description: How we take a new upstream version into our fork of Pioneer -- remotes, what to merge, the commands, the review, the pull request and the way back. Open it before any upstream merge.
metadata:
  status: draft -- for Chris to review
  owner: Chris
  written: 2026-12-25
---

# Upstream merge and review

**What this is.** The steps for bringing pioneerspacesim/pioneer into our `master`. They are the
steps of our other forks, cut down to what this fork needs.

> **RULE 0.** The agent runs the checks and prepares the texts. The operator runs every command marked **(operator)**.
> "Go ahead" is not enough: the agent names the branch, commit or files and waits for the answer.

## 1. The rules

| Question | Answer |
| --- | --- |
| What is merged? | The upstream release the operator names: a tag with its date, such as `20270203` |
| How many at a time? | One, in order. Each gets its own branch, pull request and work item |
| Where? | On a new branch `upstream-merge/<YYYYMMDD><letter>` cut from `master`, never on `master` itself. The day's first letter is `a`; a letter is never used twice |
| How does it reach `master`? | A pull request inside our fork on GitHub, completed with **Create a merge commit**. Never squash: the next merge would then conflict on everything again |
| And between merges? | Upstream is watched, not merged (sec. 3) |

**Where we stand (2026-12-25).** The fork is at upstream's `master`, not at a release. The newest release is `20260907`, which is
older than what we carry. The first version we can merge is the next release.

## 2. Once per clone: the remotes **(operator)**

The `oss` remote lives in `.git/config`, so every new clone needs it again. These options fetch upstream's `master` only,
without its other branches and tags.

```bash
git remote add --no-tags -t master oss https://github.com/pioneerspacesim/pioneer.git
git remote set-url --push oss DISABLE
git remote -v          # expect: oss ... (fetch) and oss DISABLE (push)
```

## 3. Watch upstream

```bash
CustomCodeBuildScripts/check-upstream.sh
```

It shows the new commits and the newest version tags. Tell the operator about a new release or a security fix. It becomes
the next merge only when the operator names it.

## 4. Take a new version

1. **Start clean, on `master`, level with GitHub.** Fetch first: `git fetch origin master`.

   ```bash
   git status -sb                                        # expect: ## master...origin/master and nothing else
   CustomCodeBuildScripts/verify-fork.sh                 # expect: 0 FAIL
   ```

2. **Check the version the operator named.** This merges nothing. It stops when the version is on a side branch, is older
   than what we carry, or its tag moved. It lists the conflicts and prints the branch name to use.

   ```bash
   CustomCodeBuildScripts/check-upstream.sh 20270203
   ```

3. **Branch, backup tag and merge, without committing (operator).** Use the branch name from step 2.

   ```bash
   BR=upstream-merge/<YYYYMMDD><letter>
   TARGET=upstream/20270203
   git switch -c "$BR" && git tag "pre-merge-backup-$(echo "$BR" | tr / -)" HEAD
   git -c merge.conflictStyle=diff3 -c merge.renameLimit=30000 merge --no-ff --no-commit "$TARGET"
   ```

4. **Resolve conflicts: keep both sides**, and keep our `FORK: csNN` marker. When both sides changed the same logic, stop
   and ask.
5. **Set `UPSTREAM_NOW`** in `CustomCodeBuildScripts/fork-settings.sh` to the full commit that was merged.
6. **Review** (sec. 5), then run `CustomCodeBuildScripts/verify-fork.sh`: 0 FAIL.
7. **Write the CHANGELOG entry** and give the operator the commit message:
   `Merge pioneerspacesim/pioneer <version> @<short commit> (<n> commits) #<work item>`.
8. **Commit, push and open the pull request (operator).** Its description says what came in and how it was checked. Before completing
   it, tag the tested commit and push that one tag: `branch/<branch name>`. Complete it with **Create a merge commit**. On GitHub, check that its base is our repository, not upstream's.
9. **Tag the result on `master` (operator)**, and push that one tag. Never use `git push --tags`: it would push upstream's
   tags too.

   ```bash
   git tag -a "fork/<version>" -m "fork/<version> - upstream <version> merged (PR <n>, #<work item>)"
   git push origin "fork/<version>"
   ```

**The way back (operator).** `master` does not change until the pull request completes. Before the commit:
`git merge --abort`. After it: leave the branch and start again from `master`.

## 5. Review what came in

1. **License:** `licenses/` and `AUTHORS.txt`. A change goes to the operator before the merge.
2. **Instructions for agents:** `CLAUDE.md`, `AGENTS.md`, `.claude/`, `.codex/`, `.agents/`. They act on our agents as soon
   as they are merged, so read each change.
3. **What runs on our machine during a build:** `CMakeLists.txt`, `cmake/`, `scripts/` and new code in `contrib/`.
4. **Our change sets:** the collision notes in [change-sets/README.md](change-sets/README.md). Has upstream now fixed
   something that we carry? Then retire our change.
5. **Data safety:** changes to the format of saved games (`SAVEBUMP.txt`). Name them in
   the CHANGELOG entry.
6. **Tests:** build with `CustomCodeBuildScripts/build-mac.sh`, then run `build/unittest`. Ask first when a run takes more than 5 minutes, and record what ran and its result.

## History

| When | What |
| --- | --- |
| 2026-12-25 | First version, from our other forks. |
