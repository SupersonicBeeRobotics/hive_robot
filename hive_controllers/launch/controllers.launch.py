"""Spawn the Hive controllers into a running controller manager (hardware or simulation).

Parameter files, in order: controllers.yaml, the description's drive.yaml,
then an optional overrides file (e.g. simulation tuning and use_sim_time).
"""
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, OpaqueFunction
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare


def _spawners(context):
    controllers = FindPackageShare('hive_controllers').perform(context) + '/config/controllers.yaml'
    drive = (FindPackageShare(LaunchConfiguration('description_package')).perform(context)
             + '/config/drive.yaml')
    overrides = LaunchConfiguration('overrides').perform(context)
    extra = ['-p', overrides] if overrides else []
    return [
        Node(package='controller_manager', executable='spawner',
             arguments=['joint_state_broadcaster', '-p', controllers, *extra]),
        Node(package='controller_manager', executable='spawner',
             arguments=['drive_controller', '-p', controllers, '-p', drive, *extra]),
    ]


def generate_launch_description():
    return LaunchDescription([
        DeclareLaunchArgument('description_package', default_value='hive_description'),
        DeclareLaunchArgument('overrides', default_value='',
                              description='Extra controller parameter file, loaded last'),
        OpaqueFunction(function=_spawners),
    ])
