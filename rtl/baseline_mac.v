
module baseline_mac (

    input wire clk,
    input wire rst,
    input wire valid,

    input wire signed [3:0] activation,
    input wire signed [3:0] weight,

    output reg signed [31:0] accumulator

);

    // Signed CLM multiplier
    wire signed [7:0] product;

    clm_signed multiplier_inst (
        .activation(activation),
        .weight(weight),
        .product(product)
    );

    // Extend product from 8 bits to 32 bits
    wire signed [31:0] extended_product;

    assign extended_product = {
        {24{product[7]}},
        product
    };

    // Baseline accumulator
    always @(posedge clk) begin

        if (rst) begin
            accumulator <= 32'sd0;
        end

        else if (valid) begin
            accumulator <= accumulator + extended_product;
        end

    end

endmodule

