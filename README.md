# HW 0: Intro to Javascript and WebGL

I implemented an eccentric-looking "storm-eye" cube. The color of the cube can be changed via the control panel at the top right. To achieve the visual effect, I implemented both 3D Worley noise and Perlin noise. I convolved the two noise functions in various ways to distort the fragment position and used the results to determine the final material color. The Worley noise primarily controls where the "storm's eyes" appear on the cube, while the Perlin noise adds another layer of randomness to the exact shapes and hues of the patterns. In my custom vertex shader, I used simple sin waves to make the vertices of the cube oscillate, and this "breathing" effect makes the cube look even more bizarre.

## Live Demo & Screenshots

https://ziqiu-wang.github.io/hw00-intro-base/


![](white.png)
![](blue.png)
