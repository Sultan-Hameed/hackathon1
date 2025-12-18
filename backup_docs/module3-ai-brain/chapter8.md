---
title: Chapter 8 - AI Perception
description: Using deep learning for sensing and understanding in robotics
learningObjectives:
  - Understand the role of perception in AI-driven robotics
  - Implement computer vision algorithms for robot perception
  - Use deep learning models for object detection and recognition
  - Integrate perception systems with ROS 2
prerequisites:
  - Understanding of ROS 2 fundamentals
  - Basic knowledge of machine learning and neural networks
  - Understanding of simulation concepts
keywords:
  - AI Perception
  - Computer Vision
  - Deep Learning
  - Object Detection
  - ROS 2
sidebar_position: 10
---

# Chapter 8: AI Perception

This chapter focuses on AI-based perception systems for robotics. Perception is the ability of a robot to understand its environment through sensors and computational algorithms. Modern AI perception systems leverage deep learning to interpret sensor data in sophisticated ways.

## Learning Objectives

After completing this chapter, you will be able to:
- Explain the importance of perception in AI-driven robotics
- Implement computer vision algorithms for robot perception
- Use deep learning models for object detection and recognition
- Integrate perception systems with ROS 2

## Prerequisites

Before reading this chapter, you should have:
- Understanding of ROS 2 fundamentals from Module 1
- Basic knowledge of machine learning and neural networks
- Understanding of simulation concepts from Module 2

## Core Concepts

### Robot Perception

Robot perception is the process by which a robot acquires, processes, and interprets information about its environment. This information comes from various sensors such as cameras, LiDAR, IMU, and other sensory modalities.

The perception pipeline typically includes:
1. **Sensing**: Data acquisition from various sensors
2. **Processing**: Preprocessing and enhancement of sensor data
3. **Interpretation**: Understanding and making sense of the processed data
4. **Fusion**: Combining information from multiple sensors

### Deep Learning in Perception

Deep learning has revolutionized robot perception by enabling:
- Object detection and classification
- Semantic segmentation
- Depth estimation
- Pose estimation
- Scene understanding

### Types of Perception Tasks

In robotics, perception systems commonly address:
- **Object Detection**: Identifying and locating objects in the environment
- **Semantic Segmentation**: Assigning labels to each pixel in an image
- **Instance Segmentation**: Detecting and delineating individual object instances
- **Pose Estimation**: Determining the position and orientation of objects
- **Depth Estimation**: Estimating the distance to objects in the scene

## Implementation

### Setting up a Vision-Based Perception Node

Here's a basic vision-based perception node that applies AI to detect objects in camera images:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image
from std_msgs.msg import String
from cv_bridge import CvBridge
import cv2
import numpy as np
import torch
import torchvision.transforms as transforms
from torchvision.models.detection import fasterrcnn_resnet50_fpn

