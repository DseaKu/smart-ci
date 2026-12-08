# Roadmap

This file describes the plan for smart-ci. It records the phases, the decisions
and the open risks.

## Goal

smart-ci is a portfolio project for a job as "CI/CD & Build Engineer (Embedded
Software)". The firmware is only the payload. The reproducible build, the CI/CD
pipeline and the automated tests are the product.

Rules:

- Do one phase at a time. Stop after each phase and review it.
- Prefer simple solutions. Every line must be explainable in an interview.
- Explain each new concept in 2–5 sentences before the implementation.

## Phases

### Phase 1 – Reproducible build

- [x] West workspace with `west.yml`. Zephyr pinned to one release tag. Module
      allowlist.
- [x] Minimal application: boot message with firmware version, die temperature
      from the internal sensor (simulated value on `native_sim`), read in a loop.
      Runs on the real board.
- [x] Data module (milli-degree conversion, threshold) without hardware
      dependency. Temperature source behind `temp_source.h`, selected in CMake.
      Filtering and negative-value formatting are open (Phase 3, with tests).
- [x] `Dockerfile`: base image pinned by digest, only the RISC-V toolchain,
      multi-arch (arm64 + amd64).
- [x] `scripts/build.sh <target>`: the same result locally and in CI. Proven:
      the same `zephyr.bin` SHA256 on the arm64 build host and an amd64 runner.
- [x] Targets: ESP32-C3 SuperMini and `native_sim/native/64`.
- [x] `SOURCE_DATE_EPOCH` and explicit `BUILD_VERSION` / `APP_BUILD_VERSION`.
- [ ] Explain reproducibility: pinned versions, containers, lock files, unpinned
      `apt-get` packages. Write `docs/interview/phase-1.md`.

### Phase 2 – CI pipeline

- [ ] `.gitlab-ci.yml` with the stages lint → build → test → package → release.
- [x] GitHub Actions pipeline (`.github/workflows/ci.yml`): lint → build
      matrix → smoke test → checksums → artifacts.
- [ ] Comparison GitLab CI vs GitHub Actions in `docs/ci-comparison.md`.
- [x] Lint: shellcheck.
- [ ] Lint: clang-format check, cppcheck or clang-tidy, markdownlint, link
      check.
- [x] Build matrix for both targets (`fail-fast: false`).
- [x] Caching: Docker layers (`type=gha`) and the west workspace (key: hash of
      `west.yml`). First run 4 min 32 s, cached run 2 min 3 s.
- [ ] ccache. Build time before and after in the README.
- [ ] Pin the GitHub Actions by commit SHA.

### Phase 3 – Automated tests

- [ ] Unit tests with ztest for the data module.
- [ ] Run the tests with twister on native_sim or QEMU in the pipeline.
- [ ] JUnit XML output, shown in the merge request / pull request.
- [ ] Coverage report with gcovr.

### Phase 4 – Hardware-in-the-Loop (HIL)

- [ ] Self-hosted GitLab runner on the home server. Docker executor vs shell
      executor (ADR).
- [ ] The ESP32-C3 is connected through USB (`/dev/ttyACM0`, USB-Serial-JTAG).
- [ ] Job with the runner tag `hil-esp32` flashes the firmware (`west flash` or
      `esptool.py`).
- [ ] pytest + pyserial check the boot message, the version and the sensor
      values.
- [ ] Handle flaky hardware tests: timeouts, retries, board reset, USB
      re-enumeration.
- [ ] Setup documentation in `docs/hil-setup.md`.

### Phase 5 – Release and traceability

- [ ] Semantic version from Git tags, compiled into the binary.
- [ ] Release with `.bin`, SHA256 checksum and changelog (generated from
      Conventional Commits).
- [ ] SBOM (for example syft). Optional: sign the binary.

### Optional

- [ ] Jenkinsfile for the same pipeline.
- [ ] ESP32-S3 DevKitC-1 N16R8 as a second target (Xtensa) in the build matrix.
- [ ] Buildroot or Yocto gateway image for QEMU that receives MQTT data, built
      in CI.
