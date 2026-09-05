**University of Pennsylvania, CIS 5660: Procedural Graphics,
Homework 0**

* Bryce Joseph
* [Website](https://brycejo.com/), [LinkedIn](https://www.linkedin.com/in/brycejoseph/), [GitHub](https://github.com/brycej217)
* Tested on: Windows 11, Intel(R) CORE(TM) Ultra 9 275HX @ 2.70GHz 32.0GB, NVIDIA GeFORCE RTX 5080 Laptop GPU 16384MB

# CIS 5660 Homework 0
![](images/gif.gif)
![](images/splash.png)

These are some gifs and screenshots of my homework 0.

# Live Demo
Click [this link](https://brycej217.github.io/hw00-intro-base/) to be taken to a live demo.

# Custom Fragment Shader
The custom fragment shader implemented a 3D Perlin noise with some elements taken from the improved Perlin noise algorithm. Thank you to this [article](https://adrianb.io/2014/08/09/perlinnoise.html) for algorithm details.

# Custom Vertex Shader
The vertex shader is a simple implementation of which essentially offsets the vertices away from the origin of the cube based on time.
```
// has each vertex oscillating along the vector from it to the origin of the cube 
vec4 modifyPosition(vec4 p)
{
    vec3 dir = normalize(p.xyz);

    float freq = 2.0 + dot(p.xyz, vec3(1.3, 1.7, 2.3)); // essentially hash each vertex to its own frequency

    float offset = sin(0.3 * u_t * freq) * 0.3;
    p.xyz += dir * offset; // add offset to vertex
    return p;
}
```