class AIPerceptionNode(Node):
    def __init__(self):
        super().__init__('ai_perception_node')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribe to camera image topic
        self.subscription = self.create_subscription(
            Image,
            '/camera/image_raw',
            self.image_callback,
            10
        )
        
        # Publisher for perceived objects
        self.perception_publisher = self.create_publisher(String, 'perceived_objects', 10)
        
        # Initialize pre-trained model
        self.model = fasterrcnn_resnet50_fpn(pretrained=True)
        self.model.eval()
        
        # Set model to inference mode
        self.model = self.model.to('cuda' if torch.cuda.is_available() else 'cpu')
        
        self.get_logger().info('AI Perception Node Started')

    def image_callback(self, msg):
        try:
            # Convert ROS image message to OpenCV image
            cv_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
        except Exception as e:
            self.get_logger().error(f'Error converting image: {e}')
            return
        
        # Process the image with AI model
        results = self.process_image(cv_image)
        
        # Publish the results
        self.publish_results(results)

    def process_image(self, cv_image):
        # Preprocess the image
        image_tensor = self.preprocess_image(cv_image)
        
        # Run inference
        with torch.no_grad():
            outputs = self.model([image_tensor])
        
        # Process outputs
        results = []
        for output in outputs:
            boxes = output['boxes'].cpu().numpy()
            labels = output['labels'].cpu().numpy()
            scores = output['scores'].cpu().numpy()
            
            # Filter detections based on confidence
            for i in range(len(scores)):
                if scores[i] > 0.5:  # 50% confidence threshold
                    label_name = self.coco_id_to_name(labels[i])
                    results.append({
                        'label': label_name,
                        'confidence': float(scores[i]),
                        'bbox': boxes[i].tolist()
                    })
        
        return results

    def preprocess_image(self, cv_image):
        # Convert BGR to RGB
        image_rgb = cv2.cvtColor(cv_image, cv2.COLOR_BGR2RGB)
        
        # Convert to tensor
        transform = transforms.Compose([
            transforms.ToTensor(),
        ])
        
        image_tensor = transform(image_rgb)
        return image_tensor

    def publish_results(self, results):
        # Format and publish results
        result_str = f'Perceived objects: {len(results)}'
        for result in results:
            result_str += f', {result["label"]}: {result["confidence"]:.2f}'
        
        msg = String()
        msg.data = result_str
        self.perception_publisher.publish(msg)
        
        self.get_logger().info(result_str)

    def coco_id_to_name(self, id):
        # COCO dataset class names
        coco_names = [
            '__background__', 'person', 'bicycle', 'car', 'motorcycle', 'airplane',
            'bus', 'train', 'truck', 'boat', 'traffic light', 'fire hydrant',
            'stop sign', 'parking meter', 'bench', 'bird', 'cat', 'dog', 'horse',
            'sheep', 'cow', 'elephant', 'bear', 'zebra', 'giraffe', 'backpack',
            'umbrella', 'handbag', 'tie', 'suitcase', 'frisbee', 'skis', 'snowboard',
            'sports ball', 'kite', 'baseball bat', 'baseball glove', 'skateboard',
            'surfboard', 'tennis racket', 'bottle', 'wine glass', 'cup', 'fork',
            'knife', 'spoon', 'bowl', 'banana', 'apple', 'sandwich', 'orange',
            'broccoli', 'carrot', 'hot dog', 'pizza', 'donut', 'cake', 'chair',
            'couch', 'potted plant', 'bed', 'dining table', 'toilet', 'tv',
            'laptop', 'mouse', 'remote', 'keyboard', 'cell phone', 'microwave',
            'oven', 'toaster', 'sink', 'refrigerator', 'book', 'clock', 'vase',
            'scissors', 'teddy bear', 'hair drier', 'toothbrush'
        ]
        
        if 0 <= id < len(coco_names):
            return coco_names[id]
        return 'unknown'

def main(args=None):
    rclpy.init(args=args)
    ai_perception_node = AIPerceptionNode()
    
    try:
        rclpy.spin(ai_perception_node)
    except KeyboardInterrupt:
        pass
    finally:
        ai_perception_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

### Custom Object Detection Node

Here's an example of a custom object detection node for detecting specific objects:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image
from vision_msgs.msg import Detection2DArray, Detection2D, ObjectHypothesisWithPose
from geometry_msgs.msg import Point
from cv_bridge import CvBridge
import cv2
import numpy as np
import tensorflow as tf

class CustomDetectionNode(Node):
    def __init__(self):
        super().__init__('custom_detection_node')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribe to camera image topic
        self.subscription = self.create_subscription(
            Image,
            '/camera/image_raw',
            self.image_callback,
            10
        )
        
        # Publisher for detection results
        self.detection_publisher = self.create_publisher(Detection2DArray, '/detections', 10)
        
        # Load custom model (replace with your trained model)
        # self.model = tf.keras.models.load_model('path/to/your/model.h5')
        
        self.get_logger().info('Custom Detection Node Started')

    def image_callback(self, msg):
        try:
            # Convert ROS image to OpenCV format
            cv_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
        except Exception as e:
            self.get_logger().error(f'Error converting image: {e}')
            return
        
        # Perform detection
        detections = self.detect_objects(cv_image)
        
        # Publish detections
        self.publish_detections(detections)

    def detect_objects(self, cv_image):
        # Convert image to appropriate format for your model
        # This is a placeholder - implement your detection algorithm
        height, width, _ = cv_image.shape
        
        # Example: Detect using OpenCV's built-in algorithms
        # In practice, you would use your trained AI model here
        gray = cv2.cvtColor(cv_image, cv2.COLOR_BGR2GRAY)
        # Example: Detect circles using Hough Transform
        circles = cv2.HoughCircles(
            gray,
            cv2.HOUGH_GRADIENT,
            dp=1,
            minDist=50,
            param1=50,
            param2=30,
            minRadius=10,
            maxRadius=100
        )
        
        detections = []
        if circles is not None:
            circles = np.round(circles[0, :]).astype("int")
            for (x, y, r) in circles:
                detection = Detection2D()
                
                # Set the bounding box (x, y is center, so convert to top-left)
                detection.bbox.center.x = float(x)
                detection.bbox.center.y = float(y)
                detection.bbox.size_x = float(2 * r)
                detection.bbox.size_y = float(2 * r)
                
                # Set the detection result
                hypothesis = ObjectHypothesisWithPose()
                hypothesis.hypothesis.class_id = "circle"
                hypothesis.hypothesis.score = 0.9  # Placeholder confidence
                
                detection.results.append(hypothesis)
                
                detections.append(detection)
        
        return detections

    def publish_detections(self, detections):
        # Create detection array message
        detection_array_msg = Detection2DArray()
        detection_array_msg.header.stamp = self.get_clock().now().to_msg()
        detection_array_msg.header.frame_id = 'camera_frame'
        detection_array_msg.detections = detections
        
        self.detection_publisher.publish(detection_array_msg)
        
        self.get_logger().info(f'Published {len(detections)} detections')

