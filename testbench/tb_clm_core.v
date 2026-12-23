
`timescale 1ns/1ps

module tb_clm_core;

    reg  [2:0] A;
    reg  [2:0] B;
    wire [5:0] P;

    integer i, j;
    integer pass_count, fail_count;
    reg [5:0] expected;

    clm_core uut (
        .A(A),
        .B(B),
        .P(P)
    );

    initial begin

        $dumpfile("simulation/clm_core.vcd");
        $dumpvars(0, tb_clm_core);

        pass_count = 0;
        fail_count = 0;

        for (i = 0; i < 8; i = i + 1) begin
            for (j = 0; j < 8; j = j + 1) begin

                A = i;
                B = j;
                expected = i * j;

                #10;

                if (P !== expected) begin
                    $display(
                        "FAIL: A=%0d B=%0d Expected=%0d Actual=%0d",
                        A, B, expected, P
                    );
                    fail_count = fail_count + 1;
                end
                else begin
                    pass_count = pass_count + 1;
                end

            end
        end

        $display("------------------------------");
        $display("CLM CORE VERIFICATION");
        $display("Total tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("------------------------------");

        $finish;

    end

endmodule
