import {vec3, vec4} from 'gl-matrix';
import Drawable from '../rendering/gl/Drawable';
import {gl} from '../globals';

const FACES = [
  {nor: [ 0,  0,  1], corners: [[-1, -1,  1], [ 1, -1,  1], [ 1,  1,  1], [-1,  1,  1]]}, // +Z
  {nor: [ 0,  0, -1], corners: [[ 1, -1, -1], [-1, -1, -1], [-1,  1, -1], [ 1,  1, -1]]}, // -Z
  {nor: [ 1,  0,  0], corners: [[ 1, -1,  1], [ 1, -1, -1], [ 1,  1, -1], [ 1,  1,  1]]}, // +X
  {nor: [-1,  0,  0], corners: [[-1, -1, -1], [-1, -1,  1], [-1,  1,  1], [-1,  1, -1]]}, // -X
  {nor: [ 0,  1,  0], corners: [[-1,  1,  1], [ 1,  1,  1], [ 1,  1, -1], [-1,  1, -1]]}, // +Y
  {nor: [ 0, -1,  0], corners: [[-1, -1, -1], [ 1, -1, -1], [ 1, -1,  1], [-1, -1,  1]]}, // -Y
];

class Cube extends Drawable {
  indices: Uint32Array;
  positions: Float32Array;
  normals: Float32Array;
  center: vec4;

  constructor(center: vec3) {
    super(); 
    this.center = vec4.fromValues(center[0], center[1], center[2], 1);
  }

  create() {

  const indices: number[] = [];
  const positions: number[] = [];
  const normals: number[] = [];

  for (let i = 0; i < FACES.length; i++) {
    const face = FACES[i];

    for (const corner of face.corners) {
      // w = 1: a position is a point, so the model matrix should translate it
      positions.push(this.center[0] + corner[0],
                     this.center[1] + corner[1],
                     this.center[2] + corner[2],
                     1);
      // w = 0: a normal is a direction, so it must be rotated but not translated
      normals.push(face.nor[0], face.nor[1], face.nor[2], 0);
    }

    // Two triangles per face, sharing the corner-0-to-corner-2 diagonal.
    // Face i occupies vertices 4i through 4i + 3.
    const v = 4 * i;
    indices.push(v, v + 1, v + 2,
                 v, v + 2, v + 3);
  }

  this.indices = new Uint32Array(indices);
  this.normals = new Float32Array(normals);
  this.positions = new Float32Array(positions);

    this.generateIdx();
    this.generatePos();
    this.generateNor();

    this.count = this.indices.length;
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, this.bufIdx);
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, this.indices, gl.STATIC_DRAW);

    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufNor);
    gl.bufferData(gl.ARRAY_BUFFER, this.normals, gl.STATIC_DRAW);

    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufPos);
    gl.bufferData(gl.ARRAY_BUFFER, this.positions, gl.STATIC_DRAW);

    console.log(`Created cube`);
  }
};

export default Cube;
