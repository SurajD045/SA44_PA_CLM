
`timescale 1ns/1ps

module tb_zero_detector;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire zero_detect;

    integer i, j;
    integer pass_count, fail_count;
    reg expected;

    zero_detector uut (
        .activation(activation),
        .weight(weight),
        .zero_detect(zero_detect)
    );

    initial begin

        $dumpfile("simulation/zero_detector.vcd");
        $dumpvars(0, tb_zero_detector);

        pass_count = 0;
        fail_count = 0;

        for (i = -7; i <= 7; i = i + 1) begin
            for (j = -7; j <= 7; j = j + 1) begin

                activation = i;
                weight = j;

                expected = (i == 0) || (j == 0);

                #10;

                if (zero_detect !== expected) begin
                    $display(
                        "FAIL: A=%0d B=%0d Expected=%b Actual=%b",
                        i, j, expected, zero_detect
                    );
                    fail_count = fail_count + 1;
                end
                else begin
                    pass_count = pass_count + 1;
                end

            end
        end

        $display("--------------------------------");
        $display("ZERO DETECTOR VERIFICATION");
        $display("Total tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
