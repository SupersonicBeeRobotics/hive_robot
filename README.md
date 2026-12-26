# Hive Robot

> **Not ready.** Hive is a placeholder for a future robot. There is no physical Hive yet, the model is a simple box, and the robot launch runs on mock hardware only. Nothing here is tested on real hardware or ready to use. It exists to keep the repository structure in place.

Robot packages and development workspace for the Hive robot on ROS 2 Lyrical. It shares the SB Robotics packages with Comb.

## Quick start

Use VS Code with the Dev Containers extension installed.

```bash
mkdir hive_ws && cd hive_ws
git clone git@github.com:SupersonicBeeRobotics/hive_robot.git
code hive_robot
```

Then reopen the folder in the container. On the first start it clones the other repositories next to `hive_robot`, installs the dependencies and builds everything.

> Note: The full workspace is available under `~/hive_ws` in the container. Sources stay on the host next to `hive_robot`, and build data is persisted on the host in `~/.cache/sbrobotics/hive_ws` across container rebuilds.

## Packages

- **hive_robot**: Metapackage, everything the robot computer needs
- **hive_bringup**: Launch files and parameters for the real robot (mock hardware for now)
- **hive_controllers**: Controller configuration and teleop, shared with simulation
- **hive_navigation**: Navigation configuration and maps (empty)
- **hive_viz**: RViz configuration (not installed on the robot)

## VS Code tasks

- **Workspace: Bootstrap**: Clones missing repositories, installs dependencies and builds
- **Workspace: Build**: Builds the workspace (Ctrl+Shift+B)
- **Workspace: Build package**: Builds one selected package and its dependencies
- **Workspace: Test**: Runs the tests
- **Workspace: Clean build**: Removes build, install and log
- **Static Analysis**: Runs clang-format, cppcheck and shellcheck
- **Launch: Simulation**: Starts Gazebo with the robot
- **Launch: Robot (mock hardware)**: Starts the robot with ros2_control mock hardware
- **Launch: RViz**: Opens RViz for the simulation or the robot
- **Teleop: Keyboard**: Keyboard control for the simulation or the robot

## Robot computer

```bash
vcs import --input hive_robot/hive.repos src
colcon build --base-paths src --packages-up-to hive_robot
```
