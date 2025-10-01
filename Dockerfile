FROM gitlab.lrz.de:5005/autonomous-vehicle-systems/tum-planning/frenetix/glenn_tungka_real_time_motion_planning/zephyr_sdk-autoware:latest

ARG USER=root

SHELL ["/bin/bash", "-c"]

WORKDIR /home/$USER/actuation-demo

COPY rt_motion_planning ./rt_motion_planning
COPY actuation_packages ./actuation_packages
COPY build.sh ./build.sh

# Install tmux
RUN apt-get update && apt-get install -y tmux && rm -rf /var/lib/apt/lists/*

RUN chmod +x build.sh

# Initialize west
RUN west init -l zephyr_app && \
    west update && \
    west zephyr-export