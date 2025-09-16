# Frenetix real time motion planning guide

This repository provides an open-source reference implementation of a real-time trajectory planning module for autonomous vehicles. The system separates the main planning module and simulation environment and runs on dedicated embedded hardware using a real-time operating system (RTOS). It includes three primary components:

- **Frenetix-Motion-Planner**: Runs on a Linux PC (preferably x86, since using ARM computers leads to the user having to build some dependencies manually)
- **actuation_packages & build.sh**: Runs on a Linux PC and acts as a communication bridge between the simulation environment and the embedded hardware.
- **rt_motion_planning**: Runs on an embedded platform and performs trajectory planning real time.

## 🔧 Installation & Build Instructions

<details>
<summary><strong>📦 Physical Setup</strong></summary>

The image below shows the physical setup required to work with either the ARM Development Platform or the NXP Platform.

![Arm Development Platform Physical Setup](/images/arm_board_physical_setup.jpg)

Connect the embedded board (NXP Evaluation Board or ARM Cortex-R Automotive Development System) as follows:

- Power via the standard power connector
- Debugging interface via JTAG to the PC (via S32 debug probe or Lauterbach probe)
- Ethernet cable to the same network as the PC
- Serial connection to view console output (e.g., via USB-UART)

> 💡 Use `/dev/ttyUSB*` on Linux or `COM*` on Windows and configure your serial tool (e.g. PuTTY or minicom) to 115200 baud.

> 💡 **Note:** When working with the ARM system, make sure you use the correct ethernet port.

</details>

<details>
<summary><strong>⚙️ Zephyr RTOS Setup (rt_motion_planning)</strong></summary>

1. **Install Required Tools**

   Follow [Zephyr's Getting Started Guide](https://docs.zephyrproject.org/latest/develop/getting_started/index.html)

2. **Clone & Configure the Project**

   ```bash
   git clone https://gitlab.arm.com/automotive-and-industrial/safety-island/actuation-demo.git -b v2.1
   cd actuation-demo
   git submodule init
   git submodule update
   pip3 install -r zephyr/scripts/requirements-base.txt
   west init -l zephyr_app
   west update
   west zephyr-export
   ```

3. **Add the Planner Module**

   Place the `rt_motion_planning` directory into the root of the actuation-demo repo.

4. **Build the Application**

   ```bash
   west build -b s32z270dc2_rtu0_r52@D rt_motion_planning
   ```
   > ✅ For ARM board: add `-DEXTRA_DTC_OVERLAY_FILE=arm_ethernet.overlay` to enable Ethernet.

5. **Flash the Board**

   ```bash
   west debug --s32ds-path=/usr/local/NXP/S32DS.3.6.3 --elf-file ~/actuation-demo/build/zephyr/zephyr.elf --tool-opt='--batch'
   ```

</details>

<details>
<summary><strong>⚙️ Communication Bridge Setup (actuation_packages & build.sh)</strong></summary>

1. **Clone the Project**

   ```bash
   git clone https://gitlab.arm.com/automotive-and-industrial/safety-island/actuation-demo.git -b v2.1
   cd actuation-demo
   ```

2. **Replace the Packages and Files**

   Replace `actuation_packages` in actuation-demo with the `actuation_packages` from this repo.
   Do the same with `build.sh`.

3. **Build the Application**

   Run the docker container:
    ```bash
    cd..
    chmod +x launch_autoware_actuation_demo_docker.sh
    ./launch_autoware_actuation_demo_docker.sh
    ```

    This script performs the following steps:

    - Enables X11 forwarding on the host (necessary for GUI applications inside Docker).
    - Starts the Docker container with proper environment variables and volume mounts for X11 and authentication.

    Inside the container run:
   ```bash
   ./build.sh
   ```

4. **Run the Application**

    Inside the container, install [tmux](https://github.com/tmux/tmux/wiki/Installing). Then open two windows.

    On both windows, run;
    ```bash
    source install/setup.bash
    export ROS_DOMAIN_ID=1
    export CYCLONEDDS_URI=$(pwd)/cyclonedds.xml
    ```

    On the 1st window, run:
    ```bash
    ros2 launch actuation_message_converter actuation_message_converter.launch.py
    ```
    
    On the 2nd window, run:
    ```bash
    ros2 launch rosbridge_server rosbridge_websocket_launch.xml
    ```

</details>

<details>
<summary><strong>⚙️ Simulation Environment Setup (Frenetix-Motion-Planner)</strong></summary>

1. Follow the installation guide from the README inside the `Frenetix-Motion-Planner` folder.

2. Additionally, install roslibpy.

3. Run `python3 main.py` inside `Frenetix-Motion-Planner`.
</details>