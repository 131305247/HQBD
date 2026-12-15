Complete the provided partial SystemVerilog code named `image_rotate`, which implements a module for rotating an input image matrix based on a specified rotation angle. Below are the specifications for the incomplete parts of the module.

---

## Module Specifications

The module operates as a **combinational design** and directly computes the rotated output based on the input matrix and the specified rotation angle. All rotations are performed in **clockwise directions**.

### Padding Logic
- Implement logic to create a square `padded_image` from the input image:
  - Copy elements from `image_in` into the the bottom-right portion of a square matrix (`padded_image`) with dimensions (`OUT_ROW` x `OUT_COL`), while filling the top rows and left columns with zeros. 
- **Purpose of Padding**:
  - Padding ensures that non-square input matrices can be transformed into square matrices, simplifying the application of rotation operations such as transpose and reverse. 

### Transpose Logic
- Implement logic to transpose the `padded_image`:
  - Swap rows and columns to generate `transposed_image`.

### Rotation Logic
- Implement logic for different rotation angles as specified in the `rotation_angle` input:
  - **90° (`00`)**: Use `transposed_image` and reverse rows to rotate the image 90° clockwise.
  - **180° (`01`)**: Reverse rows and columns using `padded_image` to rotate the image 180° clockwise.
  - **270° (`10`)**: Use `transposed_image` and reverse columns to rotate the image 270° clockwise.
  - **No Rotation (`11`)**: Pass through the `padded_image`.

---

## Notes
1. Do not modify sections of the code already provided.
2. Ensure clarity, correctness, and adherence to the specified parameterization.

```
module image_rotate #(
  parameter IN_ROW     = 4                                  , // Number of rows in input matrix
  parameter IN_COL     = 4                                  , // Number of columns in input matrix
  parameter OUT_ROW    = (IN_ROW > IN_COL) ? IN_ROW : IN_COL, // Output rows after padding
  parameter OUT_COL    = (IN_ROW > IN_COL) ? IN_ROW : IN_COL, // Output columns after padding
  parameter DATA_WIDTH = 8                                    // Bit-width of data
) (
  input  logic [                             1:0] rotation_angle, // Rotation angle (00: 90°, 01: 180°, 10: 270°, 11: No Rotation)
  input  logic [  (IN_ROW*IN_COL*DATA_WIDTH)-1:0] image_in      , // Flattened input image
  output logic [(OUT_ROW*OUT_COL*DATA_WIDTH)-1:0] image_out       // Flattened output image
);

  logic [(OUT_ROW*OUT_COL*DATA_WIDTH)-1:0] padded_image    ; // Padded square image
  logic [(OUT_ROW*OUT_COL*DATA_WIDTH)-1:0] transposed_image; // Transposed square image

  genvar pad_row, pad_col, trans_row, trans_col, rot_row, rot_col;

   // Insert code here for padded image


  generate
    for (trans_row = 0; trans_row < OUT_ROW; trans_row++) begin: trans_row_block
      for (trans_col = 0; trans_col < OUT_COL; trans_col++) begin: trans_col_block
        // Insert code here for transposed image
      end
    end
  endgenerate

   

  // Insert code here for output logic

endmodule


## Output format

You have no tools. Return the complete final content of every requested file. Use this exact shape for each file and nothing else:

### FILE: <relative/path>
```systemverilog
<complete file content>
```
