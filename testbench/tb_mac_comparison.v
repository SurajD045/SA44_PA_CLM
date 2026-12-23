
`timescale 1ns/1ps

module tb_mac_comparison;

    reg clk;
    reg rst;
    reg valid;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [31:0] baseline_acc;
    wire signed [31:0] pa_clm_acc;

    wire zero_detect;

    integer pass_count;
    integer fail_count;
    integer i, j;

    // Baseline architecture
    baseline_mac baseline_inst (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .activation(activation),
        .weight(weight),
        .accumulator(baseline_acc)
    );

    // Proposed PA-CLM architecture
    pa_clm_mac proposed_inst (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .activation(activation),
        .weight(weight),
        .accumulator(pa_clm_acc),
        .zero_detect(zero_detect)
    );

    // 10 ns clock period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Compare both architectures
    task compare_outputs;
        begin
            if (baseline_acc !== pa_clm_acc) begin

                $display(
                    "FAIL: A=%0d B=%0d | Baseline=%0d PA-CLM=%0d",
                    activation,
                    weight,
                    baseline_acc,
                    pa_clm_acc
                );

                fail_count = fail_count + 1;

            end
            else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    // Apply one input transaction
    task apply_inputs;
        input integer a;
        input integer b;
        input integer v;

        begin
            @(negedge clk);

            activation = a;
            weight = b;
            valid = v;

            @(posedge clk);
            #1;

            compare_outputs();
        end
    endtask

    initial begin

        $dumpfile("simulation/mac_comparison.vcd");
        $dumpvars(0, tb_mac_comparison);

        clk = 0;
        rst = 0;
        valid = 0;
        activation = 0;
        weight = 0;

        pass_count = 0;
        fail_count = 0;

        // Reset both architectures
        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;

        compare_outputs();

        @(negedge clk);
        rst = 0;

        // Exhaustive signed input comparison
        // Supported range: -7 to +7

        for (i = -7; i <= 7; i = i + 1) begin
            for (j = -7; j <= 7; j = j + 1) begin
                apply_inputs(i, j, 1);
            end
        end

        // Invalid transactions
        apply_inputs(3, 4, 0);
        apply_inputs(-5, 2, 0);
        apply_inputs(0, 7, 0);

        // Final comparison results
        $display("--------------------------------");
        $display("BASELINE vs PA-CLM COMPARISON");
        $display("--------------------------------");

        $display("Passed comparisons : %0d", pass_count);
        $display("Failed comparisons : %0d", fail_count);

        if (fail_count == 0)
            $display("RESULT: BOTH ARCHITECTURES MATCH");
        else
            $display("RESULT: MISMATCH DETECTED");

        $display("--------------------------------");

        $finish;

    end

endmodule
