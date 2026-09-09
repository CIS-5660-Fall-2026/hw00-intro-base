import {vec3, vec4} from 'gl-matrix';
import Drawable from '../rendering/gl/Drawable';
import {gl} from '../globals';

class Cube extends Drawable {
  indices: Uint32Array;
  positions: Float32Array;
  normals: Float32Array;
  center: vec4;

  constructor(center: vec3) {
    super();  // Call the constructor of the super class. This is required.
    this.center = vec4.fromValues(center[0], center[1], center[2], 1);
  }

  create() {
    const x = this.center[0];
    const y = this.center[1];
    const z = this.center[2];

    this.positions = new Float32Array([
      //front 
      x - 1, y - 1, z + 1, 1,
      x + 1, y - 1, z + 1, 1,
      x + 1, y + 1, z + 1, 1,
      x - 1, y + 1, z + 1, 1,

      //back
      x + 1, y - 1, z - 1, 1,
      x - 1, y - 1, z - 1, 1,
      x - 1, y + 1, z - 1, 1,
      x + 1, y + 1, z - 1, 1,

      //right
      x + 1, y - 1, z + 1, 1,
      x + 1, y - 1, z - 1, 1,
      x + 1, y + 1, z - 1, 1,
      x + 1, y + 1, z + 1, 1,

      //left
      x - 1, y - 1, z - 1, 1,
      x - 1, y - 1, z + 1, 1,
      x - 1, y + 1, z + 1, 1,
      x - 1, y + 1, z - 1, 1,

      //top
      x - 1, y + 1, z + 1, 1,
      x + 1, y + 1, z + 1, 1,
      x + 1, y + 1, z - 1, 1,
      x - 1, y + 1, z - 1, 1,

      //bottom
      x - 1, y - 1, z - 1, 1,
      x + 1, y - 1, z - 1, 1,
      x + 1, y - 1, z + 1, 1,
      x - 1, y - 1, z + 1, 1,
    ]);

    this.normals = new Float32Array([
      //front
      0, 0, 1, 0,
      0, 0, 1, 0,
      0, 0, 1, 0,
      0, 0, 1, 0,

      //back
      0, 0, -1, 0,
      0, 0, -1, 0,
      0, 0, -1, 0,
      0, 0, -1, 0,

      //right
      1, 0, 0, 0,
      1, 0, 0, 0,
      1, 0, 0, 0,
      1, 0, 0, 0,

      //Left
      -1, 0, 0, 0,
      -1, 0, 0, 0,
      -1, 0, 0, 0,
      -1, 0, 0, 0,

      //top
      0, 1, 0, 0,
      0, 1, 0, 0,
      0, 1, 0, 0,
      0, 1, 0, 0,

      //bottom
      0, -1, 0, 0,
      0, -1, 0, 0,
      0, -1, 0, 0,
      0, -1, 0, 0,
    ]);

    this.indices = new Uint32Array([
      //front
      0, 1, 2,
      0, 2, 3,

      //back
      4, 5, 6,
      4, 6, 7,

      //right
      8, 9, 10,
      8, 10, 11,

      //left
      12, 13, 14,
      12, 14, 15,

      //top
      16, 17, 18,
      16, 18, 19,

      //bottom
      20, 21, 22,
      20, 22, 23,
    ]);

    this.generateIdx();
    this.generatePos();
    this.generateNor();

    this.count = this.indices.length;

    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, this.bufIdx);
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER,this.indices,gl.STATIC_DRAW);

    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufNor);
    gl.bufferData(
      gl.ARRAY_BUFFER,
      this.normals,
      gl.STATIC_DRAW
    );

    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufPos);
    gl.bufferData(
      gl.ARRAY_BUFFER,
      this.positions,
      gl.STATIC_DRAW
    );

  }
}

export default Cube;