module signed_mult_ref (
    input  signed [3:0] activation,
    input  signed [3:0] weight,
    output signed [7:0] product
);

    assign product = activation * weight;

endmodule
