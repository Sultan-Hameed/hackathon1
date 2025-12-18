---
title: Chapter 9 - AI Planning and Control
description: Intelligent decision-making for robot navigation and manipulation using AI
learningObjectives:
  - Understand AI-based planning algorithms for robotics
  - Implement path planning and navigation systems
  - Create intelligent control systems for manipulation tasks
  - Integrate planning and control with perception systems
prerequisites:
  - Understanding of ROS 2 fundamentals
  - Knowledge of AI perception from Chapter 8
  - Basic understanding of control theory
keywords:
  - AI Planning
  - Path Planning
  - Robot Control
  - Navigation
  - Manipulation
sidebar_position: 11
---

# Chapter 9: AI Planning and Control

This chapter covers AI-based planning and control systems for robotics. Planning refers to determining the sequence of actions needed to achieve a goal, while control involves executing those actions with precision. Modern AI techniques enable robots to navigate complex environments and perform manipulation tasks with greater autonomy and adaptability.

## Learning Objectives

After completing this chapter, you will be able to:
- Implement AI-based path planning algorithms for robot navigation
- Create intelligent control systems for robotic manipulation
- Integrate planning and control with perception systems
- Understand motion planning in dynamic environments

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 fundamentals from Module 1
- Knowledge of AI perception from Chapter 8
- Basic understanding of control theory

## Core Concepts

### AI-Based Planning

AI-based planning in robotics involves using intelligent algorithms to determine the optimal sequence of actions for a robot to achieve its goals. This includes:

1. **Path Planning**: Finding a collision-free path from start to goal
2. **Trajectory Planning**: Generating time-parameterized paths with velocity and acceleration profiles
3. **Task Planning**: Determining high-level actions to accomplish complex goals
4. **Motion Planning**: Combining path planning with robot dynamics and constraints

### Classical vs. Learning-Based Planning

Traditional planning approaches include:
- A* and Dijkstra's algorithms for pathfinding
- RRT (Rapidly-exploring Random Trees) and its variants
- Potential field methods
- Visibility graphs

Learning-based approaches include:
- Reinforcement learning for planning
- Imitation learning from expert demonstrations
- Neural networks for value or policy function approximation
- Deep learning for feature extraction in planning

### Control Systems in Robotics

Control systems in robotics are responsible for executing planned motions with precision. Key concepts include:

1. **Position Control**: Controlling the position of joints or end-effectors
2. **Velocity Control**: Controlling the velocity of robot components
3. **Force Control**: Controlling the forces applied by the robot
4. **Impedance Control**: Controlling the robot's interaction with the environment

### Integration with Perception

Planning and control systems must be tightly integrated with perception to handle dynamic environments:

- Real-time obstacle detection and avoidance
- Dynamic replanning based on new environmental information
- Sensor feedback for closed-loop control
- Adaptive planning based on perception uncertainty

## Implementation

### Basic Path Planning Node

Here's a node that implements A* path planning in a grid environment:

