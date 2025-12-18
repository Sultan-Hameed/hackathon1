---
title: Chapter 6 - Gazebo Simulation
description: Creating and using simulation environments with Gazebo for robotics development
learningObjectives:
  - Understand the Gazebo simulation environment and its components
  - Create and configure robot models for simulation
  - Implement sensors and actuators in Gazebo
  - Connect Gazebo with ROS 2 for realistic simulation
prerequisites:
  - Understanding of ROS 2 fundamentals
  - Basic knowledge of physics and kinematics
  - Familiarity with 3D modeling concepts
keywords:
  - Gazebo
  - Simulation
  - Robot models
  - Sensors
  - Physics
sidebar_position: 8
---

# Chapter 6: Gazebo Simulation

This chapter introduces Gazebo, a powerful 3D simulation environment for robotics. Gazebo provides realistic physics simulation, high-quality graphics, and convenient programmatic interfaces, making it ideal for testing robotic algorithms before deploying them on physical robots.

## Learning Objectives

After completing this chapter, you will be able to:
- Describe the key components and architecture of Gazebo
- Create and configure robot models for simulation in Gazebo
- Implement various sensors and actuators in simulated environments
- Connect Gazebo with ROS 2 for seamless simulation workflows

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 fundamentals from Module 1
- Basic knowledge of physics and kinematics
- Familiarity with 3D modeling concepts

## Core Concepts

### Gazebo Overview

Gazebo is a standalone 3D simulation environment that provides realistic physics simulation, high-quality graphics, and convenient programmatic interfaces. It is widely used in the robotics community for testing algorithms, training robots, and performing regression testing using realistic scenarios.

Key features of Gazebo include:
- Multiple physics engines (ODE, Bullet, Simbody, DART)
- High-performance graphics rendering
- Flexible plugin system
- Built-in support for various robot sensors
- Realistic environment models

### Robot Modeling in Gazebo

To simulate a robot in Gazebo, you need to create a robot model that includes the physical properties of the robot. This is typically done using URDF (Unified Robot Description Format) or SDF (Simulation Description Format).

URDF is an XML format that describes the robot's structure, including:
- Links: Rigid bodies with physical properties
- Joints: Connections between links with kinematic relationships
- Visual: How the robot appears in the simulation
- Collision: Physical boundaries for collision detection
- Inertial: Mass, center of mass, and inertia properties

### Sensors and Actuators

Gazebo provides realistic simulation of various sensors and actuators. Commonly simulated sensors include:
- Camera sensors (monocular, stereo, RGB-D)
- LIDAR sensors (2D and 3D)
- IMU sensors
- Force/Torque sensors
- GPS sensors

Actuators in Gazebo are typically controlled through ROS 2 interfaces, allowing for realistic simulation of motor behavior.

## Implementation

### Creating a Simple Robot Model

Here's an example of a simple robot model in URDF format:

```xml
<?xml version="1.0"?>
<robot name="simple_robot" xmlns:xacro="http://www.ros.org/wiki/xacro">
  <!-- Base link -->
  <link name="base_link">
    <visual>
      <geometry>
        <box size="0.5 0.5 0.2"/>
      </geometry>
      <material name="blue">
        <color rgba="0 0 1 1"/>
      </material>
    </visual>
    <collision>
      <geometry>
        <box size="0.5 0.5 0.2"/>
      </geometry>
    </collision>
    <inertial>
      <mass value="1.0"/>
      <inertia ixx="0.1" ixy="0" ixz="0" iyy="0.1" iyz="0" izz="0.1"/>
    </inertial>
  </link>

  <!-- Camera sensor -->
  <link name="camera_link">
    <visual>
      <geometry>
        <box size="0.05 0.05 0.05"/>
      </geometry>
    </visual>
    <collision>
      <geometry>
        <box size="0.05 0.05 0.05"/>
      </geometry>
    </collision>
    <inertial>
      <mass value="0.1"/>
      <inertia ixx="0.001" ixy="0" ixz="0" iyy="0.001" iyz="0" izz="0.001"/>
    </inertial>
  </link>

  <!-- Joint connecting camera to base -->
  <joint name="camera_joint" type="fixed">
    <parent link="base_link"/>
    <child link="camera_link"/>
    <origin xyz="0.2 0 0.1" rpy="0 0 0"/>
  </joint>

  <!-- Gazebo plugins for ROS control -->
  <gazebo reference="base_link">
    <material>Gazebo/Blue</material>
  </gazebo>

  <gazebo reference="camera_link">
    <sensor type="camera" name="camera1">
      <update_rate>30.0</update_rate>
      <camera name="head">
        <horizontal_fov>1.3962634</horizontal_fov>
        <image>
          <width>800</width>
          <height>600</height>
          <format>R8G8B8</format>
        </image>
        <clip>
          <near>0.02</near>
          <far>300</far>
        </clip>
      </camera>
      <plugin name="camera_controller" filename="libgazebo_ros_camera.so">
        <frame_name>camera_link</frame_name>
      </plugin>
    </sensor>
  </gazebo>
</robot>
```