def main(args=None):
    rclpy.init(args=args)
    custom_detection_node = CustomDetectionNode()
    
    try:
        rclpy.spin(custom_detection_node)
    except KeyboardInterrupt:
        pass
    finally:
        custom_detection_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

## Examples

### Example 1: Semantic Segmentation Node

Here's an implementation of a semantic segmentation node using a pre-trained model:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image
from cv_bridge import CvBridge
import cv2
import numpy as np
import torch
import torchvision.transforms as transforms
from torchvision.models.segmentation import deeplabv3_resnet50

class SemanticSegmentationNode(Node):
    def __init__(self):
        super().__init__('semantic_segmentation_node')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribe to camera image topic
        self.subscription = self.create_subscription(
            Image,
            '/camera/image_raw',
            self.image_callback,
            10
        )
        
        # Publisher for segmented images
        self.segmentation_publisher = self.create_publisher(Image, '/segmentation_result', 10)
        
        # Load pre-trained semantic segmentation model
        self.model = deeplabv3_resnet50(pretrained=True)
        self.model.eval()
        self.model = self.model.to('cuda' if torch.cuda.is_available() else 'cpu')
        
        # Color palette for segmentation visualization
        self.color_palette = self.create_color_palette()
        
        self.get_logger().info('Semantic Segmentation Node Started')

    def image_callback(self, msg):
        try:
            # Convert ROS image to OpenCV format
            cv_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
        except Exception as e:
            self.get_logger().error(f'Error converting image: {e}')
            return
        
        # Perform segmentation
        segmented_image = self.perform_segmentation(cv_image)
        
        # Publish the result
        segmented_msg = self.cv_bridge.cv2_to_imgmsg(segmented_image, encoding='bgr8')
        segmented_msg.header = msg.header
        self.segmentation_publisher.publish(segmented_msg)

    def perform_segmentation(self, cv_image):
        # Preprocess the image
        original_size = cv_image.shape[:2]
        image_tensor = self.preprocess_image(cv_image)
        
        # Run inference
        with torch.no_grad():
            output = self.model([image_tensor])
            predicted = output['out'][0].argmax(0).cpu().numpy()
        
        # Resize to original size
        predicted_resized = cv2.resize(predicted.astype(np.uint8), 
                                      (cv_image.shape[1], cv_image.shape[0]), 
                                      interpolation=cv2.INTER_NEAREST)
        
        # Apply color palette
        segmented_colored = self.apply_color_palette(predicted_resized)
        
        return segmented_colored

    def preprocess_image(self, cv_image):
        # Convert BGR to RGB
        image_rgb = cv2.cvtColor(cv_image, cv2.COLOR_BGR2RGB)
        
        # Convert to tensor and normalize
        transform = transforms.Compose([
            transforms.ToTensor(),
            transforms.Normalize(mean=[0.485, 0.456, 0.406], 
                               std=[0.229, 0.224, 0.225])
        ])
        
        image_tensor = transform(image_rgb)
        return image_tensor

    def create_color_palette(self):
        # Create a color palette for 21 classes (21 for COCO + background)
        palette = np.zeros((256, 3), dtype=np.uint8)
        for j in range(21):
            lab = j
            for i in range(3):
                palette[j, i] = 0
                if lab & 1:
                    palette[j, i] = 128
                if lab & 2:
                    palette[j, i] += 64
                if lab & 4:
                    palette[j, i] += 32
                if lab & 8:
                    palette[j, i] += 16
                if lab & 16:
                    palette[j, i] += 8
                lab >>= 1
        return palette

    def apply_color_palette(self, mask):
        # Apply color palette to segmentation mask
        return self.color_palette[mask]

