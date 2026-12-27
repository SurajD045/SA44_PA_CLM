
module clm_isolated (

    input wire clk_valid,

    input wire signed [3:0] activation,
    input wire signed [3:0] weight,

    output wire signed [7:0] product,

    output wire zero_detect,

    output wire signed [3:0] isolated_activation,
    output wire signed [3:0] isolated_weight

);

    // Step 1: Detect zero operands
    zero_detector zd_inst (
        .activation(activation),
        .weight(weight),
        .zero_detect(zero_detect)
    );

    // Step 2: Combine invalid-cycle and zero-operand conditions
    wire isolate;

    assign isolate = !clk_valid || zero_detect;

    // Step 3: Operand isolation
    assign isolated_activation =
        isolate ? 4'b0000 : activation;

    assign isolated_weight =
        isolate ? 4'b0000 : weight;

    // Step 4: Connect isolated operands to signed CLM
    clm_signed clm_inst (
        .activation(isolated_activation),
        .weight(isolated_weight),
        .product(product)
    );

endmodule

