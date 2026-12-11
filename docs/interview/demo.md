# 2-minute demo

Commit `7a69a09`, CI run <https://github.com/DseaKu/smart-ci/actions/runs/48260349766>.

## Before the interview

- [ ] Open the run page in the browser.
- [ ] Open a terminal on the build host: `ssh poci`, then `cd ~/projects/smart-ws/smart-ci`.
- [ ] Optional: ESP32-C3 on the Mac, `scripts/flash.sh` ready.

## The demo

| # | Show | Say |
|---|---|---|
| 1 | The run page: `lint`, `build (esp32c3)`, `build (native_sim)`, all green | "Each push runs lint, then a build matrix for the real board and the simulator." |
| 2 | `.github/workflows/ci.yml` | "The YAML only calls scripts from the repo. The same scripts run on my build host." |
| 3 | Job `build (native_sim)` → step "Smoke test" | "The firmware runs as a Linux program. 120 simulated seconds take under one second. The test checks the threshold on both sides: 50 °C no warning, 51 °C warning." |
| 4 | Job `build (esp32c3)` → step "Checksums" | "This is the SHA256 of the firmware from the amd64 runner." |
| 5 | Terminal: `sha256sum build/esp32c3/zephyr/zephyr.bin` | "And this is my arm64 build host. Same commit, same hash: the build is reproducible." |
| 6 | Optional: `scripts/flash.sh ~/Downloads/zephyr` | "I flash the CI artifact, not a local build. The script checks the hash first." |

Expected hash of `zephyr.bin` at `7a69a09`:

```
e3cf4f64225c45f9ae594304848067d28155c92b8518ff5be7c03289ac73af66
```

## If they ask "Was it always the same?"

"No. At first the hashes were different. A `strings` diff showed a compile
timestamp and a version string from a shallow clone. I fixed both with
`SOURCE_DATE_EPOCH` and an explicit version."

## Rules

- Do not push before the interview: a new commit gives a new hash.
- If something fails live, explain how you would debug it. That is also a good answer.