```python
import rclpy
from rclpy.node import Node
from geometry_msgs.msg import PoseStamped, Point
from nav_msgs.msg import OccupancyGrid, Path
from visualization_msgs.msg import Marker, MarkerArray
import numpy as np
from heapq import heappush, heappop
import math

class AStarPathPlannerNode(Node):
    def __init__(self):
        super().__init__('astar_path_planner')
        
        # Publishers and subscribers
        self.map_sub = self.create_subscription(
            OccupancyGrid, 
            '/map', 
            self.map_callback, 
            10
        )
        
        self.goal_sub = self.create_subscription(
            PoseStamped, 
            '/move_base_simple/goal', 
            self.goal_callback, 
            10
        )
        
        self.path_pub = self.create_publisher(Path, '/path', 10)
        self.visual_pub = self.create_publisher(MarkerArray, '/path_visualization', 10)
        
        # Variables to store map and goal
        self.map_data = None
        self.map_resolution = 0.0
        self.map_width = 0
        self.map_height = 0
        self.map_origin = None
        self.goal = None
        
        self.get_logger().info('A* Path Planner Node Started')

    def map_callback(self, msg):
        self.map_data = np.array(msg.data).reshape((msg.info.height, msg.info.width))
        self.map_resolution = msg.info.resolution
        self.map_width = msg.info.width
        self.map_height = msg.info.height
        self.map_origin = msg.info.origin
        
        self.get_logger().info(f'Map received: {self.map_width}x{self.map_height}')

    def goal_callback(self, msg):
        if self.map_data is None:
            self.get_logger().warn('No map received yet, cannot plan path')
            return
        
        # Convert goal from world coordinates to map coordinates
        goal_x = int((msg.pose.position.x - self.map_origin.position.x) / self.map_resolution)
        goal_y = int((msg.pose.position.y - self.map_origin.position.y) / self.map_resolution)
        
        # Get robot's current position (for this example, assume it's at (0,0) in world coordinates)
        robot_x = int((0.0 - self.map_origin.position.x) / self.map_resolution)
        robot_y = int((0.0 - self.map_origin.position.y) / self.map_resolution)
        
        # Plan path using A*
        path = self.astar_planning(robot_x, robot_y, goal_x, goal_y)
        
        if path:
            # Convert path to ROS Path message
            ros_path = self.path_to_ros_path(path)
            self.path_pub.publish(ros_path)
            
            # Visualize path
            self.visualize_path(path)
            
            self.get_logger().info(f'Path planned with {len(path)} waypoints')
        else:
            self.get_logger().info('No path found')

    def astar_planning(self, start_x, start_y, goal_x, goal_y):
        # A* algorithm implementation
        # Define possible movements (8 directions)
        movements = [
            (0, 1), (1, 0), (0, -1), (-1, 0),  # 4 main directions
            (1, 1), (1, -1), (-1, 1), (-1, -1)  # 4 diagonal directions
        ]
        
        # Convert to valid map coordinates
        if not (0 <= start_x < self.map_width and 0 <= start_y < self.map_height and 
                0 <= goal_x < self.map_width and 0 <= goal_y < self.map_height):
            self.get_logger().warn('Start or goal position is outside map bounds')
            return None
        
        # Check if start or goal is in obstacle
        if self.map_data[start_y, start_x] == 100 or self.map_data[goal_y, goal_x] == 100:
            self.get_logger().warn('Start or goal position is inside an obstacle')
            return None
        
        # Initialize open and closed sets
        open_set = []
        closed_set = set()
        
        # Initialize g_score and f_score
        g_score = {}
        f_score = {}
        
        # Initialize start position
        heappush(open_set, (0, start_x, start_y))
        g_score[(start_x, start_y)] = 0
        f_score[(start_x, start_y)] = self.heuristic(start_x, start_y, goal_x, goal_y)
        
        # Store path parents
        came_from = {}
        
        while open_set:
            _, current_x, current_y = heappop(open_set)
            
            # Check if we reached the goal
            if current_x == goal_x and current_y == goal_y:
                path = self.reconstruct_path(came_from, (current_x, current_y))
                return path
            
            closed_set.add((current_x, current_y))
            
            # Explore neighbors
            for dx, dy in movements:
                neighbor_x = current_x + dx
                neighbor_y = current_y + dy
                
                # Check bounds
                if not (0 <= neighbor_x < self.map_width and 0 <= neighbor_y < self.map_height):
                    continue
                
                # Check if it's an obstacle
                if self.map_data[neighbor_y, neighbor_x] == 100:
                    continue
                
                # Skip if already in closed set
                if (neighbor_x, neighbor_y) in closed_set:
                    continue
                
                # Calculate tentative g_score
                movement_cost = math.sqrt(dx*dx + dy*dy)  # Diagonal movement cost
                tentative_g_score = g_score.get((current_x, current_y), float('inf')) + movement_cost
                
                # If this path is better, update
                if tentative_g_score < g_score.get((neighbor_x, neighbor_y), float('inf')):
                    came_from[(neighbor_x, neighbor_y)] = (current_x, current_y)
                    g_score[(neighbor_x, neighbor_y)] = tentative_g_score
                    f_score[(neighbor_x, neighbor_y)] = tentative_g_score + \
                        self.heuristic(neighbor_x, neighbor_y, goal_x, goal_y)
                    
                    if (neighbor_x, neighbor_y) not in [item[1:] for item in open_set]:
                        heappush(open_set, (f_score[(neighbor_x, neighbor_y)], neighbor_x, neighbor_y))
        
        return None  # No path found

    def heuristic(self, x1, y1, x2, y2):
        # Euclidean distance heuristic
        return math.sqrt((x1 - x2)**2 + (y1 - y2)**2)

    def reconstruct_path(self, came_from, current):
        path = [current]
        while current in came_from:
            current = came_from[current]
            path.append(current)
        path.reverse()
        return path

    def path_to_ros_path(self, path):
        ros_path = Path()
        ros_path.header.frame_id = 'map'
        ros_path.header.stamp = self.get_clock().now().to_msg()
        
        for x, y in path:
            # Convert from map coordinates to world coordinates
            pose = PoseStamped()
            pose.header.frame_id = 'map'
            pose.pose.position.x = x * self.map_resolution + self.map_origin.position.x
            pose.pose.position.y = y * self.map_resolution + self.map_origin.position.y
            pose.pose.position.z = self.map_origin.position.z
            pose.pose.orientation.w = 1.0
            
            ros_path.poses.append(pose)
        
        return ros_path

    def visualize_path(self, path):
        marker_array = MarkerArray()
        
        # Create markers for each point in the path
        for i, (x, y) in enumerate(path):
            marker = Marker()
            marker.header.frame_id = 'map'
            marker.header.stamp = self.get_clock().now().to_msg()
            marker.ns = 'path'
            marker.id = i
            marker.type = Marker.SPHERE
            marker.action = Marker.ADD
            
            # Convert from map coordinates to world coordinates
            marker.pose.position.x = x * self.map_resolution + self.map_origin.position.x
            marker.pose.position.y = y * self.map_resolution + self.map_origin.position.y
            marker.pose.position.z = 0.0
            marker.pose.orientation.w = 1.0
            
            marker.scale.x = self.map_resolution
            marker.scale.y = self.map_resolution
            marker.scale.z = 0.1
            
            marker.color.r = 1.0
            marker.color.g = 0.0
            marker.color.b = 0.0
            marker.color.a = 0.8
            
            marker_array.markers.append(marker)
        
        self.visual_pub.publish(marker_array)

def main(args=None):
    rclpy.init(args=args)
    path_planner = AStarPathPlannerNode()

    try:
        rclpy.spin(path_planner)
    except KeyboardInterrupt:
        pass
    finally:
        path_planner.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()

## Summary

In this chapter, we explored AI-based planning and control for robotics:

- AI-based planning determines the sequence of actions needed to achieve a goal
- Control involves executing those actions with precision
- Common planning approaches include A*, RRT, and learning-based methods
- Control systems manage position, velocity, force, and impedance

## Exercises

### Logical Exercise
Explain why a robot needs multiple planning approaches (e.g., A*, RRT, sampling-based) rather than relying on a single algorithm. In what scenarios would you choose each approach?

### Conceptual Exercise
Compare the advantages and limitations of classical planning approaches versus learning-based planning in robotics. When might you choose one over the other?

### Implementation Exercise
1. Create a ROS 2 package called "ai_planning_examples"
2. Implement the A* path planning node shown in this chapter
3. Create a launch file that starts your planner with a simulated map
4. Test your system with different start and goal positions
5. Add an alternative planning algorithm (e.g., Dijkstra's) as a parameter
6. Implement a simple controller that follows the planned path
7. Document the performance characteristics of your planning system