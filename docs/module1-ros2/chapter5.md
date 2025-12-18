---
title: Chapter 5 - ROS 2 Launch Files and Parameters
description: Understanding ROS 2 launch files and parameter management for complex robotic systems
learningObjectives:
  - Create launch files to orchestrate multiple nodes
  - Use parameters to configure node behavior
  - Implement complex launch scenarios with conditions and remappings
  - Validate and test launch configurations
prerequisites:
  - Understanding of ROS 2 nodes, communication patterns, and packages
  - Basic programming experience in Python
  - Familiarity with Chapter 1-4 content
keywords:
  - ROS 2
  - Launch
  - Parameters
  - Configuration
  - Orchestration
sidebar_position: 6
---

# Chapter 5: ROS 2 Launch Files and Parameters

This chapter covers the powerful ROS 2 launch system and parameter management. These features allow you to configure and orchestrate complex robotic systems with multiple nodes, parameters, and conditional behaviors.

## Learning Objectives

After completing this chapter, you will be able to:
- Create launch files to start multiple nodes with specific configurations
- Use parameters to configure node behavior dynamically
- Implement complex launch scenarios with conditions and remappings
- Validate and test launch configurations

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 nodes, communication patterns, and packages
- Basic programming experience in Python
- Familiarity with previous chapters in this module

## Core Concepts

### Launch System

The ROS 2 launch system allows you to start multiple nodes with specific configurations simultaneously. It replaces the ROS 1 launch system with a more flexible and programmable approach using Python.

Key features of the ROS 2 launch system:
- Programmable launch files using Python
- Parameter passing to nodes
- Conditional launching of nodes
- Node remapping
- Lifecycle management for nodes
- Event handling and response

### Parameters

Parameters in ROS 2 provide a way to configure node behavior at runtime. They can be:
- Declared within a node
- Set via launch files
- Modified during runtime
- Loaded from YAML configuration files
- Passed as command-line arguments

### Launch File Structure

Launch files in ROS 2 are Python scripts that define the launch description. They typically include:
- Import statements for necessary functions
- A `generate_launch_description()` function
- Definitions for nodes, parameters, and other launch entities
- Return statement with the launch description

## Implementation

### Basic Launch File

Here's a simple launch file that starts a single node:

```python
from launch import LaunchDescription
from launch_ros.actions import Node

def generate_launch_description():
    return LaunchDescription([
        Node(
            package='demo_nodes_py',
            executable='talker',
            name='my_talker',
            parameters=[
                {'param_name': 'param_value'}
            ]
        )
    ])
```

### Launch File with Multiple Nodes

Here's a launch file that starts multiple nodes with parameters:

```python
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node

def generate_launch_description():
    # Declare launch arguments
    use_sim_time = LaunchConfiguration('use_sim_time')
    
    return LaunchDescription([
        # Declare the use_sim_time argument
        DeclareLaunchArgument(
            'use_sim_time',
            default_value='false',
            description='Use simulation clock if true'
        ),
        
        # Launch a talker node
        Node(
            package='demo_nodes_py',
            executable='talker',
            name='my_talker',
            parameters=[
                {'use_sim_time': use_sim_time},
                {'frequency': 2.0}
            ]
        ),
        
        # Launch a listener node
        Node(
            package='demo_nodes_py',
            executable='listener',
            name='my_listener',
            parameters=[
                {'use_sim_time': use_sim_time}
            ]
        )
    ])
```

### Launch File with Remappings

Here's an example showing how to remap topics in a launch file:

```python
from launch import LaunchDescription
from launch_ros.actions import Node

def generate_launch_description():
    return LaunchDescription([
        Node(
            package='demo_nodes_py',
            executable='talker',
            name='remapped_talker',
            remappings=[
                ('chatter', 'my_chatter')
            ]
        ),
        Node(
            package='demo_nodes_py',
            executable='listener',
            name='remapped_listener',
            remappings=[
                ('chatter', 'my_chatter')
            ]
        )
    ])
```

### Launch File with Conditions

Here's a launch file with conditional node launching:

