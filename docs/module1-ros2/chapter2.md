---
title: Chapter 2 - ROS 2 Architecture and Nodes
description: Understanding ROS 2 architecture and how to create and manage nodes
learningObjectives:
  - Explain the structure and purpose of ROS 2 nodes
  - Create ROS 2 nodes in Python and C++
  - Understand the lifecycle of a ROS 2 node
  - Implement node parameters and callbacks
prerequisites:
  - Understanding of ROS 2 fundamental concepts
  - Basic programming experience in Python or C++
  - Familiarity with Chapter 1 content
keywords:
  - ROS 2
  - Node
  - Architecture
  - Lifecycle
  - Callbacks
sidebar_position: 3
---

# Chapter 2: ROS 2 Architecture and Nodes

This chapter delves into the core architectural component of ROS 2: nodes. Nodes are the fundamental building blocks that perform computation within a ROS 2 system. Understanding how to create and manage nodes is crucial for developing robotic applications.

## Learning Objectives

After completing this chapter, you will be able to:
- Define and describe the purpose of ROS 2 nodes
- Create nodes in both Python and C++
- Understand the node lifecycle and management
- Implement node parameters and callback functions

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 fundamental concepts from Chapter 1
- Basic programming experience in Python or C++
- Familiarity with the concept of processes and threads

## Core Concepts

### What is a Node?

A node is a process that performs computation. In ROS 2, nodes are the basic unit of organization for a robot application. Multiple nodes are usually combined in a system to perform more complex tasks, with each node handling specific functions such as sensor processing, actuator control, or decision making.

### Node Characteristics

ROS 2 nodes have the following characteristics:
- They are the fundamental execution units in ROS 2
- Each node runs in its own process
- Nodes communicate with each other using topics, services, and actions
- Nodes can contain multiple publishers, subscribers, services, and actions
- Nodes have unique names within the system

### Node Lifecycle

ROS 2 introduces a lifecycle concept that allows nodes to transition between different states in a controlled manner:

1. **Unconfigured**: Initial state of the node
2. **Inactive**: Node is configured but not active
3. **Active**: Node is running and performing computation
4. **Finalized**: Node is shutting down

This lifecycle management provides better control over resource usage and system startup sequences.

## Implementation

Let's look at how to create a ROS 2 node in Python with lifecycle management:

```python
import rclpy
from rclpy.lifecycle import LifecycleNode, LifecycleState, TransitionCallbackReturn
from rclpy.lifecycle import OnShutdown
from rclpy.qos import QoSProfile

class LifecyclePublisher(LifecycleNode):
    def __init__(self):
        super().__init__('lifecycle_publisher')
        self.timer = None
        self.i = 0

    def on_configure(self, state: LifecycleState) -> TransitionCallbackReturn:
        self.get_logger().info(f'{self.get_name()} is in "configuring" state')
        self.pub = self.create_publisher(String, 'lifecycle_chatter', QoSProfile(depth=10))
        return TransitionCallbackReturn.SUCCESS

    def on_activate(self, state: LifecycleState) -> TransitionCallbackReturn:
        self.get_logger().info(f'{self.get_name()} is in "activating" state')
        self.timer = self.create_timer(1.0, self.timer_callback)
        return super().on_activate(state)
    
    def timer_callback(self):
        msg = String()
        msg.data = f'Hello World: {self.i}'
        self.i += 1
        self.get_logger().info(f'Publishing: "{msg.data}"')
        self.pub.publish(msg)

def main(args=None):
    rclpy.init(args=args)
    node = LifecyclePublisher()
    
    # Activate the node
    node.trigger_configure()
    node.trigger_activate()
    
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.trigger_shutdown()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

This example demonstrates a lifecycle node that transitions through different states and manages its own publishing loop.

### Creating a Node with Parameters

Nodes often need to be configurable. ROS 2 provides a parameter system for this purpose:

```python
import rclpy
from rclpy.node import Node

