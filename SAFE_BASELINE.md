# Gimy safe baseline and GitHub workflow

## Current default

| Item | Value |
| --- | --- |
| App version | `2.7.3+21` |
| Safe source commit | `8ae2020aede495fcbc2fc34641e4140b0349112b` |
| Release tag | `v2.7.3` |
| Safe recovery tag | `safe-stable-v2.7.3` |
| Default development branch | `main` |
| Private GitHub repository | `git@github.com:biggestmyth/gimy.git` |
| APK SHA-256 | `6a1f95babcb2653482709a9ae3af8a925f4d47101903f4e87d00db3e424ab296` |

`safe-stable-v2.7.3` is immutable. It identifies the last accepted stable app
source and must never be moved or force-updated. The older
`safe-stable-v2.2.0` tag remains available as a historical fallback.

## Local independent recovery artifacts

The safe APK and a complete Git bundle are stored outside the working tree:

```text
/home/mo_hasanzadeh/code/gym-codex-safe-backups/v2.7.3/
├── Gimy-v2.7.3+21-universal.apk
├── Gimy-v2.7.3+21-universal.apk.sha256
└── gimy-safe-stable-v2.7.3.bundle
```

Verify the bundle and APK:

```bash
git bundle verify \
  /home/mo_hasanzadeh/code/gym-codex-safe-backups/v2.7.3/gimy-safe-stable-v2.7.3.bundle

sha256sum -c \
  /home/mo_hasanzadeh/code/gym-codex-safe-backups/v2.7.3/Gimy-v2.7.3+21-universal.apk.sha256
```

## Recovery

Prefer a new worktree or clone so current uncommitted work is not destroyed:

```bash
git worktree add ../gimy-safe-recovery safe-stable-v2.7.3
```

Recovery from the independent bundle:

```bash
git clone \
  --branch safe-stable-v2.7.3 \
  /home/mo_hasanzadeh/code/gym-codex-safe-backups/v2.7.3/gimy-safe-stable-v2.7.3.bundle \
  gimy-safe-recovery
```

## Development and GitHub policy

1. `main` is the default integration and development branch.
2. Completed changes are tested in proportion to risk, committed, and pushed to
   the private `biggestmyth/gimy` repository in the same task.
3. Local secrets, keystores, `key.properties`, build folders and APK files stay
   ignored and must never be committed.
4. A new accepted stable release gets a new immutable version tag and a new
   `safe-stable-vX.Y.Z` tag; an existing safe tag is never repointed.
5. Before destructive recovery, preserve current work in a commit, branch,
   bundle or separate worktree.
6. Pushing source to GitHub does not replace device testing or the independent
   local APK/bundle backup.

## Expected verification

```bash
git rev-parse safe-stable-v2.7.3^{}
# 8ae2020aede495fcbc2fc34641e4140b0349112b

git status --short --branch
git rev-list --left-right --count origin/main...main
# expected after synchronization: 0  0

cd flutter_app
grep '^version:' pubspec.yaml
# version: 2.7.3+21

flutter analyze
flutter test
```