### Connecting Gazebo with ROS 2

To connect Gazebo with ROS 2, you typically use the `gazebo_ros_pkgs`. Here's an example launch file that starts Gazebo with a robot:

```python
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument, IncludeLaunchDescription
from launch.launch_description_sources import PythonLaunchDescriptionSource
from launch.substitutions import LaunchConfiguration, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.substitutions import FindPackageShare

def generate_launch_description():
    # Declare launch arguments
    model = LaunchConfiguration('model')
    world = LaunchConfiguration('world')
    
    return LaunchDescription([
        DeclareLaunchArgument(
            'model',
            default_value='simple_robot',
            description='Robot model name'
        ),
        
        DeclareLaunchArgument(
            'world',
            default_value='empty.sdf',
            description='World file to load'
        ),
        
        # Start Gazebo with the specified world
        IncludeLaunchDescription(
            PythonLaunchDescriptionSource([
                PathJoinSubstitution([
                    FindPackageShare('gazebo_ros'),
                    'launch',
                    'gazebo.launch.py'
                ])
            ]),
            launch_arguments={
                'world': PathJoinSubstitution([
                    FindPackageShare('my_robot_gazebo'),
                    'worlds',
                    world
                ])
            }.items()
        ),
        
        # Spawn the robot in Gazebo
        Node(
            package='gazebo_ros',
            executable='spawn_entity.py',
            arguments=[
                '-topic', 'robot_description',
                '-entity', model,
                '-x', '0', '-y', '0', '-z', '0.5'
            ],
            output='screen'
        )
    ])
```

## Examples

### Example 1: Differential Drive Robot in Gazebo

Let's create a differential drive robot model with two wheels:

```xml
<?xml version="1.0"?>
<robot name="diff_drive_robot">
  <!-- Base link -->
  <link name="chassis">
    <visual>
      <geometry>
        <box size="0.4 0.3 0.15"/>
      </geometry>
      <material name="green">
        <color rgba="0 1 0 1"/>
      </material>
    </visual>
    <collision>
      <geometry>
        <box size="0.4 0.3 0.15"/>
      </geometry>
    </collision>
    <inertial>
      <mass value="2.0"/>
      <inertia ixx="0.1" ixy="0" ixz="0" iyy="0.1" iyz="0" izz="0.1"/>
    </inertial>
  </link>

  <!-- Left wheel -->
  <link name="left_wheel">
    <visual>
      <geometry>
        <cylinder radius="0.05" length="0.04"/>
      </geometry>
    </visual>
    <collision>
      <geometry>
        <cylinder radius="0.05" length="0.04"/>
      </geometry>
    </collision>
    <inertial>
      <mass value="0.2"/>
      <inertia ixx="0.001" ixy="0" ixz="0" iyy="0.001" iyz="0" izz="0.001"/>
    </inertial>
  </link>

  <!-- Right wheel -->
  <link name="right_wheel">
    <visual>
      <geometry>
        <cylinder radius="0.05" length="0.04"/>
      </geometry>
    </visual>
    <collision>
      <geometry>
        <cylinder radius="0.05" length="0.04"/>
      </geometry>
    </collision>
    <inertial>
      <mass value="0.2"/>
      <inertia ixx="0.001" ixy="0" ixz="0" iyy="0.001" iyz="0" izz="0.001"/>
    </inertial>
  </link>

  <!-- Joints -->
  <joint name="left_wheel_joint" type="continuous">
    <parent link="chassis"/>
    <child link="left_wheel"/>
    <origin xyz="0 0.175 -0.05" rpy="-1.5708 0 0"/>
    <axis xyz="0 0 1"/>
  </joint>

  <joint name="right_wheel_joint" type="continuous">
    <parent link="chassis"/>
    <child link="right_wheel"/>
    <origin xyz="0 -0.175 -0.05" rpy="-1.5708 0 0"/>
    <axis xyz="0 0 1"/>
  </joint>

  <!-- Gazebo plugins for ROS control -->
  <gazebo>
    <plugin name="diff_drive" filename="libgazebo_ros_diff_drive.so">
      <left_joint>left_wheel_joint</left_joint>
      <right_joint>right_wheel_joint</right_joint>
      <wheel_separation>0.35</wheel_separation>
      <wheel_diameter>0.1</wheel_diameter>
      <command_topic>cmd_vel</command_topic>
      <odometry_topic>odom</odometry_topic>
      <odometry_frame>odom</odometry_frame>
      <robot_base_frame>chassis</robot_base_frame>
    </plugin>
  </gazebo>
</robot>
```

