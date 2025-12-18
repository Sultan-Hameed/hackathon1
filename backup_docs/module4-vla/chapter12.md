---
title: Chapter 12 - Action Planning and Execution
description: Coordinating physical actions based on multimodal inputs
learningObjectives:
  - Design action planning systems that respond to multimodal inputs
  - Implement behavior trees for complex action execution
  - Create robust action execution frameworks for robotics
  - Integrate action planning with vision-language understanding
prerequisites:
  - Understanding of ROS 2 fundamentals
  - Knowledge of vision-language models from Chapter 11
  - Basic understanding of behavior trees and task planning
keywords:
  - Action Planning
  - Behavior Trees
  - Task Execution
  - Multimodal Input Processing
  - ROS 2 Actions
sidebar_position: 14
---

# Chapter 12: Action Planning and Execution

This chapter focuses on planning and executing actions based on multimodal inputs from vision-language systems. Action planning bridges the gap between understanding human commands and performing physical tasks in the real world.

## Learning Objectives

After completing this chapter, you will be able to:
- Design action planning systems that respond to multimodal inputs
- Implement behavior trees for complex action execution
- Create robust action execution frameworks for robotics
- Integrate action planning with vision-language understanding systems

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 fundamentals from Module 1
- Knowledge of vision-language models from Chapter 11
- Basic understanding of behavior trees and task planning

## Core Concepts

### Action Planning in Multimodal Systems

Action planning in robotics involves translating high-level goals into specific sequences of low-level actions. In multimodal systems, the planning process needs to interpret information from multiple sources:

1. **Visual Input**: Information about the current state of the environment
2. **Language Input**: Commands, descriptions, or goals specified in natural language
3. **Sensory Input**: Data from other sensors (LiDAR, IMU, etc.)
4. **Knowledge Base**: Pre-stored information about objects, actions, and procedures

### Behavior Trees

Behavior Trees (BTs) are a popular approach for organizing complex robot behaviors. They provide a modular, reusable, and reactive way to define robot actions:

1. **Composites**: Nodes that control the flow of execution (sequences, selectors, parallel nodes)
2. **Decorators**: Nodes that modify the behavior of their child nodes (inverter, repeater, etc.)
3. **Leaves**: Terminal nodes that execute specific actions

### Action Execution Frameworks

Robust action execution requires frameworks that handle:
- **State Management**: Keeping track of robot and environment state
- **Error Handling**: Responding appropriately to failures
- **Recovery**: Attempting to recover from failed actions
- **Monitoring**: Tracking the progress of ongoing tasks

### Integration with Vision-Language Systems

Action planning systems must be tightly integrated with vision-language understanding to:
- Interpret natural language commands
- Ground language concepts in the visual scene
- Update plans based on new visual information
- Provide feedback to users about action progress

## Implementation

### Behavior Tree Node Implementation

Here's a Python implementation of a behavior tree framework for action planning:

