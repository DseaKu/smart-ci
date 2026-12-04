# 0002 – A Poco F1 (arm64) is the local build host

- Status: accepted
- Date: 2026-12-04

## Context

The local builds need a Linux host with Docker. Available machines: MacBook Air M4,
Linux PC (x86_64), home server, and a Poco F1 phone with Nura (postmarketOS based).
The hosted CI runners of GitHub and GitLab are mostly x86_64.

## Decision

The Poco F1 is the local build host. Code is written on the Mac, copied with `rsync`
and built over SSH.

Host setup:

- Docker Engine with `data-root` `/home/docker`, because `/` has only 13 GB and `/home` has ~90 GB.
- Storage driver overlayfs on ext4, cgroup v2, systemd.
- The build user is in the `docker` group.

## Alternatives

- **MacBook Air M4.** Docker runs in a Linux VM. USB passthrough for flashing is difficult.
- **Linux PC (x86_64).** The same architecture as the CI runners. It is the simplest
  option, but it does not test the arm64 path.
- **Docker context over SSH.** The Mac client uses the phone daemon. Bind mounts then
  refer to the phone filesystem. This is confusing.

## Consequences

- The host libc (musl) does not matter. The container has its own glibc userland.
- The Docker image must be multi-arch (arm64 + amd64). We build it with `docker buildx`.
- `native_sim` on an arm64 host is not verified. Fallback: QEMU targets.
- No fan: long builds become slower because of thermal throttling.
- The `docker` group gives root rights on the host. This is acceptable on a private machine.
