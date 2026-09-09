# HW 0: Intro to Javascript and WebGL


**Live demo: https://566-hw0.tonyxtian.com**

![Screenshot of the running project: a Lambert-shaded icosphere above a cube rendered with animated 3D Perlin noise](image.png)

## Project Description

A WebGL2 / TypeScript scene with two objects that share a camera but not a
material. The icosphere on top uses the base code's plain Lambert shader as a
control. The cube below it is the actual assignment: its geometry is generated
from scratch, its surface color comes from 3D Perlin noise evaluated in the
fragment shader, and its vertices are displaced by trigonometric functions of
position and time in the vertex shader, so it twists and ripples continuously.

Both the noise and the deformation are driven by an incrementing tick counter in
`main.ts` that is uploaded to the shader as `u_Time` every frame.

### Cube geometry

`src/geometry/Cube.ts` builds the cube as **24 vertices and 36 indices** rather
than the 8 corners the shape geometrically has. Normals are a per-vertex
attribute and each corner is shared by three faces pointing three different
directions, so each corner is duplicated once per face it touches. Using only 8
vertices would force one averaged normal per corner and shade the cube like a
lumpy sphere instead of six flat faces.

### Custom fragment shader — 3D Perlin noise

`src/shaders/perlin-frag.glsl` implements Perlin noise in the surflet
formulation:

- `random3` hashes a lattice point to a pseudo-random gradient using the
  `fract(sin(dot(...)))` trick, since GLSL has no `rand()`.
- `surflet` returns one lattice corner's contribution: the dot product of that
  corner's random **gradient** with the vector from the corner to the sample
  point, faded by the quintic falloff `1 - 6t^5 + 15t^4 - 10t^3`. That
  polynomial's first and second derivatives are both zero at `t = 1`, which is
  what keeps cell boundaries from showing as grid-aligned creases.
- `perlin3D` sums the **8** corners of the containing cell — the 3D case, versus
  4 corners in the 2D version from the slides.
- `fbm` stacks 4 octaves, each at double frequency and half amplitude.
- The FBM is then **domain warped**: a vector of Perlin noise displaces the point
  at which the main FBM is sampled. Warping the input rather than the output is
  what bends isotropic blobs into stretched, swirling filaments, and pushing
  `u_Time` through the warp is what animates them.

The noise value drives a three-stop color ramp built from the dat.GUI color plus
emissive veins along the `n = 0.5` iso-surface. Because the noise is sampled at
the **object-space** fragment position, it behaves as a solid texture carved out
of a volume — which is why the veins run continuously across the cube's edges
instead of stopping at each face the way 2D noise on per-face UVs would.

One detail worth recording: the textbook `n * 0.5 + 0.5` remap is wrong for this
noise. Sampled empirically, 4-octave FBM here only spans about `[-0.43, 0.43]`,
so that remap compresses everything into `[0.30, 0.74]` and looks washed out. A
gain of `2.0` makes the 1st-to-99th percentile fill `[0, 1]` instead.

### Custom vertex shader — trigonometric deformation

`src/shaders/perlin-vert.glsl` displaces every vertex through a `deform(p, t)`
function combining two trigonometric terms:

- a **twist** about the Y axis whose angle is `u_Twist * sin(1.5*p.y + 0.8*t)`.
  A rotation is rigid, so this bends the cube without inflating it.
- three **travelling sine waves**, one per output axis, each driven by a
  *different* input axis (`x += sin(2.3*p.y + 1.7t)`, and so on). Cross-coupling
  the axes is what makes the motion non-uniform — the surface shears and ripples
  rather than merely breathing in and out, which is all you get when each axis is
  driven by itself.

Two things this shader is deliberately careful about:

**The displacement is a function of position only, never of the normal.** The
obvious implementation pushes each vertex along its normal, and on this mesh that
tears the cube apart: each corner exists as three copies carrying three different
face normals, so the copies travel in three different directions and every edge
splits open. Depending only on position guarantees all three copies of a corner
receive an identical offset and the mesh stays sealed.

**Normals are recomputed to match the deformed surface.** Moving vertices while
leaving their normals stale makes the shape move while its shading stays frozen,
which reads as a texture sliding over a static object. There is no analytic
normal available, so the shader takes one by finite differences: it steps a small
distance along two directions in the original tangent plane, pushes both through
the same deformation, and crosses the resulting edge vectors. With `amplitude`
and `twist` both at zero this collapses back to exactly `vs_Nor`.

### Interactive controls (dat.GUI)

| Control | Effect |
| --- | --- |
| `tesselations` | Subdivision level of the Lambert icosphere |
| `Load Scene` | Rebuilds the scene's geometry |
| `colorR` / `colorG` / `colorB` | Sets `u_Color`, which tints both objects and drives the noise color ramp |
| `noiseScale` | How many Perlin cells span the cube |
| `amplitude` | Strength of the sine ripple in the vertex shader |
| `twist` | Strength of the twist about the Y axis |

### Running it locally

```
npm install
npm run dev     # then open http://localhost:5660
```

`npm run build` type-checks with `tsc --noEmit` and bundles to `dist/`.

---

# Base assignment README

## Objective
- Check that the tools and build configuration we will be using for the class works.
- Start learning Typescript and WebGL2
- Practice implementing noise

## Forking the Code
Rather than cloning the homework repository, please __fork__ the code into your own repository using the `Fork` button in the upper-right hand corner of the Github UI. This will enable you to have your own personal repository copy of the code, and let you make a live demo (described later in this document).

## Running the Code

