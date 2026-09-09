import {vec3, vec4} from 'gl-matrix';
import Stats from 'stats-js';
import * as DAT from 'dat.gui';
import Icosphere from './geometry/Icosphere';
import Square from './geometry/Square';
import Cube from './geometry/Cube';
import OpenGLRenderer from './rendering/gl/OpenGLRenderer';
import Camera from './Camera';
import {setGL} from './globals';
import ShaderProgram, {Shader} from './rendering/gl/ShaderProgram';

import lambertVertSource from './shaders/lambert-vert.glsl?raw';
import lambertFragSource from './shaders/lambert-frag.glsl?raw';
import perlinVertSource from './shaders/perlin-vert.glsl?raw';
import perlinFragSource from './shaders/perlin-frag.glsl?raw';


// Define an object with application parameters and button callbacks
// This will be referred to by dat.GUI's functions that add GUI elements.
const controls = {
  tesselations: 5,
  'Load Scene': loadScene, // A function pointer, essentially
  colorR: 255,
  colorG: 0,
  colorB: 0,
  noiseScale: 2.0,
  amplitude: 0.15,
  twist: 0.5,
};

let icosphere: Icosphere;
let square: Square;
let cube: Cube;
let prevTesselations: number = 5;
// Incremented once per frame and handed to the noise shader as u_Time, which
// is what animates the domain warping.
let time: number = 0;

function loadScene() {
  icosphere = new Icosphere(vec3.fromValues(0, 2, 0), 1, controls.tesselations);
  icosphere.create();
  square = new Square(vec3.fromValues(0, 0, 0));
  square.create();
  cube = new Cube(vec3.fromValues(0, 0, 0));
  cube.create();
}

function main() {
  // Initial display for framerate
  const stats = Stats();
  stats.setMode(0);
  stats.domElement.style.position = 'absolute';
  stats.domElement.style.left = '0px';
  stats.domElement.style.top = '0px';
  document.body.appendChild(stats.domElement);

  // Add controls to the gui
  const gui = new DAT.GUI();
  gui.add(controls, 'tesselations', 0, 8).step(1);
  gui.add(controls, 'Load Scene');
  gui.add(controls, 'colorR', 0, 255).step(1);
  gui.add(controls, 'colorG', 0, 255).step(1);
  gui.add(controls, 'colorB', 0, 255).step(1);
  gui.add(controls, 'noiseScale', 0.5, 8).step(0.1);
  gui.add(controls, 'amplitude', 0, 0.5).step(0.01);
  gui.add(controls, 'twist', 0, 2).step(0.05);

  // get canvas and webgl context
  const canvas = <HTMLCanvasElement> document.getElementById('canvas');
  const gl = <WebGL2RenderingContext> canvas.getContext('webgl2');
  if (!gl) {
    alert('WebGL 2 not supported!');
  }
  // `setGL` is a function imported above which sets the value of `gl` in the `globals.ts` module.
  // Later, we can import `gl` from `globals.ts` to access it
  setGL(gl);

  // Initial call to load scene
  loadScene();

  const camera = new Camera(vec3.fromValues(0, 0, 5), vec3.fromValues(0, 0, 0));

  const renderer = new OpenGLRenderer(canvas);
  renderer.setClearColor(0.2, 0.2, 0.2, 1);
  gl.enable(gl.DEPTH_TEST);

  const lambert = new ShaderProgram([
    new Shader(gl.VERTEX_SHADER, lambertVertSource),
    new Shader(gl.FRAGMENT_SHADER, lambertFragSource),
  ]);

  // The custom 3D Perlin noise material (requirement 5)
  const perlin = new ShaderProgram([
    new Shader(gl.VERTEX_SHADER, perlinVertSource),
    new Shader(gl.FRAGMENT_SHADER, perlinFragSource),
  ]);

  // This function will be called every frame
  function tick() {
    camera.update();
    stats.begin();
    gl.viewport(0, 0, window.innerWidth, window.innerHeight);
    renderer.clear();
    if(controls.tesselations != prevTesselations)
    {
      prevTesselations = controls.tesselations;
      icosphere = new Icosphere(vec3.fromValues(0, 0, 0), 1, prevTesselations);
      icosphere.create();
    }
    const color = vec4.fromValues(controls.colorR / 255,
                                  controls.colorG / 255,
                                  controls.colorB / 255, 1);

    renderer.render(camera, lambert, [
      icosphere,
    //   square,
    ], color);

    // The cube gets the custom Perlin noise shader.
    time++;
    perlin.setTime(time);
    perlin.setNoiseScale(controls.noiseScale);
    perlin.setAmplitude(controls.amplitude);
    perlin.setTwist(controls.twist);
    renderer.render(camera, perlin, [
      cube,
    ], color);
    stats.end();

    // Tell the browser to call `tick` again whenever it renders a new frame
    requestAnimationFrame(tick);
  }

  window.addEventListener('resize', function() {
    renderer.setSize(window.innerWidth, window.innerHeight);
    camera.setAspectRatio(window.innerWidth / window.innerHeight);
    camera.updateProjectionMatrix();
  }, false);

  renderer.setSize(window.innerWidth, window.innerHeight);
  camera.setAspectRatio(window.innerWidth / window.innerHeight);
  camera.updateProjectionMatrix();

  // Start the render loop
  tick();
}

main();
