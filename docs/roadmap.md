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
- [ ] Minimal application: boot message with firmware version, simulated
      temperature value.
- [ ] Data module (filtering, formatting, thresholds) without hardware
      dependency.
- [ ] `Dockerfile`: base image pinned by digest, only the RISC-V toolchain,
      multi-arch (arm64 + amd64).
- [ ] `scripts/build.sh <target>`: the same result locally and in CI.
- [ ] Targets: ESP32-C3 SuperMini and `native_sim/native/64` (fallback:
      `qemu_riscv32`).
- [ ] Explain reproducibility: pinned versions, containers, `SOURCE_DATE_EPOCH`,
      lock files.

### Phase 2 – CI pipeline

- [ ] `.gitlab-ci.yml` with the stages lint → build → test → package → release.
- [ ] The same pipeline for GitHub Actions. Comparison in
      `docs/ci-comparison.md`.
- [ ] Lint: clang-format check, cppcheck or clang-tidy, markdownlint, link
      check.
- [ ] Build matrix for both targets.
- [ ] Caching (toolchain, ccache). Build time before and after in the README.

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

Workflow: write the code on the Mac. Copy it to the build host with `rsync`. Run
`scripts/build.sh` on the build host over SSH.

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

## Open risks

| Risk                                             | Plan                                                                                        |
| ------------------------------------------------ | ------------------------------------------------------------------------------------------- |
| `native_sim` on an arm64 host is not verified    | Test it in Phase 1. Fallback: `qemu_riscv32` or `qemu_x86`.                                 |
| Zephyr may have no dedicated SuperMini board     | Check `west boards`. Fallback: `esp32c3_devkitm` + overlay for the USB-Serial-JTAG console. |
| Phone has no fan: thermal throttling             | Accept slower builds. Use ccache.                                                           |
| Phone on permanent charge: battery wear          | Use a charge limit if available.                                                            |
| Hosted CI runners are amd64, build host is arm64 | Multi-arch image with `docker buildx`.                                                      |
| `docker` group gives root rights on the host     | Acceptable on a private build host. Revisit for the HIL runner.                             |