1. [Install Node.js](https://nodejs.org/en/download/) (the current LTS release). Node.js is a JavaScript runtime. It basically allows you to run JavaScript when not in a browser. For our purposes, this is not necessary. The important part is that with it comes `npm`, the Node Package Manager. This allows us to easily declare and install external dependencies such as [dat.GUI](https://workshop.chromeexperiments.com/examples/gui/#1--Basic-Usage), and [glMatrix](http://glmatrix.net/).

2. Using a command terminal, run `npm install` in the root directory of your project. This will download all of those dependencies. On Windows, you may encounter an error message telling you that running scripts is disabled on your system (common if you've not used the command prompt on your computer before). To fix this, run this command: `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned`

3. Do either of the following (but we highly recommend the first one for reasons we will explain later).

    a. Run `npm run dev` (or `npm start`) and then go to `localhost:5660` in your web browser

    b. Run `npm run build` and then run `npm run preview` to serve the built `dist/` folder locally

4. A successfully built and run base code should produce the scene shown below. Note: This project was only tested in the Chrome web browser; rendering issues may occur with other browsers.
![](base_render.png)

## Module Bundling
One of the most important dependencies of our projects is [Vite](https://vite.dev/guide/). Vite is a dev server and module bundler which allows us to write code in separate files and use `import`s and `export`s to load classes and functions from other files. It also allows us to preprocess code before compiling to a single bundle. We will be using [Typescript](https://www.typescriptlang.org/docs/home.html) for our WebGL assignments in this course, which is Javascript augmented with type annotations. Vite converts Typescript files to Javascript on the fly during development and bundles/type-checks everything when you run `npm run build`. Read more about Javascript modules in the resources section below.

## Developing Your Code
All of the TypeScript code you will be editing can be found within the `src` directory. The "main" file that gets executed when you load the page is `main.ts`, though you should read through the other files to understand how the shaders and geometry are set up. The reason that we highly suggest you run your project with `npm run dev` is that doing so will start a process that watches for any changes you make to your code. If it detects anything, it'll automatically rebuild the affected parts of your project and hot-refresh your browser window for you. If you do it the other way (`npm run build`), you'll need to re-run that command and then refresh your page every time you want to test something.

## Assignment Details
1. Take some time to go through the existing codebase so you can get an understanding of syntax and how the code is architected. Much of the code is designed to mirror the class structures used in CIS 4600's OpenGL assignments, so it should hopefully be somewhat familiar.
2. Take a look at the resources linked in the section below. Definitely read about Javascript modules and Typescript. The other links provide documentation for classes used in the code.
3. Add a `Cube` class that inherits from `Drawable` and at the very least implement a constructor and its `create` function. Then, add a `Cube` instance to the scene to be rendered.
4. Read the documentation for dat.GUI below. Update the existing GUI in `main.ts` with a parameter to alter the color passed to `u_Color` in the Lambert shader.
5. Write a custom fragment shader that implements FBM, Worley Noise, or Perlin Noise based on 3D inputs (as opposed to the 2D inputs in the slides). This noise must be used to modify your fragment color. If your custom shader is particularly interesting, you'll earn some bonus points.
6. Write a custom vertex shader that uses a trigonometric function (e.g. `sin`, `tan`) to non-uniformly modify your cube's vertex positions over time. This will necessitate instantiating an incrementing variable in your Typescript code that you pass to your shader every tick. Refer to the base code's methods of passing variables to shaders if you are unsure how to do so.
7. Feel free to update any of the files when writing your code. The implementation of the `OpenGLRenderer` is currently very simple.

## Making a Live Demo
When you push changes to the `master` branch of your repository on Github, a Github workflow will run automatically which builds your code with Vite and deploys it straight to GitHub Pages (no separate `gh-pages` branch involved). The configuration file which handles this is located at `.github/workflows/build-and-deploy.yml`. If you want to modify this, you can read more about workflows [here](https://docs.github.com/en/actions/reference/workflow-syntax-for-github-actions).

Before your first push, tell GitHub to serve Pages from Actions instead of a branch:

  1. Open the Settings tab of your repository in Github.

  2. Scroll down to the Pages tab of the Settings (in the table on the left).

  3. Under "Build and deployment" -> "Source", select **GitHub Actions**. You only need to do this once.

  4. Push (or re-push) to `master`. The workflow will build your project and deploy it automatically. The project should be visible at http://username.github.io/repo-name.

To check if everything is on the right track:

1. Go to the **Actions** tab of your repo and confirm the latest "Build and Deploy" run finished with a green checkmark (both the `build` and `deploy` jobs).

2. In the Settings tab, under Pages, make sure it says your site is published at some URL. Clicking the URL should show your live demo.

> **Note:** If the workflow fails on its very first run with an error about the `github-pages` environment not existing, that just means step 3 above (selecting "GitHub Actions" as the source) hasn't been done yet. Perform step 3, then re-run the failed workflow from the Actions tab.

## Submission
1. Create a pull request to this repository with your completed code.
2. Update README.md to contain a solid description of your project with a screenshot of some visuals, and a link to your live demo.
3. Submit the link to your pull request on Canvas, and add a comment to your submission with a hyperlink to your live demo.
4. Include a link to your live site.

## Resources
- Javascript modules https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Statements/import
- Typescript https://www.typescriptlang.org/docs/home.html
- dat.gui https://workshop.chromeexperiments.com/examples/gui/
- glMatrix http://glmatrix.net/docs/
- WebGL
  - Interfaces https://developer.mozilla.org/en-US/docs/Web/API/WebGL_API
  - Types https://developer.mozilla.org/en-US/docs/Web/API/WebGL_API/Types
  - Constants https://developer.mozilla.org/en-US/docs/Web/API/WebGL_API/Constants