```python
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.conditions import IfCondition
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node

def generate_launch_description():
    # Declare launch arguments
    run_talker = LaunchConfiguration('run_talker')
    
    return LaunchDescription([
        DeclareLaunchArgument(
            'run_talker',
            default_value='true',
            description='Whether to run the talker node'
        ),
        
        Node(
            package='demo_nodes_py',
            executable='talker',
            name='conditional_talker',
            condition=IfCondition(run_talker)
        ),
        
        Node(
            package='demo_nodes_py',
            executable='listener',
            name='always_run_listener'
        )
    ])
```

## Examples

### Example 1: Robot Navigation Launch File

Here's a more complex launch file for a robot navigation system:

```python
from launch import LaunchDescription
from launch.actions import IncludeLaunchDescription, DeclareLaunchArgument
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare

def generate_launch_description():
    # Declare launch arguments
    use_sim_time = LaunchConfiguration('use_sim_time')
    map_file = LaunchConfiguration('map_file')
    
    return LaunchDescription([
        DeclareLaunchArgument(
            'use_sim_time',
            default_value='false',
            description='Use simulation clock if true'
        ),
        
        DeclareLaunchArgument(
            'map_file',
            default_value='maps/my_map.yaml',
            description='Full path to map file to load'
        ),
        
        # Launch localization node
        Node(
            package='robot_localization',
            executable='ekf_node',
            name='ekf_filter_node',
            parameters=[
                PathJoinSubstitution([
                    FindPackageShare('my_robot_config'),
                    'config',
                    'ekf.yaml'
                ]),
                {'use_sim_time': use_sim_time}
            ]
        ),
        
        # Launch map server
        Node(
            package='nav2_map_server',
            executable='map_server',
            parameters=[
                {'yaml_filename': map_file},
                {'use_sim_time': use_sim_time}
            ]
        ),
        
        # Launch costmap server
        Node(
            package='nav2_costmap_2d',
            executable='nav2_costmap_2d',
            parameters=[
                PathJoinSubstitution([
                    FindPackageShare('my_robot_config'),
                    'config',
                    'costmap.yaml'
                ]),
                {'use_sim_time': use_sim_time}
            ]
        )
    ])
```

### Example 2: Parameter Loading from YAML

Creating a parameter file (`config/my_params.yaml`):

```yaml
/**:  # Applies to all nodes
  ros__parameters:
    use_sim_time: false
    frequency: 1.0

my_talker_node:
  ros__parameters:
    message: "Hello from talker"
    count_threshold: 10

my_listener_node:
  ros__parameters:
    output: "console"
```

Loading parameters in a launch file:

```python
from launch import LaunchDescription
from launch_ros.actions import Node
from launch.substitutions import PathJoinSubstitution
from launch_ros.substitutions import FindPackageShare

def generate_launch_description():
    return LaunchDescription([
        Node(
            package='demo_nodes_py',
            executable='talker',
            name='my_talker_node',
            parameters=[
                PathJoinSubstitution([
                    FindPackageShare('my_robot_package'),
                    'config',
                    'my_params.yaml'
                ])
            ]
        ),
        
        Node(
            package='demo_nodes_py',
            executable='listener',
            name='my_listener_node',
            parameters=[
                PathJoinSubstitution([
                    FindPackageShare('my_robot_package'),
                    'config',
                    'my_params.yaml'
                ])
            ]
        )
    ])
```

## Summary

In this chapter, we explored ROS 2 launch files and parameters:

- Launch files provide a way to orchestrate multiple nodes with specific configurations
- Parameters allow dynamic configuration of node behavior
- Launch files are written in Python and offer programmability
- Complex launch scenarios can include conditions, remappings, and argument passing
- Parameters can be loaded from YAML files for better organization

Launch files and parameters are essential for managing complex robotic systems with multiple interacting components.

## Exercises

### Logical Exercise
Explain why ROS 2 uses Python-based launch files instead of XML files like ROS 1. What advantages does this approach provide?

### Conceptual Exercise
Compare the parameter management in ROS 2 with environment variables and configuration files in other systems. What are the benefits and drawbacks of the ROS 2 approach?

### Implementation Exercise
1. Create a launch file that starts three nodes: a publisher, a subscriber, and a service server
2. Use launch arguments to control the publishing frequency and service response delay
3. Include parameter files that configure each node's specific settings
4. Add conditional logic to selectively start additional debugging nodes
5. Test your launch file with different argument values and verify the behavior
6. Create a second launch file that includes the first one using the IncludeLaunchDescription action