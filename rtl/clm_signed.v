
module clm_signed (
    input  wire signed [3:0] activation,
    input  wire signed [3:0] weight,
    output wire signed [7:0] product
);

    // Step 1: Convert signed inputs into unsigned magnitudes.
    wire [3:0] abs_activation;
    wire [3:0] abs_weight;

    assign abs_activation =
        activation[3] ? (~activation + 4'b0001) : activation;

    assign abs_weight =
        weight[3] ? (~weight + 4'b0001) : weight;

    // Step 2: Extract 3-bit magnitudes.
    // Supported input range: -7 to +7.
    wire [2:0] mag_activation;
    wire [2:0] mag_weight;

    assign mag_activation = abs_activation[2:0];
    assign mag_weight     = abs_weight[2:0];

    // Step 3: Calculate the product sign.
    wire product_sign;

    assign product_sign = activation[3] ^ weight[3];

    // Step 4: Instantiate the unsigned CLM core.
    wire [5:0] magnitude_product;

    clm_core core_inst (
        .A(mag_activation),
        .B(mag_weight),
        .P(magnitude_product)
    );

    // Step 5: Extend magnitude to 8 bits.
    wire signed [7:0] extended_magnitude;

    assign extended_magnitude = {2'b00, magnitude_product};

    // Step 6: Restore the product sign.
    assign product = product_sign
                   ? -extended_magnitude
                   :  extended_magnitude;

endmodule
