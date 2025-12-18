---
title: Chapter 10 - AI Integration
description: Incorporating AI models with ROS 2 and simulation environments
learningObjectives:
  - Integrate AI models with ROS 2 for seamless operation
  - Connect AI perception and planning systems
  - Deploy AI models in simulation and real-world scenarios
  - Optimize AI performance for robotic applications
prerequisites:
  - Understanding of ROS 2 fundamentals
  - Knowledge of AI perception and planning
  - Understanding of simulation concepts
keywords:
  - AI Integration
  - ROS 2
  - Model Deployment
  - Performance Optimization
sidebar_position: 12
---

# Chapter 10: AI Integration

This chapter focuses on integrating AI models with ROS 2 for seamless robot operation. We'll explore how to connect perception and planning systems, deploy models in various environments, and optimize performance for real-time robotics applications.

## Learning Objectives

After completing this chapter, you will be able to:
- Integrate AI models with ROS 2 for seamless operation
- Connect AI perception and planning systems
- Deploy AI models in simulation and real-world scenarios
- Optimize AI performance for robotic applications

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 fundamentals from Module 1
- Knowledge of AI perception and planning from previous chapters
- Understanding of simulation concepts from Module 2

## Core Concepts

### AI Model Integration Pipeline

The integration of AI models in robotics involves several stages:

1. **Model Development**: Training and validation of AI models
2. **Model Conversion**: Converting models to formats suitable for deployment
3. **Model Deployment**: Integrating models into ROS 2 nodes
4. **System Integration**: Connecting AI models with other ROS 2 components
5. **Performance Optimization**: Ensuring real-time operation

### Model Deployment Formats

Different formats are used for deploying AI models in robotics:

- **TensorFlow SavedModel**: For TensorFlow models
- **ONNX**: Open format for model interchange
- **TensorRT**: Optimized for NVIDIA GPUs
- **OpenVINO**: Intel's optimized inference engine
- **PyTorch JIT**: For PyTorch models

### Real-time Considerations

When integrating AI in robotics, real-time performance is critical:

- **Latency**: How quickly the system responds to inputs
- **Throughput**: How many inferences per second the system can handle
- **Consistency**: How predictable the inference times are
- **Resource utilization**: CPU/GPU usage and memory consumption

## Implementation

### AI Model Integration Node

Here's a ROS 2 node that integrates multiple AI models (perception and planning) in a unified system:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image, LaserScan
from geometry_msgs.msg import Twist, PoseStamped
from nav_msgs.msg import OccupancyGrid
from std_msgs.msg import String
from cv_bridge import CvBridge
import cv2
import numpy as np
import torch
import tensorflow as tf
from typing import List, Tuple

