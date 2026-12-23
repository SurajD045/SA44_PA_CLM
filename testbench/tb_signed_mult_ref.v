`timescale 1ns/1ps

module tb_signed_mult_ref;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [7:0] product;

    integer i, j;
    integer pass_count;
    integer fail_count;

    reg signed [7:0] expected;

    signed_mult_ref uut (
        .activation(activation),
        .weight(weight),
        .product(product)
    );

    initial begin

        $dumpfile("simulation/signed_mult_ref.vcd");
        $dumpvars(0, tb_signed_mult_ref);

        pass_count = 0;
        fail_count = 0;

        for (i = -8; i <= 7; i = i + 1) begin
            for (j = -8; j <= 7; j = j + 1) begin

                activation = i;
                weight = j;

                expected = i * j;

                #10;

                if (product !== expected) begin
                    $display(
                        "FAIL: A=%0d B=%0d Expected=%0d Actual=%0d",
                        activation, weight, expected, product
                    );
                    fail_count = fail_count + 1;
                end
                else begin
                    pass_count = pass_count + 1;
                end

            end
        end

        $display("--------------------------------");
        $display("SIGNED MULTIPLIER TEST COMPLETE");
        $display("Total tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
