# After the interview: where to continue

On 2026-12-08, one day before the interview, the project switched from mentor mode
to an interview sprint. Claude wrote the code, the student reviewed it.

## The mark

| Commit | Meaning |
|---|---|
| `ad17df1` | **Last commit written by the student** (`build: add native_sim target to build.sh`). Phase 1 was about 85 % done. |
| `0068d4d` and later | Sprint: written by Claude. Learn these files in detail. |

Show the sprint changes: `git diff ad17df1..HEAD --stat`

## Learn these files in detail (written by Claude)

- [ ] `.github/workflows/ci.yml`: triggers, `permissions`, `concurrency`, `needs`, matrix with
      `fail-fast: false`, buildx with `type=gha` cache, `actions/cache` key from `hashFiles`,
      `if:` on a matrix value, `working-directory`, artifacts.
- [ ] `scripts/ws_init.sh`: a bash function, `"$@"`, `west update --narrow -o=--depth=1`.
- [ ] `scripts/run_native_sim.sh`: `-stop_at`, `tee`, `grep -q` as a test, why the program runs in the image.
- [ ] `docs/interview/cheatsheet.md`: each line must be in your own words.
- [ ] `scripts/build.sh` (commit `aec1a54`): `SOURCE_DATE_EPOCH`, `-DBUILD_VERSION`,
      `-DAPP_BUILD_VERSION`, `git describe --dirty`, the `--` after `west build`.
      Result: the same `zephyr.bin` hash on arm64 and amd64.
- [ ] Everything that comes later in the sprint (ztest/twister test).

Good exercise: delete a file, write it again from memory, compare with `git diff`.

## Phase 1 items that are still open

- [ ] Reproducibility concepts: unpinned `apt-get`, lock files.
- [ ] Add the hash comparison as a CI job (build on two runners, compare SHA256).
- [ ] `docs/roadmap.md`: checkboxes and risks (SuperMini OK, `native_sim` works on arm64,
      the phone gives no USB power to the board).
- [ ] `docs/interview/phase-1.md`: 3 questions, answer them first.
- [ ] Pin the GitHub Actions by commit SHA, not by tag.

## Restore mentor mode

1. Restore the full guard list: `git show d422f85:.claude/settings.json > .claude/settings.json`
2. Continue with the open Phase 1 items, then Phase 2 in small steps.