class AIIntegratedNode(Node):
    def __init__(self):
        super().__init__('ai_integrated_node')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribe to sensor data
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
        
        # Publisher for robot commands
        self.cmd_vel_publisher = self.create_publisher(Twist, '/cmd_vel', 10)
        
        # Publisher for AI status
        self.status_publisher = self.create_publisher(String, '/ai_status', 10)
        
        # Initialize AI models
        self.perception_model = self.load_perception_model()
        self.planning_model = self.load_planning_model()
        self.control_model = self.load_control_model()
        
        # Shared state between AI components
        self.environment_map = None
        self.detected_objects = []
        self.robot_pose = None
        
        # Timer for decision loop
        self.decision_timer = self.create_timer(0.1, self.decision_callback)  # 10Hz
        
        self.get_logger().info('AI Integrated Node Started')

    def load_perception_model(self):
        """Load perception model (e.g., object detection)"""
        # In practice, you would load a pre-trained model here
        # Example: return torch.hub.load('ultralytics/yolov5', 'yolov5s', pretrained=True)
        self.get_logger().info('Perception model loaded')
        return None  # Placeholder

    def load_planning_model(self):
        """Load planning model (e.g., path planning)"""
        # In practice, you would load a pre-trained model or algorithm here
        self.get_logger().info('Planning model loaded')
        return None  # Placeholder

    def load_control_model(self):
        """Load control model (e.g., robot control policy)"""
        # In practice, you would load a pre-trained control model or algorithm here
        self.get_logger().info('Control model loaded')
        return None  # Placeholder

    def image_callback(self, msg):
        """Process camera images for object detection"""
        try:
            cv_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
        except Exception as e:
            self.get_logger().error(f'Error converting image: {e}')
            return
        
        # Run perception model on the image
        self.detected_objects = self.run_perception_model(cv_image)

    def laser_callback(self, msg):
        """Process laser scan data for environment mapping"""
        # Process laser data to build environment representation
        self.environment_map = self.process_laser_data(msg)

    def process_laser_data(self, laser_msg):
        """Process laser scan to build a simple grid map"""
        # This is a simplified approach, real systems would use SLAM
        ranges = np.array(laser_msg.ranges)
        angle_increment = laser_msg.angle_increment
        angle_min = laser_msg.angle_min
        
        # Convert to coordinates
        angles = np.arange(len(ranges)) * angle_increment + angle_min
        x_coords = ranges * np.cos(angles)
        y_coords = ranges * np.sin(angles)
        
        # Filter out invalid measurements
        valid_indices = np.isfinite(ranges) & (ranges > 0)
        x_coords = x_coords[valid_indices]
        y_coords = y_coords[valid_indices]
        
        # Create a simple occupancy grid representation
        grid_resolution = 0.1  # meters per cell
        grid_size = 100  # 10m x 10m grid
        grid_center = (50, 50)  # Center of the grid
        
        grid_map = np.zeros((grid_size, grid_size))
        
        for x, y in zip(x_coords, y_coords):
            grid_x = int(x / grid_resolution) + grid_center[0]
            grid_y = int(y / grid_resolution) + grid_center[1]
            
            if 0 <= grid_x < grid_size and 0 <= grid_y < grid_size:
                grid_map[grid_y, grid_x] = 1  # Mark as occupied
                
        return grid_map

    def run_perception_model(self, cv_image):
        """Run perception model on image"""
        # This is a placeholder implementation
        # In practice, you would run your trained model here
        height, width = cv_image.shape[:2]
        
        # Simulate object detection
        # In a real system, this would be your AI model prediction
        detected_objects = [
            {
                'type': 'person',
                'confidence': 0.85,
                'bbox': [width//2 - 25, height//2 - 50, 50, 100],  # x, y, w, h
                'distance': 2.0  # meters (estimated)
            }
        ]
        
        return detected_objects

    def decision_callback(self):
        """Main decision-making loop"""
        # Check if we have necessary data
        if self.environment_map is None or not self.detected_objects:
            self.get_logger().debug('Waiting for sensor data...')
            return
        
        # Plan action based on perception and environment
        action = self.plan_action()
        
        # Execute action via control system
        self.execute_action(action)
        
        # Log status
        status_msg = String()
        status_msg.data = f'Objects detected: {len(self.detected_objects)}, Action: {action}'
        self.status_publisher.publish(status_msg)

    def plan_action(self):
        """Plan the next action based on perception and environment"""
        # Check for people in the environment
        people = [obj for obj in self.detected_objects if obj['type'] == 'person']
        
        if people:
            # If person detected, navigate around them
            person = people[0]  # Use closest person
            if person['distance'] < 1.0:  # Person is closer than 1 meter
                return 'avoid_person'
            else:
                return 'approach_person'
        else:
            # If no people, explore environment
            return 'explore'
    
    def execute_action(self, action):
        """Execute the planned action"""
        cmd_vel = Twist()
        
        if action == 'avoid_person':
            # Turn away from person
            cmd_vel.linear.x = 0.0
            cmd_vel.angular.z = 0.5  # Turn left
        elif action == 'approach_person':
            # Move toward person
            cmd_vel.linear.x = 0.2  # Move forward
            cmd_vel.angular.z = 0.0
        elif action == 'explore':
            # Continue exploration pattern
            cmd_vel.linear.x = 0.3
            cmd_vel.angular.z = 0.1  # Slight turn to explore
        
        self.cmd_vel_publisher.publish(cmd_vel)

def main(args=None):
    rclpy.init(args=args)
    ai_integrated_node = AIIntegratedNode()
    
    try:
        rclpy.spin(ai_integrated_node)
    except KeyboardInterrupt:
        pass
    finally:
        ai_integrated_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

### Performance Optimization Node

Here's an example of how to optimize AI model performance in robotics applications:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image
from std_msgs.msg import Float32
from cv_bridge import CvBridge
import cv2
import numpy as np
import torch
import time
from threading import Thread, Lock
from queue import Queue

class OptimizedAINode(Node):
    def __init__(self):
        super().__init__('optimized_ai_node')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribe to sensor data
        self.image_subscription = self.create_subscription(
            Image,
            '/camera/image_raw',
            self.image_callback,
            10  # Use lower queue size for real-time performance
        )
        
        # Publisher for inference time
        self.inference_time_publisher = self.create_publisher(Float32, '/inference_time', 10)
        
        # Model loading
        self.model = self.load_model()
        self.model_lock = Lock()
        
        # Frame skipping to maintain real-time performance
        self.frame_counter = 0
        self.frame_skip = 2  # Process every 3rd frame
        
        # Processing queue to avoid blocking subscriber
        self.image_queue = Queue(maxsize=2)  # Limit queue size
        
        # Start processing thread
        self.processing_thread = Thread(target=self.process_images, daemon=True)
        self.processing_thread.start()
        
        self.get_logger().info('Optimized AI Node Started')

    def load_model(self):
        """Load and optimize model for inference"""
        # Load model (replace with your model)
        # model = your_model_class()
        # model.eval()  # Set to evaluation mode
        
        # For GPU inference, move model to GPU if available
        # if torch.cuda.is_available():
        #     model = model.cuda()
        #     torch.backends.cudnn.benchmark = True  # Optimize CUDNN operations
        
        # For CPU inference, optimize for CPU
        # torch.set_num_threads(4)  # Adjust based on your CPU
        
        self.get_logger().info('Model loaded and optimized')
        return None  # Placeholder

    def image_callback(self, msg):
        """Receive image and add to processing queue"""
        # Skip frames to maintain real-time performance
        self.frame_counter += 1
        if self.frame_counter % (self.frame_skip + 1) != 0:
            return  # Skip this frame
        
        # Convert image
        try:
            cv_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
        except Exception as e:
            self.get_logger().error(f'Error converting image: {e}')
            return
        
        # Add to processing queue (non-blocking)
        try:
            # Use only a portion of the image for faster inference (resize)
            height, width = cv_image.shape[:2]
            new_width = min(width, 640)  # Limit width for performance
            new_height = int(height * new_width / width)
            cv_image = cv2.resize(cv_image, (new_width, new_height))
            
            # Put in queue, block if queue is full
            self.image_queue.put((msg.header.stamp, cv_image), block=False)
        except:
            # Queue is full, drop this frame
            pass

    def process_images(self):
        """Process images in a separate thread"""
        while rclpy.ok():
            try:
                # Get image from queue (blocking)
                timestamp, cv_image = self.image_queue.get(timeout=1.0)
                
                # Process image with AI model
                start_time = time.time()
                
                # Preprocess image for model
                input_tensor = self.preprocess_image(cv_image)
                
                # Run inference (this is the main computation)
                with self.model_lock:
                    # In practice: with torch.no_grad():
                    #     output = self.model(input_tensor)
                    #     result = self.postprocess_output(output)
                    
                    # Placeholder for actual inference
                    result = self.run_inference(input_tensor)
                
                # Calculate and publish processing time
                inference_time = time.time() - start_time
                time_msg = Float32()
                time_msg.data = inference_time
                self.inference_time_publisher.publish(time_msg)
                
                # Log performance
                self.get_logger().debug(f'Inference time: {inference_time:.3f}s')
                
            except Exception as e:
                # Handle exception but continue processing
                if str(e) != "queue.Empty":
                    self.get_logger().error(f'Error processing image: {e}')
                continue

    def preprocess_image(self, cv_image):
        """Preprocess image for model input"""
        # This is where you would convert the image to the format expected by your model
        # For example, normalize, resize, convert color spaces, etc.
        return cv_image  # Placeholder

    def run_inference(self, input_tensor):
        """Run the actual inference"""
        # Placeholder implementation - in practice, this would run your AI model
        # with torch.no_grad():
        #     output = self.model(input_tensor)
        #     return output.cpu().numpy()
        
        # Simulate processing time
        time.sleep(0.05)  # Simulate 50ms inference time
        return np.array([0.0])  # Placeholder result

def main(args=None):
    rclpy.init(args=args)
    optimized_ai_node = OptimizedAINode()
    
    try:
        rclpy.spin(optimized_ai_node)
    except KeyboardInterrupt:
        pass
    finally:
        optimized_ai_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

## Examples

### Example 1: Multi-Sensor Fusion Node

Here's an example of fusing data from multiple sensors for AI decision making:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image, LaserScan, Imu
from geometry_msgs.msg import Twist
from cv_bridge import CvBridge
import numpy as np
import threading
import time
from collections import deque

class MultiSensorFusionNode(Node):
    def __init__(self):
        super().__init__('multi_sensor_fusion')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribe to multiple sensors
        self.image_subscription = self.create_subscription(
            Image, '/camera/image_raw', self.image_callback, 10)
        self.laser_subscription = self.create_subscription(
            LaserScan, '/scan', self.laser_callback, 10)
        self.imu_subscription = self.create_subscription(
            Imu, '/imu', self.imu_callback, 10)
        
        # Publisher for robot commands
        self.cmd_vel_publisher = self.create_publisher(Twist, '/cmd_vel', 10)
        
        # Buffers for sensor data
        self.image_buffer = deque(maxlen=1)  # Only keep most recent
        self.laser_buffer = deque(maxlen=5)  # Keep last 5 scans
        self.imu_buffer = deque(maxlen=10)  # Keep last 10 readings
        
        # Fusion timer
        self.fusion_timer = self.create_timer(0.1, self.fusion_callback)  # 10Hz
        
        self.fusion_lock = threading.Lock()
        
        self.get_logger().info('Multi-Sensor Fusion Node Started')

    def image_callback(self, msg):
        """Handle image data"""
        try:
            cv_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
            with self.fusion_lock:
                self.image_buffer.append(cv_image)
        except Exception as e:
            self.get_logger().error(f'Error in image callback: {e}')

    def laser_callback(self, msg):
        """Handle laser scan data"""
        # Convert to numpy array and store
        laser_data = np.array(msg.ranges)
        with self.fusion_lock:
            self.laser_buffer.append(laser_data)

    def imu_callback(self, msg):
        """Handle IMU data"""
        imu_data = {
            'linear_acceleration': np.array([
                msg.linear_acceleration.x, 
                msg.linear_acceleration.y, 
                msg.linear_acceleration.z
            ]),
            'angular_velocity': np.array([
                msg.angular_velocity.x, 
                msg.angular_velocity.y, 
                msg.angular_velocity.z
            ])
        }
        
        with self.fusion_lock:
            self.imu_buffer.append(imu_data)

    def fusion_callback(self):
        """Main fusion and decision-making callback"""
        with self.fusion_lock:
            # Check if we have enough data
            if (len(self.image_buffer) == 0 or 
                len(self.laser_buffer) == 0 or 
                len(self.imu_buffer) == 0):
                return
            
            # Get latest sensor data
            image = self.image_buffer[-1]
            laser_scan = self.laser_buffer[-1]
            imu_data = self.imu_buffer[-1]
        
        # Perform sensor fusion
        fused_decision = self.perform_fusion(image, laser_scan, imu_data)
        
        # Execute decision
        cmd_vel = self.make_control_decision(fused_decision)
        self.cmd_vel_publisher.publish(cmd_vel)

    def perform_fusion(self, image, laser_scan, imu_data):
        """Perform sensor fusion to make decisions"""
        # Placeholder for actual fusion logic
        # In practice, you would:
        # 1. Run perception model on image to detect objects
        # 2. Process laser scan to detect obstacles
        # 3. Use IMU data for robot state estimation
        # 4. Combine all information to make decisions
        
        # Example: Detect obstacles from laser and objects from image
        obstacles_detected = np.any(laser_scan < 1.0)  # Obstacle within 1 meter
        objects_detected = self.detect_objects_in_image(image)
        
        return {
            'obstacles': obstacles_detected,
            'objects': objects_detected,
            'imu_data': imu_data
        }

    def detect_objects_in_image(self, image):
        """Detect objects in image (placeholder)"""
        # In practice, run your object detection model here
        return False  # Placeholder

    def make_control_decision(self, fusion_result):
        """Make control decision based on fused data"""
        cmd = Twist()
        
        if fusion_result['obstacles']:
            # If obstacle detected, stop and turn
            cmd.linear.x = 0.0
            cmd.angular.z = 0.5
        elif fusion_result['objects']:
            # If object detected, approach slowly
            cmd.linear.x = 0.1
            cmd.angular.z = 0.0
        else:
            # Otherwise, move forward
            cmd.linear.x = 0.3
            cmd.angular.z = 0.0
            
        return cmd

def main(args=None):
    rclpy.init(args=args)
    fusion_node = MultiSensorFusionNode()
    
    try:
        rclpy.spin(fusion_node)
    except KeyboardInterrupt:
        pass
    finally:
        fusion_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

## Summary

In this chapter, we covered the integration of AI models with ROS 2:

- AI models need to be properly loaded, converted, and deployed in robotic systems
- Real-time performance is critical for robotics applications
- Sensor fusion combines information from multiple sources for better decision making
- Multi-threading and queuing can help maintain real-time performance
- Performance optimization is essential for practical robotics deployment

Successful AI integration requires careful consideration of computational constraints, real-time requirements, and the seamless combination of perception, planning, and control systems.

## Exercises

### Logical Exercise
Explain why real-time performance is crucial for AI in robotics but not as critical for other AI applications. What are the main challenges in achieving real-time AI in robotics?

### Conceptual Exercise
Compare different approaches to sensor fusion in robotics: early fusion (combining raw sensor data), late fusion (combining processed sensor data), and deep fusion (learning fusion representations). What are the advantages and disadvantages of each?

### Implementation Exercise
1. Create a ROS 2 package called "ai_integration_examples"
2. Implement the AI integration node shown in this chapter
3. Add a service to switch between different AI models at runtime
4. Implement performance monitoring with inference time measurement
5. Add a dynamic reconfigure server to adjust processing parameters
6. Set up a simulation environment with multiple sensors (camera, LiDAR, IMU)
7. Test your system in simulation and evaluate its performance
8. Document any performance optimizations you implemented