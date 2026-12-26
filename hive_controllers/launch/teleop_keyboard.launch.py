"""Keyboard teleop publishing TwistStamped to the drive controller. Run in its own terminal."""
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node


def generate_launch_description():
    return LaunchDescription([
        DeclareLaunchArgument('use_sim_time', default_value='false'),
        Node(
            package='teleop_twist_keyboard',
            executable='teleop_twist_keyboard',
            prefix='xterm -e',
            parameters=[{
                'stamped': True,
                'frame_id': 'base_link',
                'use_sim_time': LaunchConfiguration('use_sim_time'),
            }],
            remappings=[('cmd_vel', '/drive_controller/cmd_vel')],
        ),
    ])
