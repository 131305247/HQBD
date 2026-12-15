Identify the section in the `test_plan_qam16` that describes the comparison between the Golden Model and the DUT outputs, as implemented in the corresponding part of `tb_qam16_mapper_interpolated`.

```systemverilog
    task check_outputs();
        int failed = 0;
        for (int i = 0; i < (N + N/2); i++) begin
            if ($signed(I[(i+1)*OUT_WIDTH-1 -: OUT_WIDTH]) !== model_I[i]) begin
                $error("Mismatch in I[%0d]: DUT=%0d, Expected=%0d", i, $signed(I[(i+1)*OUT_WIDTH-1 -: OUT_WIDTH]), model_I[i]);
                failed = 1;
            end
            if ($signed(Q[(i+1)*OUT_WIDTH-1 -: OUT_WIDTH]) !== model_Q[i]) begin
                $error("Mismatch in Q[%0d]: DUT=%0d, Expected=%0d", i, $signed(Q[(i+1)*OUT_WIDTH-1 -: OUT_WIDTH]), model_Q[i]);
                failed = 1;
            end
        end
        if (failed == 0) passed_tests++;
        else failed_tests++;
        total_tests++;
    endtask
```