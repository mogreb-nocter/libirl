# Release handoff

> **Checklist only.** This document does not authorize a ship write, publication, permission change, or receiver installation. Each release or update needs the owner's separate approval.

## 1. Before a target update

### Finalize the exact Git commit

Confirm the working tree is clean and identify the commit to be deployed:

```sh
git status --short
git log -1 --oneline
git remote -v
```

A clean tree does not prove that anything was pushed. Verify the Git remote and the ship target separately.

### Re-run the practice checks on that exact commit

With the owner's approval for each write:

```sh
./lab check
./lab push
```

`./lab push` updates the disposable practice ships sequentially. Report each result. Do not retry an interrupted write; use `./lab recover` to read the original receipt.

The current Lab tooling does not provide a general Libirl smoke runner. Use the project's manual alternative instead:

- The owner clicks through every feature on both practice ships at the exact commit.
- Record the commit, date, and what was actually tested.
- Test saved books, notes, shelves, letters, private locations, and migration behavior.
- Test a permitted shelf from the other ship, then revoke while open and after reconnecting.
- Test physical-phone rendering and authenticated use separately.

A compile check or a running ship is not evidence that those flows work.

### Protect saved state

Before changing a real ship:

1. Make the owner-approved private backup/export.
2. Verify the current state version and the upgrade path. The source has a versioned state chain through `state-10`.
3. Test old tagged-state fixtures and a real upgrade on an approved target.
4. Never edit an old state version to make a migration pass. Add a new version and convert in `+on-load`.

A backup is not a rollback. Do not reset a pier or delete saved state to make an update pass.

### Prepare only the desk source

From the final Git commit, archive only `desks/libirl` into a release checkpoint outside any live mount:

```sh
COMMIT=$(git rev-parse HEAD)
RUN=../libirl-release-${COMMIT:0:7}
mkdir -p "$RUN/source"
chmod 700 "$RUN"
git archive "$COMMIT" "desks/libirl" | tar -x -C "$RUN/source"
SRC="$RUN/source/desks/libirl"
diff -r desks/libirl "$SRC" && echo SAME
```

Never send the whole repository and never send `omabit.manifest`. Keep private records, credentials, screenshots, and QR artifacts out of the release source.

### Inspect the target and resolve blockers

Using the project's release helper, re-read the target's desk inspection, settings, and application status. Follow the configured checks exactly.

A failed source comparison is an error, not a clean result. Resolve it through the supported Omabit/owner diagnostics path. Do not bypass it with Dojo, raw HTTP, a different transport, or a permission change.

### Stage and review before committing

Follow the exact order in the project's real-planet release guide:

1. `desk-plan-stage` and `desk-stage` for the prepared desk source.
2. `desk-review-commit` against the resulting stage ID.
3. Read the review: only the intended desk changes, with `conflicts 0`.
4. `desk-plan-commit`, and verify that it matches the reviewed plan digest.
5. Submit `desk-commit` once.
6. If a reply is lost, slow, or `uncertain`, run `wait.py` again on the **same reply file**. Never mint a replacement request ID or blindly resubmit.

A private desk needs Commit permission. An already published desk needs Commit and Publish because subscribers may receive the update. Do not change publication settings as part of a private update. Publication is a separate owner decision with different permissions and consequences.

### Verify after the commit

- Read the operation receipt and the new Clay revision/hash.
- Re-read application status: source revision and expected agent liveness are separate from page health.
- Check the authenticated app page on the target.
- Verify the physical phone through the approved private route and a fresh QR artifact.
- Confirm saved data survived; do not assume it from a successful commit.
- If a receiver is later added, use a separately approved install/upgrade test and source comparison; do not touch a receiver during an ordinary publisher update.

## 2. Evidence boundaries

| Evidence | What it proves | What it does not prove |
| --- | --- | --- |
| Chromium fixture matrix | Layout and client behavior against simulated responses | Authenticated ship behavior or physical-phone behavior |
| Hoon compile check | Source compiles in the selected environment | Runtime health, migration success, or correct permissions |
| Practice-ship push | The exact source was accepted and observed on disposable ships | Real-planet delivery or two-ship peer behavior |
| Desk commit receipt | Clay accepted the reviewed source delta | Compilation, frontend readiness, or preservation of every saved record |
| Reachable private route | The host answers at that address | The app rendered, the correct ship responded, or a phone can authenticate |

## 3. QR and private routes

The phone QR is a local review artifact, not a repository file. Generate it from the verified private app route, decode the resulting PNG to prove the URL, and keep the image out of Git. The route requires Tailscale and authentication; a QR code does not bypass either.

A QR pointing at a target will show the currently deployed revision. It will not demonstrate a new candidate until the target update has actually completed.
