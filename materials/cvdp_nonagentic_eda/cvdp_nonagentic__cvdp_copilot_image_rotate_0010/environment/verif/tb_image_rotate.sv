module tb_image_rotate ();

  parameter IN_ROW = 3;
  parameter IN_COL = 2;
  
  parameter OUT_ROW     = (IN_ROW > IN_COL) ? IN_ROW : IN_COL;
  parameter OUT_COL     = (IN_ROW > IN_COL) ? IN_ROW : IN_COL;
  parameter DATA_WIDTH  = 8                                  ;
  parameter NUM_SAMPLES = 10                                 ;

  logic [        1:0]                              rotation_angle         ;
  logic [ IN_ROW-1:0][ IN_COL-1:0][DATA_WIDTH-1:0] image_in               ;
  logic [OUT_ROW-1:0][OUT_COL-1:0][DATA_WIDTH-1:0] image_out              ;

  image_rotate #(
    .IN_ROW    (IN_ROW    ),
    .IN_COL    (IN_COL    ),
    .DATA_WIDTH(DATA_WIDTH)
  ) image_rotate_inst (
    .rotation_angle(rotation_angle),
    .image_in      (image_in),
    .image_out     (image_out)
  );

  initial begin
    
    $display("Applying Stimulus . . . .");
    for (int pattern_id = 0; pattern_id < 5; pattern_id++) begin
      for (int sample = 0; sample < NUM_SAMPLES; sample++) begin
        rotation_angle = $urandom_range(3, 0); 
        image_in = gen_task(pattern_id);
        #10;
      end
    end

    $display("Stimulus has been applied!");

    #20;
    $finish;
  end

  function automatic logic [(IN_ROW * IN_COL * DATA_WIDTH) - 1:0] gen_task(input int pattern_id);
    logic [(IN_ROW * IN_COL * DATA_WIDTH) - 1:0] pattern_image;
    begin
      for (int i = 0; i < (IN_ROW * IN_COL); i++) begin
        case (pattern_id)
          0: pattern_image[i * DATA_WIDTH +: DATA_WIDTH] = $urandom_range((1 << DATA_WIDTH) - 1, 0);
          1: pattern_image[i * DATA_WIDTH +: DATA_WIDTH] = '0;
          2: pattern_image[i * DATA_WIDTH +: DATA_WIDTH] = {(DATA_WIDTH){1'b1}};
          3: pattern_image[i * DATA_WIDTH +: DATA_WIDTH] = (i[0]) ? {(DATA_WIDTH){1'b1}} : '0;
          4: pattern_image[i * DATA_WIDTH +: DATA_WIDTH] = i % (1 << DATA_WIDTH);
          default: pattern_image[i * DATA_WIDTH +: DATA_WIDTH] = '0;
        endcase
      end
      return pattern_image;
    end
  endfunction

endmodule