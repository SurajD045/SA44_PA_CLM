
module zero_detector (
    input  wire signed [3:0] activation,
    input  wire signed [3:0] weight,
    output wire zero_detect
);

    wire activation_zero;
    wire weight_zero;

    assign activation_zero = (activation == 4'b0000);
    assign weight_zero     = (weight == 4'b0000);

    assign zero_detect = activation_zero | weight_zero;

endmodule
