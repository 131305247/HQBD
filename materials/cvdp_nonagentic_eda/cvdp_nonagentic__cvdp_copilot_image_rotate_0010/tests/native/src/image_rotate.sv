module image_rotate #(
  parameter IN_ROW     = 3                                  , // Number of rows in input matrix
  parameter IN_COL     = 2                                  , // Number of columns in input matrix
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

  // Step 1: Pad the input image into a square matrix
  always @(image_in, rotation_angle) begin
    for (int pad_row = 0; pad_row < OUT_ROW; pad_row++) begin: pad_row_block
      for (int pad_col = 0; pad_col < OUT_COL; pad_col++) begin: pad_col_block
        if ((pad_row < IN_ROW) && (pad_col < IN_COL)) begin
          // Copy input data into padded_image
          padded_image[((pad_row * OUT_COL) + pad_col) * DATA_WIDTH +: DATA_WIDTH] = image_in[(pad_row * IN_COL + pad_col) * DATA_WIDTH +: DATA_WIDTH];
        end else begin
          // Fill remaining positions with zeros
        `ifndef BUG_0
          padded_image[(pad_row * OUT_COL + pad_col) * DATA_WIDTH +: DATA_WIDTH] = '0;
        `else 
          padded_image[(pad_row * OUT_COL + pad_col) * DATA_WIDTH +: DATA_WIDTH] = '1;
        `endif
        end
      end
    end
  end

  // Step 2: Transpose the padded image
  always @* begin
    for (int trans_row = 0; trans_row < OUT_ROW; trans_row++) begin: trans_row_block
      for (int trans_col = 0; trans_col < OUT_COL; trans_col++) begin: trans_col_block
        // Transpose logic: Swap rows and columns
      `ifndef BUG_1
        transposed_image[(trans_col * OUT_ROW + trans_row) * DATA_WIDTH +: DATA_WIDTH] = padded_image[(trans_row * OUT_COL + trans_col) * DATA_WIDTH +: DATA_WIDTH];
      `else     
        transposed_image[(trans_row * OUT_COL + trans_col) * DATA_WIDTH +: DATA_WIDTH] = padded_image[(trans_row * OUT_COL + trans_col) * DATA_WIDTH +: DATA_WIDTH];
      `endif
      end
    end
  end

  // Step 3: Apply rotation logic
  always @* begin
    for (int rot_row = 0; rot_row < OUT_ROW; rot_row++) begin: rot_row_block
      for (int rot_col = 0; rot_col < OUT_COL; rot_col++) begin: rot_col_block
        case (rotation_angle)
          // 90° Clockwise: Transpose + Reverse Rows
        `ifndef BUG_2
          2'b00: image_out[(rot_row * OUT_COL + rot_col) * DATA_WIDTH +: DATA_WIDTH] = transposed_image[(rot_row * OUT_COL + (OUT_COL-1-rot_col)) * DATA_WIDTH +: DATA_WIDTH];
        `else
          2'b00: image_out[(rot_row * OUT_COL + rot_col) * DATA_WIDTH +: DATA_WIDTH] = padded_image[(rot_row * OUT_COL + (OUT_COL-1-rot_col)) * DATA_WIDTH +: DATA_WIDTH];
        `endif

          // 180° Clockwise: Reverse Rows and Columns
          2'b01: image_out[(rot_row * OUT_COL + rot_col) * DATA_WIDTH +: DATA_WIDTH] = padded_image[((OUT_ROW-1-rot_row) * OUT_COL + (OUT_COL-1-rot_col)) * DATA_WIDTH +: DATA_WIDTH];

          // 270° Clockwise: Transpose + Reverse Columns
          2'b10: image_out[(rot_row * OUT_COL + rot_col) * DATA_WIDTH +: DATA_WIDTH] = transposed_image[((OUT_ROW-1-rot_row) * OUT_COL + rot_col) * DATA_WIDTH +: DATA_WIDTH];

          // No Rotation (Pass-through)
          default: image_out[(rot_row * OUT_COL + rot_col) * DATA_WIDTH +: DATA_WIDTH] = padded_image[(rot_row * OUT_COL + rot_col) * DATA_WIDTH +: DATA_WIDTH];
        endcase
      end
    end
  end

endmodule