	
`timescale 1ns/1ps

module tb_pa_clm_mac;

    reg clk;
    reg rst;
    reg valid;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [31:0] accumulator;
    wire zero_detect;

    integer expected_acc;
    integer pass_count;
    integer fail_count;

    integer i;
    integer j;

    // DUT: Device Under Test
    pa_clm_mac dut (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .activation(activation),
        .weight(weight),
        .accumulator(accumulator),
        .zero_detect(zero_detect)
    );

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Task to check accumulator
    task check_accumulator;
        input integer test_number;
        begin
            if (accumulator !== expected_acc) begin
                $display(
                    "FAIL: Test %0d | Expected=%0d | Actual=%0d",
                    test_number, expected_acc, accumulator
                );
                fail_count = fail_count + 1;
            end
            else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    // Task to apply one MAC operation
    task run_mac;
        input integer a;
        input integer b;

        begin
            // Apply inputs before the active clock edge
            @(negedge clk);

            activation = a;
            weight = b;
            valid = 1'b1;

            // Update software reference model
            if ((a != 0) && (b != 0))
                expected_acc = expected_acc + (a * b);

            // Wait for accumulator update
            @(posedge clk);
            #1;

            // Verify zero detector
            if (zero_detect !== ((a == 0) || (b == 0))) begin
                $display(
                    "FAIL: Zero detector for A=%0d B=%0d",
                    a, b
                );
                fail_count = fail_count + 1;
            end

            check_accumulator(0);
        end
    endtask

    initial begin

        $dumpfile("simulation/pa_clm_mac.vcd");
        $dumpvars(0, tb_pa_clm_mac);

        rst = 0;
        valid = 0;
        activation = 0;
        weight = 0;

        expected_acc = 0;
        pass_count = 0;
        fail_count = 0;

        // --------------------------------
        // TEST 1: RESET
        // --------------------------------

        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;

        expected_acc = 0;
        check_accumulator(1);

        $display("PASS: Reset");

        @(negedge clk);
        rst = 0;

        // --------------------------------
        // TEST 2: NORMAL MAC OPERATION
        // --------------------------------

        run_mac(3, 2);     // +6
        run_mac(4, 2);     // +8
        run_mac(-3, 2);    // -6
        run_mac(-2, -3);   // +6
        run_mac(5, -2);    // -10

        // --------------------------------
        // TEST 3: ZERO ACTIVATION
        // --------------------------------

        run_mac(0, 5);

        // --------------------------------
        // TEST 4: ZERO WEIGHT
        // --------------------------------

        run_mac(4, 0);

        // --------------------------------
        // TEST 5: BOTH OPERANDS ZERO
        // --------------------------------

        run_mac(0, 0);

        // --------------------------------
        // TEST 6: INVALID CYCLE
        // Accumulator must hold its value
        // --------------------------------

        @(negedge clk);

        activation = 3;
        weight = 4;
        valid = 0;

        @(posedge clk);
        #1;

        check_accumulator(6);

        // --------------------------------
        // TEST 7: EXHAUSTIVE TESTING
        // All 225 signed operand pairs
        // --------------------------------

        for (i = -7; i <= 7; i = i + 1) begin
            for (j = -7; j <= 7; j = j + 1) begin
                run_mac(i, j);
            end
        end

        // --------------------------------
        // FINAL RESULTS
        // --------------------------------

        $display("--------------------------------");
        $display("PA-CLM MAC VERIFICATION");
        $display("--------------------------------");

        $display("Passed tests : %0d", pass_count);
        $display("Failed tests : %0d", fail_count);
        $display("--------------------------------");

        if (fail_count == 0)
            $display("RESULT: ALL TESTS PASSED");
        else
            $display("RESULT: VERIFICATION FAILED");

        $finish;

    end

endmodule

