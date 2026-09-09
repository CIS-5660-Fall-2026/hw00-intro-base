import {vec3, vec4} from 'gl-matrix';
import Drawable from '../rendering/gl/Drawable';
import {gl} from '../globals';

class Cube extends Drawable {
    indices: Uint32Array;
    positions: Float32Array;
    normals: Float32Array;
    center: vec4;

    constructor(center: vec3, public width: number) {
        super(); // Call super class constructor
        this.center = vec4.fromValues(center[0], center[1], center[2], 1);
    }

    create(): void {
        const h = this.width / 2;
        const cx = this.center[0];
        const cy = this.center[1];
        const cz = this.center[2];

        // 24 verts: 6 faces x 4 points
        this.positions = new Float32Array([
            cx - h, cy + h, cz + h, 1, // top face
            cx + h, cy + h, cz + h, 1,
            cx + h, cy + h, cz - h, 1,
            cx - h, cy + h, cz - h, 1,

            cx + h, cy - h, cz - h, 1, // back face
            cx - h, cy - h, cz - h, 1,
            cx - h, cy + h, cz - h, 1,
            cx + h, cy + h, cz - h, 1,

            cx + h, cy - h, cz + h, 1, // right face
            cx + h, cy - h, cz - h, 1,
            cx + h, cy + h, cz - h, 1,
            cx + h, cy + h, cz + h, 1,

            cx - h, cy - h, cz + h, 1, // front face
            cx + h, cy - h, cz + h, 1,
            cx + h, cy + h, cz + h, 1,
            cx - h, cy + h, cz + h, 1,

            cx - h, cy - h, cz - h, 1, // left face
            cx - h, cy - h, cz + h, 1,
            cx - h, cy + h, cz + h, 1,
            cx - h, cy + h, cz - h, 1,

            cx - h, cy - h, cz - h, 1, // bot face
            cx + h, cy - h, cz - h, 1,
            cx + h, cy - h, cz + h, 1,
            cx - h, cy - h, cz + h, 1,
        ]);

        this.normals = new Float32Array([
             0,  1,  0,  0, // top face
             0,  1,  0,  0,
             0,  1,  0,  0,
             0,  1,  0,  0,
 
             0,  0, -1,  0, // back face
             0,  0, -1,  0,
             0,  0, -1,  0,
             0,  0, -1,  0,
 
             1,  0,  0,  0, // right face
             1,  0,  0,  0,
             1,  0,  0,  0,
             1,  0,  0,  0,
 
             0,  0,  1,  0, // front face
             0,  0,  1,  0,
             0,  0,  1,  0,
             0,  0,  1,  0,
 
            -1,  0,  0,  0, // left face
            -1,  0,  0,  0,
            -1,  0,  0,  0,
            -1,  0,  0,  0,
 
             0, -1,  0,  0, // bot face
             0, -1,  0,  0,
             0, -1,  0,  0,
             0, -1,  0,  0,
        ]);

        this.indices = new Uint32Array([
             0,  1,  2, // top face
             0,  2,  3, 
             4,  5,  6, // back face
             4,  6,  7, 
             8,  9, 10, // right face
             8, 10, 11, 
            12, 13, 14, // front face
            12, 14, 15, 
            16, 17, 18, // left face
            16, 18, 19, 
            20, 21, 22, // bot face
            20, 22, 23, 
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
