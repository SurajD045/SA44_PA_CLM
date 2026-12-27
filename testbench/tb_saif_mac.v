`timescale 1ns/1ps

module tb_saif_mac;

    reg clk;
    reg rst;
    reg valid;
    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [31:0] accumulator;
    wire zero_detect;

    integer valid_percentage;
    integer i;
    integer v;
    integer a;
    integer b;
    integer fail_count;

    // Set to 0 for baseline_mac.
    // Set to 1 for pa_clm_mac.
    parameter USE_PA_CLM = 0;
    parameter VALID_PERCENTAGE = 50;

    generate
        if (USE_PA_CLM == 0) begin : BASELINE
            baseline_mac dut (
                .clk(clk),
                .rst(rst),
                .valid(valid),
                .activation(activation),
                .weight(weight),
                .accumulator(accumulator)
            );
        end
        else begin : PROPOSED
            pa_clm_mac dut (
                .clk(clk),
                .rst(rst),
                .valid(valid),
                .activation(activation),
                .weight(weight),
                .accumulator(accumulator),
                .zero_detect(zero_detect)
            );
        end
    endgenerate

    always #5 clk = ~clk;

    initial begin

        // Default workload: 50% valid.
        // Override using the simulator parameter.
        valid_percentage = VALID_PERCENTAGE;

        clk = 0;
        rst = 1;
        valid = 0;
        activation = 0;
        weight = 0;
        fail_count = 0;

        // Reset
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // Generate 200 deterministic input vectors.
        for (i = 0; i < 200; i = i + 1) begin

            a = ((i * 3) % 16) - 8;
            b = ((i * 7 + 2) % 16) - 8;

            if (valid_percentage == 100)
                v = 1;
            else if (valid_percentage == 75)
                v = ((i % 4) != 3);
            else if (valid_percentage == 50)
                v = ((i % 2) == 0);
            else
                v = ((i % 4) == 0);

            @(negedge clk);

            activation = a;
            weight = b;
            valid = v;

        end

        @(negedge clk);

        $display("SAIF SIMULATION COMPLETE");
        $display("Architecture parameter: %0d", USE_PA_CLM);
        $display("Valid percentage: %0d", valid_percentage);
        $display("Vectors applied: 200");
        $display("Final accumulator: %0d", accumulator);

        $finish;

    end

endmodule
