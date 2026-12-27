
`timescale 1ns/1ps

module tb_pa_clm_mac;

    reg clk;
    reg rst;
    reg valid;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [31:0] accumulator;
    wire zero_detect;

    integer pass_count;
    integer fail_count;

    reg signed [31:0] expected;

    pa_clm_mac uut (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .activation(activation),
        .weight(weight),
        .accumulator(accumulator),
        .zero_detect(zero_detect)
    );

    always #5 clk = ~clk;

    task check_result;
        input signed [31:0] expected_value;
        begin
            @(posedge clk);
            #1;

            if (accumulator !== expected_value) begin
                $display(
                    "FAIL: Expected=%0d Actual=%0d",
                    expected_value, accumulator
                );
                fail_count = fail_count + 1;
            end
            else begin
                $display("PASS: Accumulator = %0d", accumulator);
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("simulation/pa_clm_mac_signed.vcd");
        $dumpvars(0, tb_pa_clm_mac);

        clk = 0;
        rst = 1;
        valid = 0;
        activation = 0;
        weight = 0;

        pass_count = 0;
        fail_count = 0;
        expected = 0;

        // Test 1: Reset
        @(posedge clk);
        #1;
        if (accumulator !== 0) begin
            $display("FAIL: Reset");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Reset");
            pass_count = pass_count + 1;
        end

        @(negedge clk);
        rst = 0;

        // Test 2: -8 * -8 = 64
        activation = -8;
        weight = -8;
        valid = 1;
        expected = 64;
        check_result(expected);

        // Test 3: -8 * 7 = -56
        @(negedge clk);
        activation = -8;
        weight = 7;
        expected = expected - 56;
        check_result(expected);

        // Test 4: -8 * 0 = 0; accumulator holds
        @(negedge clk);
        activation = -8;
        weight = 0;
        check_result(expected);

        // Test 5: -7 * -7 = 49
        @(negedge clk);
        activation = -7;
        weight = -7;
        expected = expected + 49;
        check_result(expected);

        // Test 6: valid low; accumulator holds
        @(negedge clk);
        valid = 0;
        activation = 7;
        weight = 7;
        check_result(expected);

        // Test 7: Positive multiplication
        @(negedge clk);
        valid = 1;
        activation = 7;
        weight = 7;
        expected = expected + 49;
        check_result(expected);

        // Test 8: Reset during operation
        @(negedge clk);
        rst = 1;
        expected = 0;
        check_result(expected);

        $display("--------------------------------");
        $display("PA-CLM SIGNED MAC VERIFICATION");
        $display("Total tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule

