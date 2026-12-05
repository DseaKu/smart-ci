# smart-ci build image: Zephyr + RISC-V toolchain (ESP32-C3). arm64 + amd64.

# Pinned by index digest (immutable, multi-arch)
FROM ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391

ENV DEBIAN_FRONTEND=noninteractive

# Build tools; delete apt lists in the same layer
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    git cmake ninja-build gperf ccache device-tree-compiler \
    wget xz-utils file make gcc g++ \
    python3 python3-venv python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Python tools in a venv
RUN python3 -m venv /opt/venv
ENV PATH=/opt/venv/bin:$PATH

RUN pip install --no-cache-dir \
    west==1.5.0 \
    esptool==5.7.0 \
    -r \
    https://raw.githubusercontent.com/zephyrproject-rtos/zephyr/v4.5.0/scripts/requirements-base.txt

# Zephyr v4.5.0 needs SDK 1.0.1
ARG ZEPHYR_SDK_VERSION=1.0.1

# Minimal SDK
RUN wget -q \
    https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-$(uname -m)_minimal.tar.xz \
    -O /tmp/sdk.tar.xz \
    && tar -xf /tmp/sdk.tar.xz -C /opt \
    && rm /tmp/sdk.tar.xz

# RISC-V toolchain only; -c registers the SDK for CMake
RUN /opt/zephyr-sdk-${ZEPHYR_SDK_VERSION}/setup.sh -t riscv64-zephyr-elf -c
