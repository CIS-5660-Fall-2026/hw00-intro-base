# HW 0: Intro to Javascript and WebGL

This project is an interactive WebGL 2 demo created for CIS 5660. It renders a custom cube with animated vertex deformation and a procedural, lava-like surface generated entirely in GLSL.

## Live Demo

[View live demo](https://codfish3.github.io/hw00-intro-base/)

## Preview

<p align="center">
  <img src="preview1.png" width="32%" />
  <img src="preview2.png" width="32%" />
  <img src="preview3.png" width="32%" />
</p>

## Project Description

I implemented a custom `Cube` class that inherits from `Drawable`. The cube is constructed using 24 vertices and 36 indices. Each face uses four independent vertices so that it can have a constant face normal and produce flat Lambert shading.

The fragment shader generates three-dimensional value noise using the cube's object-space position. Multiple octaves of noise are combined to create fractal Brownian motion (FBM). I extended the basic FBM effect with two-stage domain warping, which produces a more organic, flowing  pattern.

The procedural pattern blends a dark base color, a user-selected main color, and bright emissive highlights to create a lava-like appearance. Lambert diffuse lighting is applied so that the material still responds to the scene's light source.

The vertex shader receives an incrementing `u_Time` uniform from the TypeScript application. Sine and cosine functions modify the cube's X and Z vertex positions over time, creating a continuous non-uniform deformation.

## Controls

- Drag the mouse to orbit the camera.
- Use the scroll wheel to zoom.
- Use the `color` control to change the procedural material's main color.
- Use `Load Scene` to recreate the scene geometry.
