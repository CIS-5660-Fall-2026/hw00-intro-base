import { vec3 , vec4 } from 'gl-matrix';
import Drawable from '../rendering/gl/Drawable';
import { gl } from '../globals';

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

        this.indices = new Uint32Array([
            0, 1, 2,       2, 3, 0,         // front
            4, 5, 6,       6, 7, 4,         // back
            8, 9, 10,      10, 11, 8,       // top
            12, 13, 14,    14, 15, 12,      // bottom
            16, 17, 18,    18, 19, 16,      // right
            20, 21, 22,    22, 23, 20,      // left
        ]);

        this.normals = new Float32Array([
            0.0, 0.0, 1.0, 0.0,     0.0, 0.0, 1.0, 0.0,     0.0, 0.0, 1.0, 0.0,     0.0, 0.0, 1.0, 0.0,     // front
            1.0, 0.0, 0.0, 0.0,     1.0, 0.0, 0.0, 0.0,     1.0, 0.0, 0.0, 0.0,     1.0, 0.0, 0.0, 0.0,     // back
            0.0, 1.0, 0.0, 0.0,     0.0, 1.0, 0.0, 0.0,     0.0, 1.0, 0.0, 0.0,     0.0, 1.0, 0.0, 0.0,     // top
            -1.0, 0.0, 0.0, 0.0,    -1.0, 0.0, 0.0, 0.0,    -1.0, 0.0, 0.0, 0.0,    -1.0, 0.0, 0.0, 0.0,    // bottom
            0.0, -1.0, 0.0, 0.0,    0.0, -1.0, 0.0, 0.0,    0.0, -1.0, 0.0, 0.0,    0.0, -1.0, 0.0, 0.0,    // right
            0.0, 0.0, -1.0, 0.0,    0.0, 0.0, -1.0, 0.0,    0.0, 0.0, -1.0, 0.0,    0.0, 0.0, -1.0, 0.0,    // left
        ]);

        this.positions = new Float32Array([
           1.0, 1.0, 1.0, 1.0,          -1.0, 1.0, 1.0, 1.0,        -1.0, -1.0, 1.0, 1.0,       1.0, -1.0, 1.0, 1.0,    // front
           1.0, 1.0, 1.0, 1.0,          1.0, -1.0, 1.0, 1.0,        1.0, -1.0, -1.0, 1.0,       1.0, 1.0, -1.0, 1.0,    // back
           1.0, 1.0, 1.0, 1.0,          1.0, 1.0, -1.0, 1.0,        -1.0, 1.0, -1.0, 1.0,       -1.0, 1.0, 1.0, 1.0,    // top
           -1.0, 1.0, 1.0, 1.0,         -1.0, 1.0, -1.0, 1.0,       -1.0, -1.0, -1.0, 1.0,      -1.0, -1.0, 1.0,1.0,    // bottom
           -1.0, -1.0, -1.0, 1.0,       1.0, -1.0, -1.0, 1.0,       1.0, -1.0, 1.0, 1.0,        -1.0, -1.0, 1.0, 1.0,   // right
           -1.0, 1.0, -1.0, 1.0,        1.0, 1.0, -1.0, 1.0,        1.0, -1.0, -1.0, 1.0,       -1.0, -1.0, -1.0, 1.0,  // left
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