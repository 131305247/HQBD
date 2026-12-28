From the given `spec_sgd_linear_regression.md` specification, identify the section that describes the functionalities for the following RTL code blocks:

```systemverilog
    always_comb begin
        delta_w = LEARNING_RATE * error * x_in;
        delta_b = LEARNING_RATE * error;
    end
```
```systemverilog
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            w <= 0;
            b <= 0;
        end else begin
            w <= w + delta_w;
            b <= b + delta_b;
        end
    end
```

Provide the response in two sections, including both titles and detailed descriptions.