class ParameterNode(Node):
    def __init__(self):
        super().__init__('parameter_node')
        
        # Declare parameters with default values
        self.declare_parameter('frequency', 1.0)
        self.declare_parameter('topic_name', 'default_topic')
        
        # Access parameter values
        self.frequency = self.get_parameter('frequency').value
        self.topic_name = self.get_parameter('topic_name').value
        
        self.get_logger().info(f'Started with frequency: {self.frequency}')
        self.get_logger().info(f'Started with topic: {self.topic_name}')
        
        # Create timer with frequency parameter
        self.timer = self.create_timer(1.0 / self.frequency, self.timer_callback)

    def timer_callback(self):
        self.get_logger().info(f'Publishing message to {self.topic_name}')

def main(args=None):
    rclpy.init(args=args)
    node = ParameterNode()
    
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

## Examples

### Example 1: Publisher and Subscriber Nodes

Let's look at a complete example of two nodes communicating:

**Publisher Node:**

```python
import rclpy
from rclpy.node import Node
from std_msgs.msg import String

class Talker(Node):
    def __init__(self):
        super().__init__('talker')
        self.publisher = self.create_publisher(String, 'chatter', 10)
        timer_period = 0.5  # seconds
        self.timer = self.create_timer(timer_period, self.timer_callback)
        self.i = 0

    def timer_callback(self):
        msg = String()
        msg.data = f'Hello World: {self.i}'
        self.publisher.publish(msg)
        self.get_logger().info(f'Publishing: "{msg.data}"')
        self.i += 1

def main(args=None):
    rclpy.init(args=args)
    talker = Talker()
    rclpy.spin(talker)
    talker.destroy_node()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

**Subscriber Node:**

```python
import rclpy
from rclpy.node import Node
from std_msgs.msg import String

class Listener(Node):
    def __init__(self):
        super().__init__('listener')
        self.subscription = self.create_subscription(
            String,
            'chatter',
            self.listener_callback,
            10)
        self.subscription  # prevent unused variable warning

    def listener_callback(self, msg):
        self.get_logger().info(f'I heard: "{msg.data}"')

def main(args=None):
    rclpy.init(args=args)
    listener = Listener()
    rclpy.spin(listener)
    listener.destroy_node()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

### Example 2: Node Composition

In some cases, it's beneficial to combine multiple nodes into a single process:

```python
import rclpy
from rclpy.node import Node
from rclpy.executors import MultiThreadedExecutor
from std_msgs.msg import String

class ComposedNode(Node):
    def __init__(self):
        super().__init__('composed_node')
        
        # Create publisher and subscriber in the same node
        self.publisher = self.create_publisher(String, 'composed_chatter', 10)
        self.subscription = self.create_subscription(
            String,
            'composed_input',
            self.subscriber_callback,
            10)
        
        timer_period = 0.5
        self.timer = self.create_timer(timer_period, self.publisher_callback)
        self.i = 0

    def publisher_callback(self):
        msg = String()
        msg.data = f'Composed message: {self.i}'
        self.publisher.publish(msg)
        self.get_logger().info(f'Composed publishing: "{msg.data}"')
        self.i += 1

    def subscriber_callback(self, msg):
        self.get_logger().info(f'Composed node received: "{msg.data}"')

def main(args=None):
    rclpy.init(args=args)
    node = ComposedNode()
    
    executor = MultiThreadedExecutor()
    executor.add_node(node)
    
    try:
        executor.spin()
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

## Summary

In this chapter, we explored the architecture of ROS 2 nodes:

- Nodes are the fundamental computational units in ROS 2
- Each node runs in its own process and can contain multiple communication interfaces
- Nodes can have lifecycle management for better resource control
- Nodes can have parameters for configuration
- Multiple nodes can be composed into a single process when needed

Understanding nodes is essential as they form the foundation for all ROS 2 applications. In the next chapter, we will explore the communication patterns between nodes.

## Exercises

### Logical Exercise
Explain the advantages and disadvantages of using lifecycle nodes versus regular nodes. In what scenarios would you choose one over the other?

### Conceptual Exercise
Compare and contrast node composition (multiple nodes in one process) versus multiple standalone nodes. What are the trade-offs in terms of performance, fault tolerance, and resource management?

### Implementation Exercise
1. Create a ROS 2 package named "node_examples"
2. Implement a node that publishes data with a configurable frequency parameter
3. Create another node that subscribes to this data and logs it to a file
4. Create a launch file that starts both nodes together
5. Test that your parameter correctly controls the publishing frequency
6. Verify that the subscriber node correctly logs the data to a file