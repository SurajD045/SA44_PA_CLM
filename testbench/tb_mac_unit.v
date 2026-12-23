
`timescale 1ns/1ps

module tb_mac_unit;

    reg clk;
    reg rst;
    reg valid;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [31:0] accumulator;

    integer pass_count;
    integer fail_count;

    reg signed [31:0] expected;

    mac_unit uut (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .activation(activation),
        .weight(weight),
        .accumulator(accumulator)
    );

    // Generate a 10 ns clock
    always #5 clk = ~clk;

    // Task to check accumulator after a rising edge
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

        $dumpfile("simulation/mac_unit.vcd");
        $dumpvars(0, tb_mac_unit);

        clk = 0;
        rst = 1;
        valid = 0;
        activation = 0;
        weight = 0;

        pass_count = 0;
        fail_count = 0;
        expected = 0;

        // Reset accumulator
        @(posedge clk);
        #1;

        if (accumulator !== 0) begin
            $display("FAIL: Reset did not clear accumulator");
            fail_count = fail_count + 1;
        end
        else begin
            $display("PASS: Reset");
            pass_count = pass_count + 1;
        end

        // Release reset
        @(negedge clk);
        rst = 0;

        // Test 1: 2 * 3 = 6
        activation = 2;
        weight = 3;
        valid = 1;
        expected = expected + 6;
        check_result(expected);

        // Test 2: 1 * 4 = 4
        @(negedge clk);
        activation = 1;
        weight = 4;
        expected = expected + 4;
        check_result(expected);

        // Test 3: -2 * 2 = -4
        @(negedge clk);
        activation = -2;
        weight = 2;
        expected = expected - 4;
        check_result(expected);

        // Test 4: valid = 0, accumulator must hold
        @(negedge clk);
        valid = 0;
        activation = 7;
        weight = 7;
        check_result(expected);

        // Test 5: -3 * -2 = 6
        @(negedge clk);
        valid = 1;
        activation = -3;
        weight = -2;
        expected = expected + 6;
        check_result(expected);

        // Test 6: Reset during operation
        @(negedge clk);
        rst = 1;
        valid = 1;
        expected = 0;
        check_result(expected);

        $display("--------------------------------");
        $display("MAC UNIT VERIFICATION");
        $display("Total tests : %0d", pass_count + fail_count);
        $display("Passed      : %0d", pass_count);
        $display("Failed      : %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
