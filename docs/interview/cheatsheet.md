# Interview cheat sheet – CI/CD & Build Engineer (Embedded)

Short answers, each linked to smart-ci. Say the **bold** words.

## 1. The 60-second pitch

> "smart-ci is a Zephyr firmware for an ESP32-C3 sensor node. The firmware is small on purpose.
> The product is the build system around it: a **pinned west manifest**, a **digest-pinned,
> multi-arch Docker image** with the Zephyr SDK, and **one build script** that gives the same
> result on my arm64 build host and on an amd64 CI runner. It builds two targets: the real board,
> where I flashed it and read the sensor, and **native_sim**, where the same code runs as a Linux
> program for fast tests. The logic sits in a **hardware-independent module**, so unit tests run
> without hardware. Next steps are the CI pipeline, ztest with twister, and a hardware-in-the-loop
> runner."

## 2. Reproducible builds

| Question | Answer |
|---|---|
| What makes a build reproducible? | Same inputs → same output. **Pin everything**: sources, tools, base image, dependencies. Run in a **container**. Remove time and path differences. |
| How did you pin the sources? | `west.yml` pins Zephyr to `v4.5.0`. Zephyr pins its modules by **commit SHA** (transitive pin). |
| Tag vs SHA? | A tag is a name and **can move**. A SHA is a hash of the content: **immutable**. |
| How did you pin the toolchain? | Docker base image by **digest** (`@sha256:…`), SDK by version (`ARG ZEPHYR_SDK_VERSION`), Python tools with `==` and a requirements file at a fixed tag. |
| What is still not reproducible? | `apt-get install` takes the newest package versions of that day. Fix: pin package versions, or use a snapshot mirror (`snapshot.ubuntu.com`). Also build timestamps. |
| `SOURCE_DATE_EPOCH`? | A standard environment variable. Build tools use it instead of the current time. Set it to the commit time (`git log -1 --format=%ct`), then two builds of one commit give the same bytes. |
| Lock file? | A file with the **exact resolved versions** of all dependencies, incl. transitive ones, often with hashes (`pip-compile --generate-hashes`, `package-lock.json`, `Cargo.lock`). `west.yml` with SHAs is similar. |
| How do you prove reproducibility? | Build twice (two machines or clean containers) and compare the **SHA256** of the binaries. |
| **My proof** | Same commit, built on the arm64 phone and on an amd64 CI runner: first **different** hashes. A `strings` diff showed a `__DATE__`/`__TIME__` stamp and a version banner from `git describe` (the shallow CI clone had no tags). Fix in `build.sh`: `SOURCE_DATE_EPOCH` = commit time, explicit `-DBUILD_VERSION` / `-DAPP_BUILD_VERSION`. Result: `zephyr.bin` **identical** (`c15e762b…`) on both hosts. `native_sim` stays different – correct, it is x86-64 vs arm64 machine code. |

## 3. Docker

| Question | Answer |
|---|---|
| Container vs VM? | A container **shares the host kernel**; the image supplies the userland. A VM has its own kernel. Containers start in milliseconds. |
| Layers and cache? | Each instruction is a cached layer. Put rarely changing steps first. Clean up (`rm -rf /var/lib/apt/lists/*`) **in the same `RUN`**. |
| Multi-arch? | One tag, several platform images behind an **index digest**. Build with `docker buildx --platform linux/amd64,linux/arm64`. I used `uname -m` to pick the SDK for each arch. |
| Root in containers? | Default user is root; files in bind mounts become root-owned. I run builds with `--user "$(id -u):$(id -g)"`. Otherwise Git fails with "dubious ownership". |
| Multi-stage build? | Several `FROM` stages; copy only results into the final stage. Keeps runtime images small. |
| Why `-it` not in CI? | CI has no TTY: `-t` fails with "the input device is not a TTY". |
| Debug example? | Containers had no internet. Host OK, router not → forwarding/NAT problem, not DNS. `nft list ruleset` showed the firewall's forward chain dropped `docker0`. Config on disk ≠ running config. |

## 4. CI/CD concepts

| Question | Answer |
|---|---|
| CI vs CD? | **CI**: build and test every change automatically. **CD**: delivery – every green build is releasable; deployment – it goes out automatically. |
| Typical stages? | lint → build → test → package → release. Fail fast: cheap checks first. |
| Artifact vs cache? | **Artifact** = a result to keep or pass to the next job (firmware `.bin`, test report). **Cache** = speed-up only, may be missing, must never change results (ccache, pip, west modules). |
| Build matrix? | One job definition, run for several values (targets, OS, compiler). smart-ci: `esp32c3`, `native_sim`. `fail-fast: false` lets all entries finish. |
| Hosted vs self-hosted runner? | Hosted: clean, scalable, no hardware. Self-hosted: own hardware (USB boards, ARM), but you maintain and **secure** it – never on public repos from forks. |
| Same build locally and in CI? | Put the logic in a **script in the repo** (`scripts/build.sh`). The CI YAML only calls it. No logic hidden in YAML. |
| Exit codes? | CI decides green/red only from the exit code. `set -euo pipefail` in bash. |
| Secrets? | Store in the CI secret store, mask in logs, least privilege. Read-only **deploy key** for my build host. |
| Speed up a slow pipeline? | Cache (Docker layers, ccache, dependencies), prebuilt image in a registry, parallel jobs, shallow clones (`west update --narrow -o=--depth=1`), run only affected jobs. Measure first. |
| Flaky tests? | Find the cause first. Isolate, add timeouts, controlled retries (with a log of each retry), quarantine, never silently ignore. |

