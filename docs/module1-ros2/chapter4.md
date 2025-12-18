---
title: Chapter 4 - ROS 2 Packages and Workspaces
description: Understanding ROS 2 packages and workspaces for organizing robotic software
learningObjectives:
  - Create and structure ROS 2 packages correctly
  - Understand the organization of a ROS 2 workspace
  - Implement proper dependency management in packages
  - Use build tools and package management effectively
prerequisites:
  - Understanding of ROS 2 fundamentals and communication patterns
  - Basic programming experience in Python or C++
  - Familiarity with command-line tools
keywords:
  - ROS 2
  - Package
  - Workspace
  - Dependencies
  - Build
sidebar_position: 5
---

# Chapter 4: ROS 2 Packages and Workspaces

This chapter explores the organization and management of ROS 2 software through packages and workspaces. These tools provide a structured approach to organizing, building, and distributing ROS 2 software, making it easier to maintain and share code.

## Learning Objectives

After completing this chapter, you will be able to:
- Create and structure ROS 2 packages following best practices
- Understand the organization and purpose of ROS 2 workspaces
- Implement proper dependency management within packages
- Use build tools and package management effectively

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 fundamentals and communication patterns
- Basic programming experience in Python or C++
- Familiarity with command-line tools

## Core Concepts

### ROS 2 Package

A package is the basic building block of ROS 2. It contains libraries, executables, scripts, or other artifacts. A package is the smallest unit of organization that can be individually built and distributed.

A ROS 2 package typically contains:
- **package.xml**: Manifest file containing package metadata, dependencies, and maintainers
- **CMakeLists.txt**: Build instructions for C++ packages (or setup.py for Python)
- Source code files (Python files, C++ source and header files)
- Launch files, configuration files, and resource files
- Documentation and test files

### ROS 2 Workspace

A workspace is a directory that contains one or more packages. It's the environment where you develop, build, and test your ROS 2 packages. The typical structure of a workspace includes:

- `src/`: Contains the source code of packages
- `build/`: Contains build artifacts (generated during compilation)
- `install/`: Contains installed packages (ready to run)
- `log/`: Contains log files from build and runtime

### Package Dependencies

Packages often depend on other packages to function correctly. Dependencies are specified in the package.xml file and categorized as:

- **build_depend**: Needed for building the package
- **exec_depend**: Needed for running the package
- **test_depend**: Needed for running tests
- **buildtool_depend**: Build tools needed to build the package

### Build System

ROS 2 uses colcon as its build system, which is designed for building multiple packages at once. It supports multiple build systems including CMake, Ament CMake, and setuptools (for Python).

## Implementation

### Creating a Package

To create a new ROS 2 package using the command line:

```bash
cd ~/ros2_workspace/src
ros2 pkg create --build-type ament_python my_robot_package
```

For a C++ package:

```bash
cd ~/ros2_workspace/src
ros2 pkg create --build-type ament_cmake my_robot_package_cpp
```

### Package.xml Example

Here's a complete example of a package.xml file:

```xml
<?xml version="1.0"?>
<?xml-model href="http://download.ros.org/schema/package_format3.xsd" schematypens="http://www.w3.org/2001/XMLSchema"?>
<package format="3">
  <name>my_robot_package</name>
  <version>0.0.0</version>
  <description>Package for my robot functionality</description>
  <maintainer email="user@example.com">User Name</maintainer>
  <license>Apache License 2.0</license>

  <depend>rclpy</depend>
  <depend>std_msgs</depend>
  <depend>sensor_msgs</depend>

  <exec_depend>ros2launch</exec_depend>

  <test_depend>ament_copyright</test_depend>
  <test_depend>ament_flake8</test_depend>
  <test_depend>ament_pep257</test_depend>
  <test_depend>python3-pytest</test_depend>

  <export>
    <build_type>ament_python</build_type>
  </export>
</package>
```

### CMakeLists.txt Example

For C++ packages, here's a basic CMakeLists.txt:

```cmake
cmake_minimum_required(VERSION 3.8)
project(my_robot_package_cpp)

if(CMAKE_COMPILER_IS_GNUCXX OR CMAKE_CXX_COMPILER_ID MATCHES "Clang")
  add_compile_options(-Wall -Wextra -Wpedantic)
endif()

# find dependencies
find_package(ament_cmake REQUIRED)
find_package(rclcpp REQUIRED)
find_package(std_msgs REQUIRED)

# Create an executable
add_executable(my_node src/my_node.cpp)
ament_target_dependencies(my_node rclcpp std_msgs)

# Install executables
install(TARGETS
  my_node
  DESTINATION lib/${PROJECT_NAME})

if(BUILD_TESTING)
  find_package(ament_lint_auto REQUIRED)
  ament_lint_auto_find_test_dependencies()
endif()

ament_package()
```

### Setup.py Example

For Python packages, here's a setup.py file:

```python
from setuptools import setup

package_name = 'my_robot_package'

setup(
    name=package_name,
    version='0.0.0',
    packages=[package_name],
    data_files=[
        ('share/ament_index/resource_index/packages',
            ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='Your Name',
    maintainer_email='your.email@example.com',
    description='Package for my robot functionality',
    license='Apache License 2.0',
    tests_require=['pytest'],
    entry_points={
        'console_scripts': [
            'my_node = my_robot_package.my_node:main',
        ],
    },
)
```

## Examples

### Example 1: Package Organization

A well-organized package might look like this:

```
my_robot_package/
├── CMakeLists.txt (or setup.py for Python)
├── package.xml
├── src/
│   ├── my_robot_package/
│   │   ├── __init__.py
│   │   └── my_node.py
├── launch/
│   └── my_launch_file.launch.py
├── config/
│   └── my_config.yaml
├── test/
│   └── test_my_node.py
├── docs/
│   └── README.md
└── resource/
    └── my_robot_package
```

### Example 2: Workspace Management

Here's how to set up and build a workspace:

```bash
# Create a new workspace
mkdir -p ~/my_robot_ws/src
cd ~/my_robot_ws

# Build all packages in the workspace
colcon build

# Source the workspace to use the packages
source install/setup.bash

# Run a node from one of the packages
ros2 run my_robot_package my_node
```

### Example 3: Adding Dependencies

To add dependencies to an existing package:

1. Add the dependency to package.xml
2. If it's a C++ package, update CMakeLists.txt with `find_package()`
3. If it's a Python package, ensure it's accessible to Python
4. Rebuild the package

## Summary

In this chapter, we explored ROS 2 packages and workspaces:

- Packages are the basic building blocks of ROS 2
- Workspaces provide an organized environment for development
- Dependencies must be properly declared in package.xml
- The build system (colcon) handles compilation and installation of packages

Understanding packages and workspaces is essential for developing maintainable and distributable ROS 2 applications.

## Exercises

### Logical Exercise
Explain why ROS 2 uses packages and workspaces instead of simpler file organization. What benefits do they provide for robotics development?

### Conceptual Exercise
Compare the package structure in ROS 2 with other software development frameworks you know (e.g., Python modules, C++ libraries). What are the unique aspects of the ROS 2 approach?

### Implementation Exercise
1. Create a new workspace named "my_robot_ws"
2. In the workspace, create a new ROS 2 package named "robot_controller"
3. Add dependencies on "rclpy", "std_msgs", and "geometry_msgs" to your package
4. Create a node that subscribes to a "cmd_vel" topic and publishes to a "motor_commands" topic
5. Create a launch file to start your node
6. Test that everything builds correctly with `colcon build`
7. Verify that your node runs and correctly transforms messages