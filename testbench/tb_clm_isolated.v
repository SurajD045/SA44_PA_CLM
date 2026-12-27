
`timescale 1ns/1ps

module tb_clm_isolated;

    reg valid;
    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [7:0] product;
    wire zero_detect;

    wire signed [3:0] isolated_activation;
    wire signed [3:0] isolated_weight;

    integer i, j;
    integer pass_count, fail_count;
    integer expected;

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

        $dumpfile("simulation/clm_isolated.vcd");
        $dumpvars(0, tb_clm_isolated);

        pass_count = 0;
        fail_count = 0;

        // Exhaustive signed INT4 verification.
        for (i = -8; i <= 7; i = i + 1) begin
            for (j = -8; j <= 7; j = j + 1) begin

                activation = i;
                weight = j;
                valid = 1'b1;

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
                        "FAIL: Zero isolation A=%0d B=%0d",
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

        // Additional test: invalid cycle with nonzero operands.
        valid = 1'b0;
        activation = 5;
        weight = 6;

        #10;

        if (isolated_activation !== 0 ||
            isolated_weight !== 0 ||
            product !== 0) begin

            $display("FAIL: Invalid-cycle isolation");
            fail_count = fail_count + 1;

        end
        else begin
            $display("PASS: Invalid-cycle isolation");
            pass_count = pass_count + 1;
        end

        // Additional test: valid cycle after invalid cycle.
        valid = 1'b1;
        activation = 5;
        weight = 6;

        #10;

        if (isolated_activation !== 5 ||
            isolated_weight !== 6 ||
            product !== 30) begin

            $display("FAIL: Valid-cycle recovery");
            fail_count = fail_count + 1;

        end
        else begin
            $display("PASS: Valid-cycle recovery");
            pass_count = pass_count + 1;
        end

        $display("--------------------------------");
        $display("VALID-CONTROLLED CLM ISOLATION");
        $display("Total tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule

