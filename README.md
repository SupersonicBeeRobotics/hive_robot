# hive_robot

Robot-specific ROS 2 packages of the Hive robot (placeholder scaffold, ROS 2 Lyrical).

| Package | Role | In `hive_robot` install |
|---|---|---|
| `hive_robot` | Metapackage for the robot computer | — |
| `hive_bringup` | Controller manager, hardware plugin, physical launch | yes |
| `hive_controllers` | Controller parameters and spawn launch, teleop; shared with simulation | yes |
| `hive_navigation` | Nav2 parameters and maps (placeholder) | yes |
| `hive_viz` | RViz views for an operator machine | no |

The model lives in the separate `hive_description` repository; simulation in `hive_simulation`.
Nothing here depends on a simulator.

## Develop

Clone `hive_robot` into an empty folder, open it in VS Code and select
**Dev Containers: Reopen in Container**. On first start the container imports `hive_description`
and `hive_simulation` next to it, installs dependencies and builds (`scripts/setup.sh bootstrap`).
Then use the VS Code tasks: Build (Ctrl+Shift+B), Test, Launch simulation, Launch robot, RViz, Teleop.

## Robot computer

```bash
vcs import --input hive_robot/hive.repos src
colcon build --base-paths src --packages-up-to hive_robot
ros2 launch hive_bringup bringup.launch.py        # mock hardware until a driver exists
```

`hive.repos` lists the robot computer set, `hive_dev.repos` the development set.
Use another description variant with `description_package:=<name>` (see the description contract
in `hive_description`).
