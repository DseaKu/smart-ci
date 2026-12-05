FROM ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391

# Do not ask questions during apt installs
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      git cmake ninja-build gperf ccache device-tree-compiler \
      wget xz-utils file make gcc g++ \
      python3 python3-venv python3-pip \
 && rm -rf /var/lib/apt/lists/*

# Python tools go into a virtual environment
RUN python3 -m venv /opt/venv
ENV PATH=/opt/venv/bin:$PATH
RUN pip install --no-cache-dir west==1.5.0

ARG ZEPHYR_SDK_VERSION=1.0.1

RUN wget -q \
https://github.com/zephyrproject-rtos/sdk-ng/releases/download/v${ZEPHYR_SDK_VERSION}/zephyr-sdk-${ZEPHYR_SDK_VERSION}_linux-$(uname -m)_minimal.tar.xz \
-O /tmp/sdk.tar.xz \
&& tar -xf /tmp/sdk.tar.xz -C /opt \
&& rm /tmp/sdk.tar.xz

