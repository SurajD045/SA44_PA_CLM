
module clm_signed (
    input  wire signed [3:0] activation,
    input  wire signed [3:0] weight,
    output wire signed [7:0] product
);

    // Step 1: Convert signed inputs into unsigned magnitudes.
    // Four bits are required to represent magnitude 8.
    wire [3:0] abs_activation;
    wire [3:0] abs_weight;

    assign abs_activation =
        activation[3] ? (~activation + 4'b0001) : activation;

    assign abs_weight =
        weight[3] ? (~weight + 4'b0001) : weight;

    // Step 2: Calculate product sign.
    wire product_sign;
    assign product_sign = activation[3] ^ weight[3];

    // Step 3: CLM core handles magnitudes from 0 to 7.
    wire [2:0] mag_activation;
    wire [2:0] mag_weight;

    assign mag_activation = abs_activation[2:0];
    assign mag_weight     = abs_weight[2:0];

    wire [5:0] core_product;

    clm_core core_inst (
        .A(mag_activation),
        .B(mag_weight),
        .P(core_product)
    );

    // Step 4: Handle magnitude 8 separately.
    // This supports the INT4 value -8 without changing clm_core.
    wire [7:0] magnitude_product;

    assign magnitude_product =
        (abs_activation == 4'd8) ?
            {1'b0, abs_weight, 3'b000} :
        (abs_weight == 4'd8) ?
            {1'b0, abs_activation, 3'b000} :
            {2'b00, core_product};

    // Step 5: Restore product sign.
    assign product = product_sign
                   ? -$signed(magnitude_product)
                   :  $signed(magnitude_product);

endmodule