## 5. GitHub Actions vs GitLab CI vs Jenkins

| | GitHub Actions | GitLab CI | Jenkins |
|---|---|---|---|
| Config | `.github/workflows/*.yml` | `.gitlab-ci.yml` | `Jenkinsfile` (Groovy) |
| Structure | workflow → jobs → steps | stages → jobs | pipeline → stages → steps |
| Reuse | **actions** (marketplace) | `include`, `extends`, templates | shared libraries, plugins |
| Runners | GitHub-hosted / self-hosted | shared / group / project runners, executors (Docker, shell) | controller + agents |
| Order | `needs:` between jobs | stages in order, `needs:` for DAG | sequential stages, `parallel` |
| Strength | Ecosystem, easy start | All-in-one (registry, MR, environments) | Very flexible, on-prem, old setups |

GitLab runner executors: **Docker** (clean, isolated, needs device passthrough for USB) vs **shell** (simple, direct USB access, but jobs share state – clean up!).

## 6. Zephyr

| Term | Answer |
|---|---|
| west | Meta-tool: manages repos from `west.yml`, wraps build/flash. |
| Devicetree | Describes the **hardware**. Overlays change nodes per app/board. |
| Kconfig | Selects the **software** that is compiled (`prj.conf`). A driver needs both. |
| `find_package(Zephyr)` before `project()` | Zephyr selects the cross-compiler before CMake detects a compiler. |
| native_sim | App as Linux program; fast tests without hardware. |
| ztest / twister | ztest = unit test framework. twister = test runner: finds tests, builds for many boards, runs them, writes **JUnit XML**. |
| Hardware abstraction | `temp_source.h` with an ESP32 and a simulated implementation, selected by CMake per board. |

## 7. Testing and HIL

- **Test pyramid:** many unit tests (native_sim, fast) → fewer integration tests → few HIL tests (slow, real hardware).
- **HIL setup:** self-hosted runner with tag `hil-esp32`, board on USB, flash with `esptool`, read the console with **pytest + pyserial**, check boot message, version and plausible values.
- **HIL traps I saw myself:** the board boots before the monitor is open; RST **disconnects the USB-Serial-JTAG port**. So: reset, wait for the port, then read with a timeout. Power: my phone gives no VBUS, so the HIL host must be a normal PC/server.
- **Flaky hardware:** timeouts, retry the flash once, hard reset before each test, USB hub with power switching, log everything as artifacts.
- **Coverage:** gcovr on native_sim builds, report as artifact / MR widget.

## 8. Embedded Linux: Yocto vs Buildroot

| | Buildroot | Yocto |
|---|---|---|
| Idea | Simple: Makefiles + Kconfig → one rootfs image | Layers + recipes (BitBake) → a full distro |
| Learning curve | Low | High |
| Strength | Small, fast, easy | Scalable, layers per vendor/product, package feeds, SBOM support |
| CI topics | Cache `dl/` and ccache | Cache `DL_DIR` and **`SSTATE_DIR`** (shared state), long builds, big disks |

## 9. Release and traceability

- **SemVer:** MAJOR.MINOR.PATCH. Conventional Commits: `feat` → minor, `fix` → patch, `!`/BREAKING → major.
- **Version in the binary:** Zephyr `VERSION` file → `APP_VERSION_STRING`; later from the Git tag (`git describe`).
- **Release content:** `.bin`, **SHA256 checksum**, changelog, **SBOM** (syft, SPDX/CycloneDX), optional signature (cosign / MCUboot image signing).
- **Traceability:** binary → version → Git tag → commit → pipeline run → exact image digest and manifest.

## 10. Git

- **Merge vs rebase:** merge keeps history with a merge commit; rebase makes a linear history but rewrites commits – never on shared branches.
- **Branching:** trunk-based with short feature branches + MR/PR checks.
- Small commits with clear messages; one topic per commit (I separated format changes from content changes).

## 11. Questions to ask the interviewer

- Which CI system and runners do you use, and how do you handle hardware tests?
- How long does a full pipeline take, and what is the biggest pain point today?
- Do you use Yocto or Buildroot, and how do you cache the builds?
- How do you manage toolchain versions across teams?
