
module pa_clm_mac (

    input  wire clk,
    input  wire rst,
    input  wire valid,

    input  wire signed [3:0] activation,
    input  wire signed [3:0] weight,

    output reg signed [31:0] accumulator,
    output wire zero_detect

);

    // 1. Multiplier output
    wire signed [7:0] product;

    // 2. Isolated CLM multiplier
    wire signed [3:0] isolated_activation;
    wire signed [3:0] isolated_weight;

    clm_isolated isolated_clm_inst (

        .activation(activation),
        .weight(weight),

        .product(product),

        .zero_detect(zero_detect),

        .isolated_activation(isolated_activation),
        .isolated_weight(isolated_weight)

    );

    // 3. Sign extension from 8 bits to 32 bits
    wire signed [31:0] extended_product;

    assign extended_product = {
        {24{product[7]}},
        product
    };

    // 4. Power-aware accumulator with clock enable
    always @(posedge clk) begin

        if (rst) begin

            accumulator <= 32'sd0;

        end

        else if (valid && !zero_detect) begin

            accumulator <= accumulator + extended_product;

        end

        // Otherwise, accumulator retains its previous value.

    end

endmodule
