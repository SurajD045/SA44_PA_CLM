`timescale 1ns/1ps

module tb_quantized_weights;

    reg signed [3:0] activation;
    reg signed [3:0] weight;
    wire signed [7:0] product;

    reg [15:0] vectors [0:1023];
    reg [15:0] current_vector;

    reg signed [7:0] expected;
    integer i;
    integer passed;
    integer failed;
    integer file_status;
    reg [1023:0] filename;

    clm_signed dut (
        .activation(activation),
        .weight(weight),
        .product(product)
    );

    initial begin
        file_status = $value$plusargs("VEC=%s", filename);

        if (!file_status) begin
            $display("ERROR: Provide vector file using +VEC=");
            $finish;
        end

        $readmemh(filename, vectors);

        passed = 0;
        failed = 0;

        for (i = 0; i < 1024; i = i + 1) begin
            current_vector = vectors[i];

            activation = current_vector[15:12];
            weight     = current_vector[11:8];
            expected   = current_vector[7:0];

            #1;

            if (product === expected)
                passed = passed + 1;
            else begin
                failed = failed + 1;
                if (failed <= 10)
                    $display(
                        "FAIL: A=%0d B=%0d Expected=%0d Actual=%0d",
                        activation, weight, expected, product
                    );
            end
        end

        $display("--------------------------------");
        $display("QUANTIZED WEIGHT CLM VERIFICATION");
        $display("Tests passed : %0d", passed);
        $display("Tests failed : %0d", failed);

        if (failed == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");

        $display("--------------------------------");
        $finish;
    end

endmodule
