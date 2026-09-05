import {vec3, vec4} from 'gl-matrix';
import Drawable from '../rendering/gl/Drawable';
import {gl} from '../globals';

class Cube extends Drawable {
  indices: Uint32Array;
  positions: Float32Array;
  normals: Float32Array;
  center: vec4;
  uv: Float32Array;

  constructor(center: vec3) {
    super(); // Call the constructor of the super class. This is required.
    this.center = vec4.fromValues(center[0], center[1], center[2], 1);
  }

  create() {

    // 24 vertex cube (4 vertices per face, thus each face has its own set of normals/uvs)
    this.positions = new Float32Array([
      1,-1,-1, 1, 1,-1, 1, 1, 1, 1, 1, 1, 1, 1,-1, 1,
      -1,-1, 1, 1, -1,-1,-1, 1, -1, 1,-1, 1, -1, 1, 1, 1,
      -1, 1,-1, 1, 1, 1,-1, 1, 1, 1, 1, 1, -1, 1, 1, 1,
      -1,-1, 1, 1, 1,-1, 1, 1, 1,-1,-1, 1, -1,-1,-1, 1,
      -1,-1, 1, 1, -1, 1, 1, 1, 1, 1, 1, 1, 1,-1, 1, 1,
      1,-1,-1, 1, 1, 1,-1, 1, -1, 1,-1, 1, -1,-1,-1, 1,
    ]);

    this.normals = new Float32Array([
      1,0,0,0,  1,0,0,0,  1,0,0,0,  1,0,0,0,
      -1,0,0,0, -1,0,0,0, -1,0,0,0, -1,0,0,0,
      0,1,0,0,  0,1,0,0,  0,1,0,0,  0,1,0,0,
      0,-1,0,0, 0,-1,0,0, 0,-1,0,0, 0,-1,0,0, 
      0,0,1,0,  0,0,1,0,  0,0,1,0,  0,0,1,0,
      0,0,-1,0, 0,0,-1,0, 0,0,-1,0, 0,0,-1,0,
    ]);

    this.uv = new Float32Array([
      0,0, 1,0, 1,1, 0,1,
      0,0, 1,0, 1,1, 0,1,
      0,0, 1,0, 1,1, 0,1,
      0,0, 1,0, 1,1, 0,1,
      0,0, 1,0, 1,1, 0,1, 
      0,0, 1,0, 1,1, 0,1,
    ]);

    // construct indices from each face
    let idx: number[] = [];
    for (let f = 0; f < 6; ++f)
    {
      let o = f * 4;
      idx.push(o, o+1, o+2,  o, o+2, o+3);
    }
    this.indices = new Uint32Array(idx);

    this.generateIdx();
    this.generatePos();
    this.generateNor();
    this.generateUV();

    this.count = this.indices.length;
    gl.bindBuffer(gl.ELEMENT_ARRAY_BUFFER, this.bufIdx);
    gl.bufferData(gl.ELEMENT_ARRAY_BUFFER, this.indices, gl.STATIC_DRAW);

    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufNor);
    gl.bufferData(gl.ARRAY_BUFFER, this.normals, gl.STATIC_DRAW);

    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufPos);
    gl.bufferData(gl.ARRAY_BUFFER, this.positions, gl.STATIC_DRAW);

    gl.bindBuffer(gl.ARRAY_BUFFER, this.bufUV);
    gl.bufferData(gl.ARRAY_BUFFER, this.uv, gl.STATIC_DRAW);

    console.log(`Created cube`);
  }
};

export default Cube;