- [ ] Rust firmware variant (esp-hal) in the build matrix.
- [ ] MQTT over Wi-Fi in the firmware.

## Environment

| Item                 | Value                                                                        |
| -------------------- | ---------------------------------------------------------------------------- |
| Main board           | ESP32-C3 SuperMini (RISC-V, native USB-Serial-JTAG)                          |
| Build host           | Poco F1 with Nura (postmarketOS based, Alpine, `apk`, systemd), aarch64      |
| Docker on build host | Docker Engine, data root `/home/docker`, storage driver overlayfs, cgroup v2 |
| Development machine  | MacBook Air M4 (arm64)                                                       |
| HIL runner           | Home server (Phase 4)                                                        |
| Repositories         | GitHub `DseaKu/smart-ci` (private for now), GitLab mirror later              |

Workflow: write the code on the Mac and push it. On the build host, run
`git pull` (read-only deploy key) and `scripts/build.sh <target>`. Flash from
the Mac with `esptool`, because the phone gives no USB power to the board.

The interview sprint (2026-12-08) is documented in
[after-interview.md](after-interview.md).

## Decisions

| Nr. | Decision                                | Record                                         |
| --- | --------------------------------------- | ---------------------------------------------- |
| 1   | ESP32-C3 SuperMini is the main target   | [ADR 0001](adr/0001-esp32c3-main-target.md)    |
| 2   | Poco F1 (arm64) is the local build host | [ADR 0002](adr/0002-arm64-phone-build-host.md) |
| 3   | Docs as code, Conventional Commits      | [Conventions](#conventions)                    |

## Conventions

### Documentation

All docs are Markdown in this repository, in English. They change in the same
commit as the code.

| File                        | Content                                                        |
| --------------------------- | -------------------------------------------------------------- |
| `README.md`                 | Overview, architecture diagram (Mermaid), build, tests, badges |
| `docs/roadmap.md`           | This file: phases, decisions, risks                            |
| `docs/interview/phase-N.md` | Concepts and interview questions of phase N                    |
| `docs/adr/NNNN-*.md`        | One Architecture Decision Record for each important decision   |
| `docs/ci-comparison.md`     | GitLab CI vs GitHub Actions (Phase 2)                          |
| `docs/hil-setup.md`         | Runner and USB setup (Phase 4)                                 |
| `CHANGELOG.md`              | Generated in Phase 5. Do not edit it manually.                 |

Learning mode: at the end of each phase, `phase-N.md` gets 3 interview questions
without answers. The author writes an answer first. The model answer comes after
that.

### Commits

- [Conventional Commits](https://www.conventionalcommits.org/):
  `type(scope): summary`.
- Types: `feat`, `fix`, `docs`, `build`, `ci`, `test`, `refactor`, `chore`.
- Small commits. Push only after review.

## Closed risks

| Risk                                          | Result                                                    |
| --------------------------------------------- | --------------------------------------------------------- |
| `native_sim` on an arm64 host is not verified | Works with `native_sim/native/64`. Run it in the image (glibc). |
| Zephyr may have no dedicated SuperMini board  | Board `esp32c3_supermini` exists in Zephyr v4.5.0.        |

## Open risks

| Risk                                             | Plan                                                                                        |
| ------------------------------------------------ | ------------------------------------------------------------------------------------------- |
| Phone gives no USB power (VBUS) to the board     | Flash from the Mac now. HIL runner on the home server (Phase 4), or a powered USB hub.      |
| Shallow CI clone changes `git describe` output   | Versions passed explicitly in `build.sh`.                                                   |
| `apt-get` packages in the image are not pinned   | Pin versions or use `snapshot.ubuntu.com`.                                                  |
| Phone has no fan: thermal throttling             | Accept slower builds. Use ccache.                                                           |
| Phone on permanent charge: battery wear          | Use a charge limit if available.                                                            |
| Hosted CI runners are amd64, build host is arm64 | Multi-arch image with `docker buildx`.                                                      |
| `docker` group gives root rights on the host     | Acceptable on a private build host. Revisit for the HIL runner.                             |
