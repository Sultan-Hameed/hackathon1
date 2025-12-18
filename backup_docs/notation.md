---
title: Mathematical Notation
description: Definition of mathematical notation used throughout the Physical AI and Humanoid Robotics Handbook
learningObjectives:
  - Understand the mathematical notation conventions used in the handbook
  - Apply notation correctly in equations and formulas
  - Interpret mathematical expressions consistently
prerequisites:
  - Basic understanding of mathematical notation
keywords:
  - Notation
  - Mathematics
  - Symbols
  - Formulas
---

# Mathematical Notation

This document defines the mathematical notation used throughout the Physical AI and Humanoid Robotics Handbook.

## Scalars, Vectors, and Matrices

- Scalars are represented by lowercase letters: $a, b, x, y$
- Vectors are represented by bold lowercase letters: $\mathbf{v}, \mathbf{x}, \mathbf{p}$
- Matrices are represented by bold uppercase letters: $\mathbf{A}, \mathbf{R}, \mathbf{T}$

## Coordinate Systems

- $^A\mathbf{p}$: Point $\mathbf{p}$ expressed in coordinate frame $A$
- $^A\mathbf{R}_B$: Rotation matrix from frame $B$ to frame $A$
- $^A\mathbf{T}_B$: Transformation matrix from frame $B$ to frame $A$

## Kinematics

- $\theta_i$: Joint angle of the $i$-th joint
- $\mathbf{q}$: Vector of joint angles
- $\dot{\mathbf{q}}$: Vector of joint velocities
- $\ddot{\mathbf{q}}$: Vector of joint accelerations
- $\mathbf{J}$: Jacobian matrix
- $\mathbf{v}$: Cartesian velocity vector

## Control Theory

- $s$: Laplace variable
- $G(s)$: Transfer function
- $\zeta$: Damping ratio
- $\omega_n$: Natural frequency
- $K_p, K_i, K_d$: Proportional, integral, and derivative gains

## Probability and Statistics

- $p(x)$: Probability density function of random variable $x$
- $\mu$: Mean of a distribution
- $\sigma$: Standard deviation of a distribution
- $\Sigma$: Covariance matrix
- $\mathcal{N}(\mu, \sigma^2)$: Normal distribution with mean $\mu$ and variance $\sigma^2$

## Dynamics

- $\mathbf{M}(\mathbf{q})$: Mass/inertia matrix
- $\mathbf{C}(\mathbf{q}, \dot{\mathbf{q}})$: Coriolis matrix
- $\mathbf{G}(\mathbf{q})$: Gravity vector
- $\boldsymbol{\tau}$: Vector of joint torques
- $\mathbf{F}$: Force vector
- $\mathbf{T}$: Torque vector

## Learning and Estimation

- $\mathbf{X}$: Input data matrix
- $\mathbf{Y}$: Output data matrix
- $\theta$: Vector of model parameters
- $\hat{y}$: Estimated/predicted value
- $\mathcal{L}$: Loss function
- $\nabla$: Gradient operator