```python
import rclpy
from rclpy.node import Node
from rclpy.action import ActionClient
from std_msgs.msg import String
from geometry_msgs.msg import Point, Pose
from sensor_msgs.msg import Image
from cv_bridge import CvBridge
from enum import Enum
import time

class BTNodeStatus(Enum):
    SUCCESS = 1
    FAILURE = 2
    RUNNING = 3

class BTNode:
    """Base class for behavior tree nodes"""
    def __init__(self, name):
        self.name = name
        self.status = BTNodeStatus.RUNNING
    
    def tick(self):
        """Execute the node's behavior and return status"""
        # This should be overridden in subclasses
        pass

class SequenceNode(BTNode):
    """Executes children in sequence. Returns SUCCESS if all succeed, FAILURE if any fail"""
    def __init__(self, name, children):
        super().__init__(name)
        self.children = children
        self.current_child_idx = 0
    
    def tick(self):
        while self.current_child_idx < len(self.children):
            child = self.children[self.current_child_idx]
            child_status = child.tick()
            
            if child_status == BTNodeStatus.FAILURE:
                self.current_child_idx = 0  # Reset for next run
                return BTNodeStatus.FAILURE
            
            elif child_status == BTNodeStatus.RUNNING:
                return BTNodeStatus.RUNNING
            
            elif child_status == BTNodeStatus.SUCCESS:
                self.current_child_idx += 1
        
        # All children succeeded
        self.current_child_idx = 0  # Reset for next run
        return BTNodeStatus.SUCCESS

class SelectorNode(BTNode):
    """Executes children in sequence. Returns SUCCESS if any succeed, FAILURE if all fail"""
    def __init__(self, name, children):
        super().__init__(name)
        self.children = children
        self.current_child_idx = 0
    
    def tick(self):
        while self.current_child_idx < len(self.children):
            child = self.children[self.current_child_idx]
            child_status = child.tick()
            
            if child_status == BTNodeStatus.SUCCESS:
                self.current_child_idx = 0  # Reset for next run
                return BTNodeStatus.SUCCESS
            
            elif child_status == BTNodeStatus.RUNNING:
                return BTNodeStatus.RUNNING
            
            elif child_status == BTNodeStatus.FAILURE:
                self.current_child_idx += 1
        
        # All children failed
        self.current_child_idx = 0  # Reset for next run
        return BTNodeStatus.FAILURE

class ApproachObjectAction(BTNode):
    """Action node to approach a detected object"""
    def __init__(self, name, target_x, target_y, robot_interface):
        super().__init__(name)
        self.target_x = target_x
        self.target_y = target_y
        self.robot_interface = robot_interface
        self.is_moving = False
        
    def tick(self):
        if not self.is_moving:
            # Start moving towards the target
            self.robot_interface.move_to(self.target_x, self.target_y)
            self.is_moving = True
        
        # Check if movement is complete (simplified check)
        distance = self.robot_interface.get_distance_to_target(self.target_x, self.target_y)
        if distance < 0.2:  # Within 20cm of target
            self.is_moving = False
            return BTNodeStatus.SUCCESS
        
        return BTNodeStatus.RUNNING

class DetectObjectCondition(BTNode):
    """Condition node to check if an object is detected"""
    def __init__(self, name, object_type, vision_system):
        super().__init__(name)
        self.object_type = object_type
        self.vision_system = vision_system
    
    def tick(self):
        detected_objects = self.vision_system.get_detected_objects()
        for obj in detected_objects:
            if obj['type'] == self.object_type:
                return BTNodeStatus.SUCCESS
        return BTNodeStatus.FAILURE

class ActionPlanningNode(Node):
    def __init__(self):
        super().__init__('action_planning_node')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribe to command and image inputs
        self.command_subscription = self.create_subscription(
            String,
            '/processed_command',
            self.command_callback,
            10
        )
        
        self.image_subscription = self.create_subscription(
            Image,
            '/camera/image_raw',
            self.image_callback,
            10
        )
        
        # Publisher for action status
        self.status_publisher = self.create_publisher(String, '/action_status', 10)
        
        # Store current state
        self.current_command = None
        self.detected_objects = []
        
        # Initialize behavior tree
        self.current_behavior_tree = None
        self.setup_behavior_trees()
        
        self.get_logger().info('Action Planning Node Started')

    def setup_behavior_trees(self):
        """Set up the behavior trees for different tasks"""
        # Example: Tree for approaching a specific object
        self.approach_object_tree = SequenceNode("approach_object_sequence", [
            DetectObjectCondition("detect_object", "person", self),
            ApproachObjectAction("move_to_object", 0.0, 0.0, self)  # Actual values set at execution
        ])
        
        # Example: Tree for grasping an object
        self.grasp_object_tree = SequenceNode("grasp_object_sequence", [
            DetectObjectCondition("detect_target", "apple", self),
            ApproachObjectAction("approach_object", 0.0, 0.0, self),
            # GraspAction("execute_grasp", self)  # Would need gripper interface
        ])

    def command_callback(self, msg):
        """Handle incoming commands"""
        self.current_command = msg.data
        self.get_logger().info(f'Received command: {msg.data}')
        
        # Parse command and set up appropriate behavior tree
        self.setup_behavior_tree_from_command()

    def image_callback(self, msg):
        """Handle camera images to detect objects"""
        try:
            cv_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
            # Detect objects in the image (simplified)
            # In a real system, you'd run a detection model
            self.detected_objects = self.detect_objects(cv_image)
        except Exception as e:
            self.get_logger().error(f'Error processing image: {e}')

    def detect_objects(self, image):
        """Detect objects in the image (placeholder implementation)"""
        # This is a placeholder - in a real system you'd use a detection model
        # Return a list of detected objects with properties
        return [
            {'type': 'person', 'x': 1.0, 'y': 1.0, 'confidence': 0.85},
            {'type': 'chair', 'x': 2.5, 'y': 0.5, 'confidence': 0.92}
        ]

    def setup_behavior_tree_from_command(self):
        """Parse the command and set up the appropriate behavior tree"""
        command_lower = self.current_command.lower()
        
        if "approach" in command_lower and "person" in command_lower:
            # Set up approach person tree
            person_obj = next((obj for obj in self.detected_objects if obj['type'] == 'person'), None)
            if person_obj:
                # Update the approach action with actual coordinates
                approach_node = self.approach_object_tree.children[1]  # Second child is the ApproachObjectAction
                approach_node.target_x = person_obj['x']
                approach_node.target_y = person_obj['y']
                self.current_behavior_tree = self.approach_object_tree
                self.get_logger().info(f'Set up approach tree for person at ({person_obj["x"]}, {person_obj["y"]})')
        
        elif "grasp" in command_lower and "apple" in command_lower:
            # Set up grasp apple tree
            apple_obj = next((obj for obj in self.detected_objects if obj['type'] == 'apple'), None)
            if apple_obj:
                # Update the approach action with actual coordinates
                approach_node = self.grasp_object_tree.children[1]  # Second child is the ApproachObjectAction
                approach_node.target_x = apple_obj['x']
                approach_node.target_y = apple_obj['y']
                self.current_behavior_tree = self.grasp_object_tree
                self.get_logger().info(f'Set up grasp tree for apple at ({apple_obj["x"]}, {apple_obj["y"]})')

    def run_behavior_tree(self):
        """Run the current behavior tree"""
        if self.current_behavior_tree:
            status = self.current_behavior_tree.tick()
            
            # Publish status
            status_msg = String()
            status_msg.data = f'BT Status: {status.name}'
            self.status_publisher.publish(status_msg)
            
            return status
        else:
            return BTNodeStatus.FAILURE

    # Robot interface methods (would connect to actual robot)
    def move_to(self, x, y):
        """Move the robot to target coordinates"""
        self.get_logger().info(f'Moving to ({x}, {y})')
        # In a real implementation, this would publish to navigation stack
    
    def get_distance_to_target(self, target_x, target_y):
        """Get distance to target (simplified - assumes robot is at (0,0))"""
        # In a real implementation, this would use robot's actual position
        return ((0 - target_x)**2 + (0 - target_y)**2)**0.5

def main(args=None):
    rclpy.init(args=args)
    action_planning_node = ActionPlanningNode()
    
    # Create a timer to run the behavior tree periodically
    timer = action_planning_node.create_timer(0.1, action_planning_node.run_behavior_tree)
    
    try:
        rclpy.spin(action_planning_node)
    except KeyboardInterrupt:
        pass
    finally:
        action_planning_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

### Multimodal Action Execution Node

Here's an example of a more advanced action execution node that integrates multiple modalities:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image, JointState
from geometry_msgs.msg import PoseStamped, Twist
from std_msgs.msg import String
from cv_bridge import CvBridge
import cv2
import numpy as np
from collections import deque
import time

class MultimodalActionExecutionNode(Node):
    def __init__(self):
        super().__init__('multimodal_action_execution')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribers
        self.image_subscription = self.create_subscription(
            Image,
            '/camera/image_raw',
            self.image_callback,
            10
        )
        
        self.command_subscription = self.create_subscription(
            String,
            '/multimodal_command',
            self.command_callback,
            10
        )
        
        self.joint_state_subscription = self.create_subscription(
            JointState,
            '/joint_states',
            self.joint_state_callback,
            10
        )
        
        # Publishers
        self.cmd_vel_publisher = self.create_publisher(Twist, '/cmd_vel', 10)
        self.action_status_publisher = self.create_publisher(String, '/action_execution_status', 10)
        
        # Internal state
        self.current_image = None
        self.pending_command = None
        self.joint_states = {}
        self.command_history = deque(maxlen=10)
        
        # Action execution state
        self.current_action = None
        self.action_start_time = None
        self.action_timeout = 30.0  # seconds
        
        self.get_logger().info('Multimodal Action Execution Node Started')

    def image_callback(self, msg):
        """Handle camera image input"""
        try:
            self.current_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
        except Exception as e:
            self.get_logger().error(f'Error processing image: {e}')

    def command_callback(self, msg):
        """Handle multimodal command input"""
        self.pending_command = msg.data
        self.command_history.append({
            'command': msg.data,
            'timestamp': time.time()
        })
        self.get_logger().info(f'Received multimodal command: {msg.data}')
        
        # Start executing the command
        self.execute_command(msg.data)

    def joint_state_callback(self, msg):
        """Update joint state information"""
        for i, name in enumerate(msg.name):
            self.joint_states[name] = {
                'position': msg.position[i] if i < len(msg.position) else 0.0,
                'velocity': msg.velocity[i] if i < len(msg.velocity) else 0.0,
                'effort': msg.effort[i] if i < len(msg.effort) else 0.0
            }

    def execute_command(self, command):
        """Execute a command based on multimodal input"""
        # Parse the command to determine the action to take
        if "move to" in command.lower():
            self.start_navigation_action(command)
        elif "grasp" in command.lower():
            self.start_manipulation_action(command)
        elif "wave" in command.lower():
            self.start_arm_action(command)
        else:
            self.get_logger().warn(f'Unknown command: {command}')
        
        # Update action state
        self.current_action = command
        self.action_start_time = time.time()

    def start_navigation_action(self, command):
        """Start a navigation action based on the command"""
        # Analyze the current image to understand the environment
        if self.current_image is not None:
            # In a real system, this would identify landmarks, detect obstacles, etc.
            analysis = self.analyze_environment_for_navigation(self.current_image)
            
            # Determine navigation target based on command and image analysis
            target = self.interpret_navigation_command(command, analysis)
            
            # Execute navigation
            self.execute_navigation(target)
        else:
            self.get_logger().warn('No image available for navigation planning')

    def start_manipulation_action(self, command):
        """Start a manipulation action based on the command"""
        # Analyze the current image to identify objects
        if self.current_image is not None:
            # In a real system, this would detect objects, identify grasp points, etc.
            objects = self.identify_objects_for_manipulation(self.current_image)
            
            # Determine manipulation target based on command and object detection
            target_object = self.select_target_object(command, objects)
            
            # Execute manipulation
            self.execute_manipulation(target_object)
        else:
            self.get_logger().warn('No image available for manipulation planning')

    def start_arm_action(self, command):
        """Start an arm action based on the command"""
        # Execute simple arm movement (wave)
        self.execute_arm_movement('wave')

    def analyze_environment_for_navigation(self, image):
        """Analyze image for navigation purposes"""
        # This is a simplified version
        # In a real system, you would run object detection, depth estimation, etc.
        height, width = image.shape[:2]
        
        # Simple obstacle detection based on color filtering (red for example)
        hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
        lower_red = np.array([0, 50, 50])
        upper_red = np.array([10, 255, 255])
        mask1 = cv2.inRange(hsv, lower_red, upper_red)
        
        lower_red = np.array([170, 50, 50])
        upper_red = np.array([180, 255, 255])
        mask2 = cv2.inRange(hsv, lower_red, upper_red)
        
        red_mask = mask1 + mask2
        red_pixels = np.count_nonzero(red_mask)
        
        return {
            'has_red_obstacle': red_pixels > 1000,
            'image_center': (width // 2, height // 2)
        }

    def interpret_navigation_command(self, command, analysis):
        """Interpret navigation command in the context of environmental analysis"""
        # Simplified interpretation
        if "kitchen" in command.lower():
            return {'x': 5.0, 'y': 3.0, 'theta': 0.0}  # Example kitchen coordinates
        elif "living room" in command.lower():
            return {'x': -2.0, 'y': 1.0, 'theta': 0.0}  # Example living room coordinates
        else:
            # Default: move forward
            return {'x': 1.0, 'y': 0.0, 'theta': 0.0}

    def execute_navigation(self, target):
        """Execute navigation to the target"""
        self.get_logger().info(f'Navigating to target: ({target["x"]}, {target["y"]})')
        
        # Publish velocity commands to move toward target
        cmd = Twist()
        cmd.linear.x = 0.2  # Move forward at 0.2 m/s
        cmd.angular.z = 0.0  # No rotation for this example
        
        self.cmd_vel_publisher.publish(cmd)

    def identify_objects_for_manipulation(self, image):
        """Identify objects suitable for manipulation"""
        # Simplified object identification
        # In a real system, you would run an object detection model
        height, width = image.shape[:2]
        
        # Return some placeholder objects
        return [
            {'type': 'apple', 'center': (width//3, height//2), 'confidence': 0.85},
            {'type': 'bottle', 'center': (2*width//3, height//2), 'confidence': 0.78}
        ]

    def select_target_object(self, command, objects):
        """Select the target object based on the command"""
        target_type = "apple" if "apple" in command.lower() else "bottle"
        
        # Find the first object of the target type
        for obj in objects:
            if obj['type'] == target_type:
                return obj
        
        # If no matching object found, return the first one
        return objects[0] if objects else None

    def execute_manipulation(self, target_object):
        """Execute manipulation of the target object"""
        if target_object:
            self.get_logger().info(f'Attempting to manipulate {target_object["type"]}')
            # In a real system, this would plan and execute a grasp trajectory
            
            # For now, just log the action
            self.get_logger().info(f'Approaching {target_object["type"]} at {target_object["center"]}')
        else:
            self.get_logger().warn('No object to manipulate')

    def execute_arm_movement(self, action_type):
        """Execute an arm movement"""
        self.get_logger().info(f'Executing arm movement: {action_type}')
        # In a real system, this would move the robot's arm to perform the action

    def check_action_timeout(self):
        """Check if the current action has timed out"""
        if self.current_action and self.action_start_time:
            elapsed_time = time.time() - self.action_start_time
            if elapsed_time > self.action_timeout:
                # Action timed out
                self.get_logger().warn(f'Action timed out: {self.current_action}')
                self.current_action = None
                self.action_start_time = None
                
                # Publish timeout status
                status_msg = String()
                status_msg.data = f'TIMEOUT: {self.current_action}'
                self.action_status_publisher.publish(status_msg)
                
                return True
        return False

def main(args=None):
    rclpy.init(args=args)
    action_execution_node = MultimodalActionExecutionNode()
    
    # Create a timer to check for action timeouts
    timer = action_execution_node.create_timer(1.0, action_execution_node.check_action_timeout)
    
    try:
        rclpy.spin(action_execution_node)
    except KeyboardInterrupt:
        pass
    finally:
        action_execution_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

## Examples

### Example 1: Complex Task Execution

Here's an example of executing a complex task that requires multiple steps and modalities:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image, LaserScan
from std_msgs.msg import String
from geometry_msgs.msg import Twist, Point
from cv_bridge import CvBridge
import cv2
import numpy as np
from typing import List, Dict
import time

class ComplexTaskExecutionNode(Node):
    def __init__(self):
        super().__init__('complex_task_execution')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribers
        self.image_subscription = self.create_subscription(
            Image,
            '/camera/image_raw',
            self.image_callback,
            10
        )
        
        self.laser_subscription = self.create_subscription(
            LaserScan,
            '/scan',
            self.laser_callback,
            10
        )
        
        self.task_subscription = self.create_subscription(
            String,
            '/complex_task_command',
            self.task_callback,
            10
        )
        
        # Publishers
        self.cmd_vel_publisher = self.create_publisher(Twist, '/cmd_vel', 10)
        self.task_status_publisher = self.create_publisher(String, '/task_execution_status', 10)
        
        # State variables
        self.current_image = None
        self.laser_data = None
        self.current_task = None
        self.task_start_time = None
        self.task_steps = []
        self.current_step_index = 0
        
        # Task execution state
        self.task_state = {
            'navigated_to_kitchen': False,
            'detected_person': False,
            'delivered_item': False
        }
        
        self.get_logger().info('Complex Task Execution Node Started')

    def image_callback(self, msg):
        """Handle camera image input"""
        try:
            self.current_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
        except Exception as e:
            self.get_logger().error(f'Error processing image: {e}')

    def laser_callback(self, msg):
        """Handle laser scan input"""
        self.laser_data = np.array(msg.ranges)

    def task_callback(self, msg):
        """Handle complex task command"""
        self.current_task = msg.data
        self.task_start_time = time.time()
        self.current_step_index = 0
        
        # Parse the task command and set up steps
        self.setup_task_steps(msg.data)
        
        self.get_logger().info(f'Received complex task: {msg.data}')
        self.get_logger().info(f'Set up {len(self.task_steps)} steps')

    def setup_task_steps(self, task_command):
        """Set up the sequence of steps for the complex task"""
        # In a real system, this would have a more sophisticated parser
        # For this example, we'll set up steps for: "Go to kitchen, find person, deliver item"
        self.task_steps = [
            self.navigate_to_kitchen,
            self.find_person_in_kitchen,
            self.deliver_item_to_person
        ]
        
        # Reset task state
        self.task_state = {
            'navigated_to_kitchen': False,
            'detected_person': False,
            'delivered_item': False
        }

    def execute_next_task_step(self):
        """Execute the next step in the task"""
        if self.current_step_index >= len(self.task_steps):
            # Task completed
            self.get_logger().info('Complex task completed successfully')
            self.publish_task_status('COMPLETED')
            self.reset_task()
            return
        
        # Execute the current step
        step_function = self.task_steps[self.current_step_index]
        step_result = step_function()
        
        if step_result:
            # Step completed successfully, move to next step
            self.current_step_index += 1
            self.publish_task_status(f'Step {self.current_step_index} completed')
            
            # Check if task is fully completed
            if self.current_step_index >= len(self.task_steps):
                self.get_logger().info('Complex task completed successfully')
                self.publish_task_status('COMPLETED')
                self.reset_task()
        else:
            # Step not completed yet, it will be tried again
            pass

    def navigate_to_kitchen(self):
        """Step 1: Navigate to the kitchen"""
        if self.task_state['navigated_to_kitchen']:
            return True  # Already completed
        
        if self.laser_data is not None:
            # Simple navigation logic based on laser data
            # In a real system, you would use a navigation stack
            front_clear = np.min(self.laser_data[300:420]) > 0.5  # Check front for obstacles
            left_clear = np.min(self.laser_data[0:60]) > 0.5     # Check left for obstacles
            right_clear = np.min(self.laser_data[600:660]) > 0.5  # Check right for obstacles
            
            cmd = Twist()
            if front_clear:
                # Move forward
                cmd.linear.x = 0.2
                cmd.angular.z = 0.0
            elif left_clear:
                # Turn left
                cmd.linear.x = 0.0
                cmd.angular.z = 0.3
            elif right_clear:
                # Turn right
                cmd.linear.x = 0.0
                cmd.angular.z = -0.3
            else:
                # Stop and plan
                cmd.linear.x = 0.0
                cmd.angular.z = 0.0
            
            self.cmd_vel_publisher.publish(cmd)
            
            # For this example, we'll say we reached kitchen after some time
            if time.time() - self.task_start_time > 10:  # 10 seconds
                self.task_state['navigated_to_kitchen'] = True
                self.get_logger().info('Reached kitchen')
                return True
        
        return False

    def find_person_in_kitchen(self):
        """Step 2: Find a person in the kitchen"""
        if self.task_state['detected_person']:
            return True  # Already completed
        
        if self.current_image is not None:
            # Simple person detection (in a real system, you'd use a detection model)
            # For this example, we'll look for skin color
            hsv = cv2.cvtColor(self.current_image, cv2.COLOR_BGR2HSV)
            
            # Define range for skin color
            lower_skin = np.array([0, 20, 70])
            upper_skin = np.array([20, 255, 255])
            
            skin_mask = cv2.inRange(hsv, lower_skin, upper_skin)
            skin_pixels = np.count_nonzero(skin_mask)
            
            if skin_pixels > 5000:  # Threshold for "person detected"
                self.task_state['detected_person'] = True
                self.get_logger().info('Person detected in kitchen')
                return True
        
        return False

    def deliver_item_to_person(self):
        """Step 3: Deliver item to the person"""
        if self.task_state['delivered_item']:
            return True  # Already completed
        
        # In a real system, this would involve manipulation
        # For this example, we'll just simulate the delivery
        
        self.task_state['delivered_item'] = True
        self.get_logger().info('Item delivered to person')
        return True

    def publish_task_status(self, status):
        """Publish task execution status"""
        status_msg = String()
        status_msg.data = status
        self.task_status_publisher.publish(status_msg)

    def reset_task(self):
        """Reset for the next task"""
        self.current_task = None
        self.task_start_time = None
        self.task_steps = []
        self.current_step_index = 0

def main(args=None):
    rclpy.init(args=args)
    complex_task_node = ComplexTaskExecutionNode()
    
    # Create a timer to execute task steps
    timer = complex_task_node.create_timer(0.1, complex_task_node.execute_next_task_step)
    
    try:
        rclpy.spin(complex_task_node)
    except KeyboardInterrupt:
        pass
    finally:
        complex_task_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

## Summary

In this chapter, we explored action planning and execution for multimodal systems:

- Action planning bridges vision-language understanding with physical robot actions
- Behavior trees provide a structured approach to organizing complex robot behaviors
- Robust action execution requires handling state management, error recovery, and monitoring
- Integration with vision-language systems enables complex, human-instructed tasks

The combination of vision-language understanding and action planning enables robots to perform complex tasks based on natural language instructions while adapting to their environment.

## Exercises

### Logical Exercise
Explain how behavior trees compare to finite state machines and task networks for robotics applications. What are the advantages and disadvantages of each approach for implementing complex robot behaviors?

### Conceptual Exercise
Describe the challenges of executing actions based on uncertain perception and language understanding. How can robots handle ambiguity and errors in multimodal input during action execution?

### Implementation Exercise
1. Create a ROS 2 package called "action_execution_examples"
2. Implement the behavior tree framework from this chapter
3. Create a complex task that requires multiple steps (navigation + manipulation)
4. Implement error handling and recovery for failed actions
5. Add a learning component that improves task execution based on experience
6. Test your system in simulation with various multimodal commands
7. Implement a mechanism to interrupt ongoing tasks based on new commands
8. Document the robustness and limitations of your action execution system