def main(args=None):
    rclpy.init(args=args)
    segmentation_node = SemanticSegmentationNode()
    
    try:
        rclpy.spin(segmentation_node)
    except KeyboardInterrupt:
        pass
    finally:
        segmentation_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

### Example 2: Depth Estimation Node

Here's an example of a depth estimation node:

```python
import rclpy
from rclpy.node import Node
from sensor_msgs.msg import Image, CameraInfo
from cv_bridge import CvBridge
import cv2
import numpy as np
import torch
import torchvision.transforms as transforms

class DepthEstimationNode(Node):
    def __init__(self):
        super().__init__('depth_estimation_node')
        
        # Initialize CV bridge
        self.cv_bridge = CvBridge()
        
        # Subscribe to camera image topic
        self.subscription = self.create_subscription(
            Image,
            '/camera/image_raw',
            self.image_callback,
            10
        )
        
        # Publisher for depth map
        self.depth_publisher = self.create_publisher(Image, '/depth_map', 10)
        
        # Load depth estimation model (this is a placeholder)
        # In practice, you'd load a model like MiDaS
        # self.model = self.load_depth_model()
        
        self.get_logger().info('Depth Estimation Node Started')

    def image_callback(self, msg):
        try:
            # Convert ROS image to OpenCV format
            cv_image = self.cv_bridge.imgmsg_to_cv2(msg, desired_encoding='bgr8')
        except Exception as e:
            self.get_logger().error(f'Error converting image: {e}')
            return
        
        # Perform depth estimation (placeholder implementation)
        depth_map = self.estimate_depth(cv_image)
        
        # Publish the depth map
        depth_msg = self.cv_bridge.cv2_to_imgmsg(depth_map, encoding='32FC1')
        depth_msg.header = msg.header
        self.depth_publisher.publish(depth_msg)

    def estimate_depth(self, cv_image):
        # Placeholder implementation - in practice you would use a trained model
        # like MiDaS for monocular depth estimation
        
        # For demonstration purposes, we'll create a simple synthetic depth map
        # based on the image structure
        gray = cv2.cvtColor(cv_image, cv2.COLOR_BGR2GRAY)
        
        # Use a simple algorithm as a placeholder
        # In practice, you'd use a deep learning model
        depth_map = np.zeros_like(gray, dtype=np.float32)
        
        # Create a simple gradient for demonstration
        rows, cols = gray.shape
        for i in range(rows):
            for j in range(cols):
                # Simple distance based on position
                depth_map[i, j] = 10.0 - (i / rows) * 8.0  # Farther away as we go down
        
        return depth_map

def main(args=None):
    rclpy.init(args=args)
    depth_node = DepthEstimationNode()
    
    try:
        rclpy.spin(depth_node)
    except KeyboardInterrupt:
        pass
    finally:
        depth_node.destroy_node()
        rclpy.shutdown()

if __name__ == '__main__':
    main()
```

## Summary

In this chapter, we covered AI-based perception for robotics:

- Perception is essential for robots to understand their environment
- Deep learning has revolutionized robot perception capabilities
- Common perception tasks include object detection, segmentation, and depth estimation
- Perception systems need to be integrated with the ROS 2 framework

AI perception enables robots to understand complex environments and make informed decisions, which is fundamental to creating autonomous robotic systems.

## Exercises

### Logical Exercise
Explain why a robot needs multiple perception modalities (e.g., vision, LiDAR, IMU) rather than relying on a single sensor. How can these modalities complement each other?

### Conceptual Exercise
Compare the advantages and limitations of traditional computer vision approaches versus deep learning approaches in robotics perception. When might you choose one over the other?

### Implementation Exercise
1. Create a ROS 2 package called "ai_perception_examples"
2. Implement a basic object detection node similar to the one shown in this chapter
3. Create a launch file that starts your perception node and a camera simulator
4. Test your system with different objects and verify detection accuracy
5. Add a service call that allows switching between different detection models
6. Implement a simple tracking algorithm that follows a detected object
7. Document the performance characteristics of your perception pipeline