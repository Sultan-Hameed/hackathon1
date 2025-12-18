---
title: Chapter 3 - Topics, Services, and Actions
description: "Understanding ROS 2 communication patterns: topics, services, and actions"
learningObjectives:
  - Differentiate between topics, services, and actions
  - Implement publishers and subscribers for topic-based communication
  - Create and use services for request/response communication
  - Design actions for long-running tasks with feedback
prerequisites:
  - Understanding of ROS 2 nodes and architecture
  - Basic programming experience in Python or C++
  - Familiarity with Chapter 1 and 2 content
keywords:
  - ROS 2
  - Communication
  - Topics
  - Services
  - Actions
sidebar_position: 4
---

# Chapter 3: Topics, Services, and Actions

This chapter explores the three main communication patterns in ROS 2: topics, services, and actions. These communication mechanisms enable nodes to exchange information and coordinate activities in a distributed robotic system.

## Learning Objectives

After completing this chapter, you will be able to:
- Distinguish between the three communication patterns in ROS 2
- Implement publishers and subscribers for topic-based communication
- Create and use services for request/response communication
- Design actions for long-running tasks with feedback and cancellation

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 nodes and architecture from Chapter 2
- Basic programming experience in Python or C++
- Familiarity with message types and communication concepts

## Core Concepts

### Communication Patterns Overview

ROS 2 provides three primary communication patterns:

1. **Topics (Publish/Subscribe)**: Used for streaming data between nodes. Communication is asynchronous and loosely coupled. Multiple publishers and subscribers can be connected to the same topic.

2. **Services (Request/Response)**: Used for remote procedure calls. Communication is synchronous with a client sending a request and expecting a response.

3. **Actions (Goal/Feedback/Result)**: Used for long-running tasks that may provide feedback during execution and eventually return a result. Actions can be canceled during execution.

### Topics

Topics are named buses over which nodes exchange messages. The communication is loosely coupled: a publisher pushes data to a topic, and subscribers receive data from a topic. This is a one-to-many relationship where one publisher can have many subscribers, or one subscriber can listen to data from multiple publishers.

### Services

Services provide a request/reply communication pattern. A service client sends a request to a service server, which processes the request and returns a response. This is a synchronous communication pattern.

### Actions

Actions are used for long-running tasks that might take a significant amount of time to complete. They provide feedback during execution and can be canceled. Actions are appropriate for tasks such as navigation, manipulator control, or data processing.

## Implementation

### Topic Implementation

Here's an example of publisher and subscriber implementation using topics:

**Publisher:**

```python
import rclpy
from rclpy.node import Node
from std_msgs.msg import String

class Talker(Node):
    def __init__(self):
        super().__init__('talker')
        self.publisher_ = self.create_publisher(String, 'topic', 10)
        timer_period = 0.5  # seconds
        self.timer = self.create_timer(timer_period, self.timer_callback)
        self.i = 0

    def timer_callback(self):
        msg = String()
        msg.data = f'Hello World: {self.i}'
        self.publisher_.publish(msg)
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

**Subscriber:**

```python
import rclpy
from rclpy.node import Node
from std_msgs.msg import String

