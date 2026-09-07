import {vec3, vec4} from 'gl-matrix';
import Drawable from '../rendering/gl/Drawable';
import {gl} from '../globals';

type Point3 = [number, number, number];
type Face = [Point3, Point3[]];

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
    // Default unit cube 1 * 1 * 1 in object space
    const h = 0.5;
    const indices: number[] = [];
    const positions: number[] = [];
    const normals: number[] = [];

    // Define the six faces of the cube, each with a normal and four corner points
    const faces: Face[] = [
      // normal, corners
      [[ 0, 0, 1], [[-h,-h, h], [ h,-h, h], [ h, h, h], [-h, h, h]]],
      [[ 0, 0,-1], [[ h,-h,-h], [-h,-h,-h], [-h, h,-h], [ h, h,-h]]],
      [[ 1, 0, 0], [[ h,-h, h], [ h,-h,-h], [ h, h,-h], [ h, h, h]]],
      [[-1, 0, 0], [[-h,-h,-h], [-h,-h, h], [-h, h, h], [-h, h,-h]]],
      [[ 0, 1, 0], [[-h, h, h], [ h, h, h], [ h, h,-h], [-h, h,-h]]],
      [[ 0,-1, 0], [[-h,-h,-h], [ h,-h,-h], [ h,-h, h], [-h,-h, h]]],
    ];

    for (const [normal, corners] of faces) {
      const base = positions.length / 4;

      for (const pos of corners) {
        positions.push(pos[0], pos[1], pos[2], 1);
        normals.push(normal[0], normal[1], normal[2], 0);
      }

      indices.push(
        base, base + 1, base + 2,
        base, base + 2, base + 3
      );
    }

    this.indices = new Uint32Array(indices);
    this.positions = new Float32Array(positions);
    this.normals = new Float32Array(normals);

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

    console.log(`Created Cube`);
  }
};

export default Cube;
