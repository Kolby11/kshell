---
phase: 01
slug: upstream-safe-foundation
status: draft
nyquist_compliant: true
wave_0_complete: false
created: 2026-05-05
---

# Phase 01 - Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | none detected |
| **Config file** | none |
| **Quick run command** | `git remote -v && git status --short --branch` |
| **Full suite command** | `git fetch upstream && git log --oneline --left-right HEAD...upstream/main` |
| **Estimated runtime** | ~30 seconds after upstream remote exists |

---

## Sampling Rate

- **After every task commit:** Run `git status --short --branch`
- **After every plan wave:** Run `git remote -v && git log --oneline --left-right HEAD...upstream/main`
- **Before `$gsd-verify-work`:** Upstream fetch must succeed and the documented integration rehearsal must be completed or explicitly deferred with rationale.
- **Max feedback latency:** 60 seconds for smoke checks; manual rehearsal may take longer if conflicts appear.

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 01-01-01 | 01 | 1 | UPST-01 | T-01-01 | Canonical upstream URL is verified after configuration | smoke | `git remote -v` | yes | pending |
| 01-01-02 | 01 | 1 | UPST-02 | T-01-02 | Upstream sync is rehearsed in a disposable worktree before real integration | manual + smoke | `git fetch upstream && git log --oneline --left-right HEAD...upstream/main` | no, Wave 0 creates docs | pending |
| 01-01-03 | 01 | 1 | UPST-03 | T-01-02 | Conflict review focuses on declared owned seams and shared hotspots | manual diff audit | `git diff --name-only --diff-filter=U` | no, Wave 0 creates docs | pending |
| 01-01-04 | 01 | 1 | ARCH-02 | T-01-03 | Shared roots and services remain wiring-only unless a plan explicitly allows an adapter edit | manual review | `git diff --stat upstream/main...HEAD -- shell.qml panelFamilies/IllogicalImpulseFamily.qml GlobalStates.qml services` | no, Wave 0 creates docs | pending |
| 01-01-05 | 01 | 1 | ARCH-03 | T-01-03 | Launcher and overlay work stays in owned module directories | smoke | `find modules/ii/launcher modules/ii/topDrawer modules/ii/bottomDrawer modules/ii/drawers -type f | sort` | yes | pending |

---

## Wave 0 Requirements

- [ ] Add or update a maintainer-facing upstream workflow document with the fetch, inspect, worktree rehearsal, conflict review, and integration sequence.
- [ ] Add a seam allowlist document naming custom-owned module trees, shared wiring files, and files requiring extra review during rebases.
- [ ] Confirm the real upstream default branch after adding or verifying the `upstream` remote; update commands if it is not `main`.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| Upstream integration rehearsal | UPST-02, VALD-02 | Merge conflicts and ancestry compatibility require human review before a real sync policy is trusted | Create a disposable worktree, fetch upstream, inspect divergence, attempt a no-commit merge or rebase rehearsal, then record results in the phase summary. |
| Seam conflict concentration | UPST-03, ARCH-02, ARCH-03 | Git can list changed/conflicted files, but deciding whether custom logic leaked into shared files requires review | Compare changed files against the seam allowlist and note any shared-file edits that are more than wiring or adapter changes. |

---

## Validation Sign-Off

- [ ] All tasks have automated smoke checks or explicit manual verification.
- [ ] Sampling continuity: no 3 consecutive tasks without an automated smoke check.
- [ ] Wave 0 creates the missing workflow and seam documents.
- [ ] No watch-mode flags.
- [ ] Feedback latency is under 60 seconds for automated checks.
- [x] `nyquist_compliant: true` set in frontmatter.

**Approval:** pending
