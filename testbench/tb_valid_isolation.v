
`timescale 1ns/1ps

module tb_valid_isolation;

    reg signed [3:0] activation;
    reg signed [3:0] weight;
    reg valid;

    wire signed [3:0] isolated_activation;
    wire signed [3:0] isolated_weight;

    wire signed [7:0] product;
    wire zero_detect;

    // Current zero-based isolation module
    clm_isolated uut (
    .clk_valid(valid),
    .activation(activation),
    .weight(weight),
    .product(product),
    .zero_detect(zero_detect),
    .isolated_activation(isolated_activation),
    .isolated_weight(isolated_weight)
);

    initial begin

        $display("--------------------------------");
        $display("VALID ISOLATION ANALYSIS");
        $display("--------------------------------");

        // Case 1: Valid input, nonzero operands
        valid = 1;
        activation = 5;
        weight = 6;
        #10;

        $display(
            "VALID=1 A=%0d B=%0d | Isolated A=%0d B=%0d",
            activation, weight,
            isolated_activation, isolated_weight
        );

        // Case 2: Invalid input, nonzero operands
        valid = 0;
        activation = 5;
        weight = 6;
        #10;

        $display(
            "VALID=0 A=%0d B=%0d | Isolated A=%0d B=%0d",
            activation, weight,
            isolated_activation, isolated_weight
        );

        $display("--------------------------------");
        $finish;

    end

endmodule