### Example 2: LIDAR Sensor Integration

Adding a LIDAR sensor to the robot model:

```xml
<!-- LIDAR link -->
<link name="lidar_link">
  <visual>
    <geometry>
      <cylinder radius="0.05" length="0.04"/>
    </geometry>
  </visual>
  <collision>
    <geometry>
      <cylinder radius="0.05" length="0.04"/>
    </geometry>
  </collision>
  <inertial>
    <mass value="0.1"/>
    <inertia ixx="0.0001" ixy="0" ixz="0" iyy="0.0001" iyz="0" izz="0.0001"/>
  </inertial>
</link>

<!-- Joint connecting LIDAR to chassis -->
<joint name="lidar_joint" type="fixed">
  <parent link="chassis"/>
  <child link="lidar_link"/>
  <origin xyz="0.1 0 0.1" rpy="0 0 0"/>
</joint>

<!-- Gazebo plugin for LIDAR -->
<gazebo reference="lidar_link">
  <sensor type="ray" name="lidar_sensor">
    <pose>0 0 0 0 0 0</pose>
    <visualize>false</visualize>
    <update_rate>10</update_rate>
    <ray>
      <scan>
        <horizontal>
          <samples>720</samples>
          <resolution>1</resolution>
          <min_angle>-1.570796</min_angle>
          <max_angle>1.570796</max_angle>
        </horizontal>
      </scan>
      <range>
        <min>0.10</min>
        <max>30.0</max>
        <resolution>0.01</resolution>
      </range>
    </ray>
    <plugin name="lidar_controller" filename="libgazebo_ros_ray_sensor.so">
      <ros>
        <namespace>lidar</namespace>
        <remapping>~/out:=scan</remapping>
      </ros>
      <output_type>sensor_msgs/LaserScan</output_type>
    </plugin>
  </sensor>
</gazebo>
```

## Summary

In this chapter, we explored Gazebo simulation for robotics:

- Gazebo provides realistic physics simulation, high-quality graphics, and convenient programmatic interfaces
- Robot models in Gazebo are typically defined using URDF or SDF
- Gazebo can simulate a wide variety of sensors and actuators
- Integration with ROS 2 enables seamless simulation workflows

Gazebo is an invaluable tool for robotics development, allowing you to test algorithms and validate designs in a safe, repeatable environment before deploying on physical robots.

## Exercises

### Logical Exercise
Explain the advantages and limitations of using simulation for robotics development compared to testing on physical robots. When would you choose one over the other?

### Conceptual Exercise
Compare Gazebo with other simulation environments you might know (e.g., Unity, Webots, PyBullet). What are the unique aspects of each and when would you choose one for a specific application?

### Implementation Exercise
1. Create a ROS 2 package named "gazebo_examples"
2. Create a URDF model for a simple robot with a chassis, two wheels, and a camera
3. Create a launch file to spawn your robot in Gazebo
4. Implement a ROS 2 node that controls the robot's movement via velocity commands
5. Create another node that processes the camera data to detect colored objects
6. Test your complete system in simulation
7. Document any differences between simulated and expected behavior