import {vec3, vec4} from 'gl-matrix';
import Drawable from '../rendering/gl/Drawable';
import {gl} from '../globals';

class Cube extends Drawable {
  indices: Uint32Array;
  positions: Float32Array;
  normals: Float32Array;
  center: vec4;

  constructor(center: vec3) {
    super(); // Call the constructor of the super class. This is required.
    this.center = vec4.fromValues(center[0], center[1], center[2], 1);
  }

  create() {
    // A cube is 6 faces, each a quad of 4 vertices with a shared face normal.
    // Positions are listed per-face (not shared across faces, 24 total) so
    // each vertex can have the correct flat normal for its face.
    this.positions = new Float32Array([
      // +X face
      1, -1, -1, 1,   1, 1, -1, 1,   1, 1, 1, 1,   1, -1, 1, 1,
      // -X face
      -1, -1, 1, 1,   -1, 1, 1, 1,   -1, 1, -1, 1,   -1, -1, -1, 1,
      // +Y face
      -1, 1, -1, 1,   -1, 1, 1, 1,   1, 1, 1, 1,   1, 1, -1, 1,
      // -Y face
      -1, -1, 1, 1,   -1, -1, -1, 1,   1, -1, -1, 1,   1, -1, 1, 1,
      // +Z face
      -1, -1, 1, 1,   1, -1, 1, 1,   1, 1, 1, 1,   -1, 1, 1, 1,
      // -Z face
      1, -1, -1, 1,   -1, -1, -1, 1,   -1, 1, -1, 1,   1, 1, -1, 1,
    ]);

    this.normals = new Float32Array([
      1, 0, 0, 0,   1, 0, 0, 0,   1, 0, 0, 0,   1, 0, 0, 0,
      -1, 0, 0, 0,   -1, 0, 0, 0,   -1, 0, 0, 0,   -1, 0, 0, 0,
      0, 1, 0, 0,   0, 1, 0, 0,   0, 1, 0, 0,   0, 1, 0, 0,
      0, -1, 0, 0,   0, -1, 0, 0,   0, -1, 0, 0,   0, -1, 0, 0,
      0, 0, 1, 0,   0, 0, 1, 0,   0, 0, 1, 0,   0, 0, 1, 0,
      0, 0, -1, 0,   0, 0, -1, 0,   0, 0, -1, 0,   0, 0, -1, 0,
    ]);

    // Offset each face's 4 positions by the cube's center.
    for (let i = 0; i < this.positions.length; i += 4) {
      this.positions[i] += this.center[0];
      this.positions[i + 1] += this.center[1];
      this.positions[i + 2] += this.center[2];
    }

    // Two triangles per face, for 6 faces.
    this.indices = new Uint32Array([
      0, 1, 2,      0, 2, 3,       // +X
      4, 5, 6,      4, 6, 7,       // -X
      8, 9, 10,     8, 10, 11,     // +Y
      12, 13, 14,   12, 14, 15,    // -Y
      16, 17, 18,   16, 18, 19,    // +Z
      20, 21, 22,   20, 22, 23,    // -Z
    ]);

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
