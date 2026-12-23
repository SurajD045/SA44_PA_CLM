
`timescale 1ns/1ps

module tb_clm_isolated;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [7:0] product;
    wire zero_detect;

    wire signed [3:0] isolated_activation;
    wire signed [3:0] isolated_weight;

    integer i, j;
    integer pass_count, fail_count;

    reg signed [7:0] expected;

    clm_isolated uut (
        .activation(activation),
        .weight(weight),
        .product(product),
        .zero_detect(zero_detect),
        .isolated_activation(isolated_activation),
        .isolated_weight(isolated_weight)
    );

    initial begin

        $dumpfile("simulation/clm_isolated.vcd");
        $dumpvars(0, tb_clm_isolated);

        pass_count = 0;
        fail_count = 0;

        for (i = -7; i <= 7; i = i + 1) begin
            for (j = -7; j <= 7; j = j + 1) begin

                activation = i;
                weight = j;

                expected = i * j;

                #10;

                if (product !== expected) begin
                    $display(
                        "FAIL: A=%0d B=%0d Expected=%0d Actual=%0d",
                        i, j, expected, product
                    );
                    fail_count = fail_count + 1;
                end

                else if ((i == 0 || j == 0) &&
                    (isolated_activation !== 0 ||
                     isolated_weight !== 0)) begin

                    $display(
                        "FAIL: Isolation error A=%0d B=%0d",
                        i, j
                    );
                    fail_count = fail_count + 1;
                end

                else if ((i != 0 && j != 0) &&
                    (isolated_activation !== activation ||
                     isolated_weight !== weight)) begin

                    $display(
                        "FAIL: Nonzero input not passed correctly"
                    );
                    fail_count = fail_count + 1;
                end

                else begin
                    pass_count = pass_count + 1;
                end

            end
        end

        $display("--------------------------------");
        $display("ISOLATED CLM VERIFICATION");
        $display("Total tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
