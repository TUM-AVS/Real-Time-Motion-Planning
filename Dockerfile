# Copyright (c) 2022-2024, Arm Limited.
# SPDX-License-Identifier: Apache-2.0

ARG BASE_IMAGE=ghcr.io/autowarefoundation/autoware:humble-20231115-prebuilt

FROM $BASE_IMAGE AS autoware

ARG USER=root
ARG UID=0

SHELL ["/bin/bash", "-c"]

# Install dependencies
RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
      -o /usr/share/keyrings/ros-archive-keyring.gpg && \
    apt-get update && \
    apt install --no-install-recommends -y unzip python3-pip wget && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Ensure the default ROS middleware is used
RUN echo "unset RMW_IMPLEMENTATION" >> ~/.bashrc

# The gdown version installed in the base image has a breaking bug. Update to
# the next version that has the fix.
# See https://github.com/wkentaro/gdown/issues/291
RUN pip3 install gdown==v4.7.3

# Add user
RUN if [[ "$USER" != "root" ]]; then \
        useradd --no-log-init -u "$UID" -m -d "/home/$USER" -s "/bin/bash" "$USER" && \
        echo "$USER ALL=NOPASSWD: ALL" >> /etc/sudoers.d/actuation \
        ; \
    fi

USER $UID

FROM autoware AS zephyr

USER root

ARG ZSDK_VERSION=0.16.3
ARG BUILD_ARCH=aarch64

# Install dependencies
RUN apt-get update && \
    apt install --no-install-recommends -y ninja-build && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Clone actuation-demo repo
WORKDIR /home/$USER
RUN git clone https://gitlab.arm.com/automotive-and-industrial/safety-island/actuation-demo.git -b v2.0
WORKDIR actuation-demo

# Initialize and update submodules
RUN git submodule init && git submodule update

# Install Zephyr Python requirements
RUN pip3 install -r zephyr/scripts/requirements-base.txt

# Add your rt_motion_planning module into the repo
COPY rt_motion_planning ./rt_motion_planning

# Replace actuation_packages and build.sh with your versions
COPY actuation_packages ./actuation_packages
COPY build.sh ./build.sh
RUN chmod +x build.sh

# Install additional dependencies and set up Zephyr SDK
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install --no-install-recommends -y \
      git cmake ninja-build gperf \
      ccache dfu-util device-tree-compiler wget python3-dev python3-venv python3-tk \
      xz-utils file make gcc gcc-multilib g++-multilib libsdl2-dev libmagic1 && \
    apt-get clean && rm -rf /var/lib/apt/lists/* && \
    \
    # Create venv and install west
    python3 -m venv /home/$USER/zephyrproject/.venv && \
    /home/$USER/zephyrproject/.venv/bin/pip install --upgrade pip && \
    /home/$USER/zephyrproject/.venv/bin/pip install west && \
    \
    # Initialize Zephyr project
    /home/$USER/zephyrproject/.venv/bin/west init /home/$USER/zephyrproject && \
    cd /home/$USER/zephyrproject && \
    /home/$USER/zephyrproject/.venv/bin/west update && \
    /home/$USER/zephyrproject/.venv/bin/west zephyr-export && \
    /home/$USER/zephyrproject/.venv/bin/west packages pip --install && \
    cd /home/$USER/zephyrproject/zephyr && \
    /home/$USER/zephyrproject/.venv/bin/west sdk install
