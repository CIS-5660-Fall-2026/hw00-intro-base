import {vec3, vec4} from 'gl-matrix';
import Stats from 'stats-js';
import * as DAT from 'dat.gui';
import Cube from './geometry/Cube';
import Icosphere from './geometry/Icosphere';
import Square from './geometry/Square';
import OpenGLRenderer from './rendering/gl/OpenGLRenderer';
import Camera from './Camera';
import {setGL} from './globals';
import ShaderProgram, {Shader} from './rendering/gl/ShaderProgram';

import lambertVertSource from './shaders/lambert-vert.glsl?raw';
import lambertFragSource from './shaders/lambert-frag.glsl?raw';
import waterVertSource from './shaders/water-vert.glsl?raw';
import waterFragSource from './shaders/water-frag.glsl?raw';

// Define an object with application parameters and button callbacks
// This will be referred to by dat.GUI's functions that add GUI elements.
const controls = {
  tesselations: 3,
  u_scale: 4.0,
  v_scale: 4.0,
  w_scale: 8.0,
  vertex_x_scale: 0.1,
  vertex_y_scale: 0.1,
  vertex_z_scale: 0.1,
  toon_threshold_1: 0.4,
  toon_threshold_2: 0.50,
  toon_threshold_3: 0.6,
  toon_level_1: 0.25,
  toon_level_2: 0.40,
  toon_level_3: 0.65,
  toon_level_4: 1.00,
  'Load Scene': loadScene, // A function pointer, essentially
};

let icosphere: Icosphere;
let square: Square;
let cube: Cube;
let prevTesselations: number = 5;

function loadScene() {
  cube = new Cube(vec3.fromValues(0, 0, 0));
  cube.create();
  icosphere = new Icosphere(vec3.fromValues(0, 0, 0), 1, controls.tesselations);
  icosphere.create();
  square = new Square(vec3.fromValues(0, 0, 0));
  square.create();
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
  gui.add(controls, 'u_scale', 0.1, 10.0).step(0.1);
  gui.add(controls, 'v_scale', 0.1, 10.0).step(0.1);
  gui.add(controls, 'w_scale', 0.1, 10.0).step(0.1);
  gui.add(controls, 'vertex_x_scale', 0.0, 1.0).step(0.01);
  gui.add(controls, 'vertex_y_scale', 0.0, 1.0).step(0.01);
  gui.add(controls, 'vertex_z_scale', 0.0, 1.0).step(0.01);
  gui.add(controls, 'toon_threshold_1', 0.0, 1.0).step(0.01);
  gui.add(controls, 'toon_threshold_2', 0.0, 1.0).step(0.01);
  gui.add(controls, 'toon_threshold_3', 0.0, 1.0).step(0.01);
  gui.add(controls, 'toon_level_1', 0.0, 1.0).step(0.01);
  gui.add(controls, 'toon_level_2', 0.0, 1.0).step(0.01);
  gui.add(controls, 'toon_level_3', 0.0, 1.0).step(0.01);
  gui.add(controls, 'toon_level_4', 0.0, 1.0).step(0.01);
  gui.add(controls, 'Load Scene');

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

  const water = new ShaderProgram([
    new Shader(gl.VERTEX_SHADER, waterVertSource),
    new Shader(gl.FRAGMENT_SHADER, waterFragSource),
  ]);
  const waterScale = vec3.create();
  const vertexScale = vec3.create();
  const toonThresholds = vec3.create();
  const toonLevels = vec4.create();
  const sortedToonThresholds = [0.0, 0.0, 0.0];

  let previousTime = performance.now();
  let elapsedTime = 0.0;

  // This function will be called every frame
  function tick() {
    const currentTime = performance.now();
    const dt = (currentTime - previousTime) / 1000.0;
    previousTime = currentTime;
    elapsedTime += dt;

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
    water.setTime(elapsedTime);
    vec3.set(waterScale, controls.u_scale, controls.v_scale, controls.w_scale);
    water.setScale(waterScale);
    vec3.set(vertexScale, controls.vertex_x_scale, controls.vertex_y_scale, controls.vertex_z_scale);
    water.setVertexScale(vertexScale);
    sortedToonThresholds[0] = controls.toon_threshold_1;
    sortedToonThresholds[1] = controls.toon_threshold_2;
    sortedToonThresholds[2] = controls.toon_threshold_3;
    sortedToonThresholds.sort((a, b) => a - b);
    vec3.set(toonThresholds, sortedToonThresholds[0], sortedToonThresholds[1], sortedToonThresholds[2]);
    vec4.set(toonLevels, controls.toon_level_1, controls.toon_level_2, controls.toon_level_3, controls.toon_level_4);
    water.setToonThresholds(toonThresholds);
    water.setToonLevels(toonLevels);
    renderer.render(camera, water, [
      cube,
      // icosphere,
      // square,
    ]);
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
