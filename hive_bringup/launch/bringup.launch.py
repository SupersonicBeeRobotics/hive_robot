"""Hive on hardware. Until a real driver exists the default plugin is ros2_control's mock."""
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, IncludeLaunchDescription
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare


def generate_launch_description():
    description_package = LaunchConfiguration('description_package')
    return LaunchDescription([
        DeclareLaunchArgument('description_package', default_value='hive_description'),
        DeclareLaunchArgument('hardware_plugin', default_value='mock_components/GenericSystem',
                              description='ros2_control system plugin of the physical drive'),
        IncludeLaunchDescription(
            PathJoinSubstitution([FindPackageShare(description_package), 'launch', 'description.launch.py']),
            launch_arguments={'hardware_plugin': LaunchConfiguration('hardware_plugin')}.items(),
        ),
        Node(
            package='controller_manager',
            executable='ros2_control_node',
            parameters=[PathJoinSubstitution(
                [FindPackageShare('hive_bringup'), 'config', 'controller_manager.yaml'])],
            remappings=[('~/robot_description', '/robot_description')],
            output='screen',
        ),
        IncludeLaunchDescription(
            PathJoinSubstitution([FindPackageShare('hive_controllers'), 'launch', 'controllers.launch.py']),
            launch_arguments={'description_package': description_package}.items(),
        ),
    ])