class Listener(Node):
    def __init__(self):
        super().__init__('listener')
        self.subscription = self.create_subscription(
            String,
            'topic',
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

### Service Implementation

Here's an example of client and server implementation using services:

**Service Server:**

```python
from example_interfaces.srv import AddTwoInts
import rclpy
from rclpy.node import Node

class MinimalService(Node):
    def __init__(self):
        super().__init__('minimal_service')
        self.srv = self.create_service(AddTwoInts, 'add_two_ints', self.add_two_ints_callback)

    def add_two_ints_callback(self, request, response):
        response.sum = request.a + request.b
        self.get_logger().info(f'Returning {response.sum}')
        return response

def main(args=None):
    rclpy.init(args=args)
    minimal_service = MinimalService()
    rclpy.spin(minimal_service)
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

**Service Client:**

```python
import sys
from example_interfaces.srv import AddTwoInts
import rclpy
from rclpy.node import Node

class MinimalClientAsync(Node):
    def __init__(self):
        super().__init__('minimal_client_async')
        self.cli = self.create_client(AddTwoInts, 'add_two_ints')
        while not self.cli.wait_for_service(timeout_sec=1.0):
            self.get_logger().info('Service not available, waiting again...')
        self.req = AddTwoInts.Request()

    def send_request(self, a, b):
        self.req.a = a
        self.req.b = b
        self.future = self.cli.call_async(self.req)
        rclpy.spin_until_future_complete(self, self.future)
        return self.future.result()

def main(args=None):
    rclpy.init(args=args)
    minimal_client = MinimalClientAsync()
    response = minimal_client.send_request(int(sys.argv[1]), int(sys.argv[2]))
    minimal_client.get_logger().info(
        f'Result of add_two_ints: for {sys.argv[1]} + {sys.argv[2]} = {response.sum}')
    minimal_client.destroy_node()
    rclpy.shutdown()

if __name__ == '__main__':
    main()
```

### Action Implementation

Here's an example of action server and client:

**Action Server:**

```python
import time
from rclpy.action import ActionServer, CancelResponse, GoalResponse
from rclpy.callback_groups import ReentrantCallbackGroup
from rclpy.executors import MultiThreadedExecutor
from rclpy.node import Node

from custom_action_interfaces.action import Fibonacci


class FibonacciActionServer(Node):

    def __init__(self):
        super().__init__('fibonacci_action_server')
        self._action_server = ActionServer(
            self,
            Fibonacci,
            'fibonacci',
            execute_callback=self.execute_callback,
            callback_group=ReentrantCallbackGroup(),
            goal_callback=self.goal_callback,
            cancel_callback=self.cancel_callback)

    def destroy_node(self):
        self._action_server.destroy()
        super().destroy_node()

    def goal_callback(self, goal_request):
        self.get_logger().info('Received goal request')
        return GoalResponse.ACCEPT

    def cancel_callback(self, goal_handle):
        self.get_logger().info('Received cancel request')
        return CancelResponse.ACCEPT

    async def execute_callback(self, goal_handle):
        self.get_logger().info('Executing goal...')

        feedback_msg = Fibonacci.Feedback()
        feedback_msg.sequence = [0, 1]

        for i in range(1, goal_handle.request.order):
            if goal_handle.is_cancel_requested:
                goal_handle.canceled()
                self.get_logger().info('Goal canceled')
                return Fibonacci.Result()

            feedback_msg.sequence.append(
                feedback_msg.sequence[i] + feedback_msg.sequence[i-1])
            
            self.get_logger().info(f'Publishing feedback: {feedback_msg.sequence}')
            goal_handle.publish_feedback(feedback_msg)
            
            time.sleep(1)

        goal_handle.succeed()
        result = Fibonacci.Result()
        result.sequence = feedback_msg.sequence
        self.get_logger().info(f'Returning result: {result.sequence}')

        return result
```

**Action Client:**

```python
import time

from rclpy.action import ActionClient
from rclpy.node import Node

from custom_action_interfaces.action import Fibonacci


class FibonacciActionClient(Node):

    def __init__(self):
        super().__init__('fibonacci_action_client')
        self._action_client = ActionClient(
            self,
            Fibonacci,
            'fibonacci')

    def send_goal(self, order):
        goal_msg = Fibonacci.Goal()
        goal_msg.order = order

        self._action_client.wait_for_server()

        self._send_goal_future = self._action_client.send_goal_async(
            goal_msg,
            feedback_callback=self.feedback_callback)

        self._send_goal_future.add_done_callback(self.goal_response_callback)

    def goal_response_callback(self, future):
        goal_handle = future.result()
        if not goal_handle.accepted:
            self.get_logger().info('Goal rejected')
            return

        self.get_logger().info('Goal accepted')

        self._get_result_future = goal_handle.get_result_async()
        self._get_result_future.add_done_callback(self.get_result_callback)

    def feedback_callback(self, feedback_msg):
        feedback = feedback_msg.feedback
        self.get_logger().info(f'Received feedback: {feedback.sequence}')

    def get_result_callback(self, future):
        result = future.result().result
        self.get_logger().info(f'Result: {result.sequence}')
        rclpy.shutdown()
```

## Examples

### Example 1: Topic vs Service vs Action Decision Tree

When choosing between communication patterns, consider these questions:

**Use topics when:**
- You need to stream data continuously
- Multiple nodes need to receive the same data
- The data doesn't require a response
- You have a loose coupling requirement

**Use services when:**
- You need a request/response pattern
- The operation is relatively quick
- You need a synchronous response
- It's a one-time query or command

**Use actions when:**
- The operation will take a long time
- You need feedback during execution
- You need the ability to cancel the operation
- The operation has a clear goal and result

### Example 2: Real-world Scenarios

**Navigation Scenario:**
- Use topics to stream sensor data (e.g., laser scan, camera images)
- Use services to request the robot's current position
- Use actions to send navigation goals that may take time to complete

**Manipulator Control Scenario:**
- Use topics to stream joint states
- Use services to request calibration
- Use actions to control complex movements with feedback

## Summary

In this chapter, we explored the three main communication patterns in ROS 2:

- **Topics** provide asynchronous, one-to-many communication for streaming data
- **Services** provide synchronous request/response communication for quick operations
- **Actions** provide feedback-capable communication for long-running tasks

These patterns form the backbone of ROS 2 communication and are essential for creating distributed robotic systems.

## Exercises

### Logical Exercise
Explain when you would use each communication pattern in a robot navigation system. Give specific examples of what each pattern would be used for in the context of navigation.

### Conceptual Exercise
Compare the error handling mechanisms in the three communication patterns. How does error handling differ between topics, services, and actions?

### Implementation Exercise
1. Create a ROS 2 package called "communication_examples"
2. Implement a publisher that sends sensor data at 10Hz (using topics)
3. Create a service that converts units (e.g., meters to feet)
4. Implement an action that moves the robot in a square pattern (with feedback and cancellation capability)
5. Create a launch file that starts all three nodes together
6. Test all three communication patterns and verify they work correctly