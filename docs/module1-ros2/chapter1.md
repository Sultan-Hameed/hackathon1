---
title: Chapter 1 - Introduction to ROS 2 Concepts
description: Understanding the core principles of the Robot Operating System (ROS 2)
learningObjectives:
  - Understand the fundamental concepts of ROS 2
  - Identify the key differences between ROS 1 and ROS 2
  - Recognize the main components of the ROS 2 ecosystem
prerequisites:
  - Basic programming experience in Python or C++
  - Fundamental understanding of robotics concepts
  - Familiarity with distributed systems concepts
keywords:
  - ROS 2
  - Robot Operating System
  - Middleware
  - Nodes
  - Communication
sidebar_position: 2
---

# Chapter 1: Introduction to ROS 2 Concepts

This chapter introduces you to the fundamental concepts of ROS 2, the Robot Operating System version 2. ROS 2 is a flexible framework for writing robot software that provides a collection of tools, libraries, and conventions to simplify the development of complex robotic systems.

## Learning Objectives

After completing this chapter, you will be able to:
- Define ROS 2 and explain its role in robotics
- Differentiate between ROS 1 and ROS 2
- Identify the key components of the ROS 2 architecture
- Understand the purpose of DDS in ROS 2

## Prerequisites

Before reading this chapter, you should have:
- Basic programming experience in Python or C++
- Fundamental understanding of robotics concepts
- Familiarity with distributed systems concepts

## Core Concepts

### What is ROS 2?

The Robot Operating System 2 (ROS 2) is not an operating system but rather a middleware framework that provides services designed for a heterogeneous computer cluster. It includes hardware abstraction, device drivers, libraries, visualizers, message-passing, package management, and more.

ROS 2 is the next generation of the Robot Operating System, designed to address the limitations of ROS 1 and provide a more robust, secure, and scalable platform for robotics development.

### Key Differences from ROS 1

ROS 2 addresses several limitations of ROS 1:

1. **Real-time support**: ROS 2 can support real-time code, which was not possible in ROS 1
2. **Multi-robot systems**: Better support for systems with multiple robots
3. **Distributed system architecture**: No single point of failure (no master)
4. **Security**: Built-in security features
5. **Cross-platform support**: Better support for Windows, macOS, and various Linux distributions

### ROS 2 Architecture Components

The ROS 2 architecture consists of several key components:

#### Nodes
A node is a process that performs computation. Nodes are the fundamental building blocks of a ROS 2 application. Multiple nodes are usually combined in a system to perform more complex tasks.

#### DDS (Data Distribution Service)
ROS 2 uses DDS as its middleware. DDS is a specification that defines a standardized, open architecture for data-centric systems. Different implementations of DDS can be used with ROS 2, such as Fast DDS, Cyclone DDS, and RTI Connext.

#### Packages
A package is the basic unit of organization for ROS 2 code. It contains libraries, executables, scripts, or other artifacts. It provides a way to organize and distribute ROS 2 software.

#### Topics and Messages
Topics are named buses over which nodes exchange messages. Messages are data published over topics. The communication is loosely coupled: a publisher pushes data to a topic, and subscribers receive data from a topic.

#### Services and Actions
Services provide a request/reply communication pattern. Actions are used for long-running tasks that may send feedback and can be canceled.

## Implementation

Let's look at a simple example of how to create a ROS 2 node in Python:

```python
import rclpy
from rclpy.node import Node

class MinimalPublisher(Node):
    def __init__(self):
        super().__init__('minimal_publisher')
        self.publisher_ = self.create_publisher(String, 'topic', 10)
        timer_period = 0.5  # seconds
        self.timer = self.create_timer(timer_period, self.timer_callback)
        self.i = 0

    def timer_callback(self):
        msg = String()
        msg.data = 'Hello World: %d' % self.i
        self.publisher_.publish(msg)
        self.get_logger().info('Publishing: "%s"' % msg.data)
        self.i += 1

def main(args=None):
    rclpy.init(args=args)
    minimal_publisher = MinimalPublisher()
    rclpy.spin(minimal_publisher)
    minimal_publisher.destroy_node()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

This example demonstrates the basic structure of a ROS 2 publisher node that publishes a string message to a topic at regular intervals.

## Examples

### Example 1: Understanding Nodes and Topics

In a typical robotic system, you might have multiple nodes communicating through topics:

- A sensor node that publishes sensor data
- A perception node that processes sensor data
- A planning node that creates movement plans
- A controller node that executes commands

Each node subscribes to the topics it needs and publishes to the topics that other nodes need.

### Example 2: Communication Patterns

ROS 2 supports three main communication patterns:

1. **Topics (Publish/Subscribe)**: Used for streaming data where multiple publishers and subscribers can be connected to the same topic.

2. **Services (Request/Response)**: Used for remote procedure calls where a client sends a request and expects a response.

3. **Actions (Goal/Feedback/Result)**: Used for long-running tasks that may provide feedback during execution and eventually return a result.

## Summary

In this chapter, we've explored the fundamental concepts of ROS 2:

- ROS 2 is a middleware framework for robotics development
- It addresses limitations of ROS 1 with real-time support, better multi-robot systems support, and improved security
- The main components include nodes, DDS, packages, topics/messages, and services/actions
- ROS 2 uses a decentralized architecture without a single point of failure

Understanding these concepts is crucial for working with ROS 2, as they form the foundation for all other ROS 2 features and capabilities.

## Exercises

### Logical Exercise
Explain why ROS 2 uses a decentralized architecture without a master node, compared to ROS 1. What are the advantages and disadvantages of this approach?

### Conceptual Exercise
Compare and contrast the three communication patterns in ROS 2 (Topics, Services, Actions). When would you use each pattern in a robotic application?

### Implementation Exercise
1. Install ROS 2 on your system following the official installation guide
2. Create a new ROS 2 package called "my_first_package"
3. Create a simple publisher node that publishes the current timestamp to a topic called "timestamp"
4. Create a subscriber node that listens to the "timestamp" topic and prints the received timestamps
5. Test that your publisher and subscriber can communicate properly

For this exercise, you will need to:
- Have ROS 2 installed (Humble Hawksbill or later recommended)
- Understand basic ROS 2 command line tools (ros2 pkg create, ros2 run, etc.)
- Be familiar with the structure of ROS 2 packages and nodes

Note: Complete installation instructions and setup can be found at the official ROS 2 documentation.