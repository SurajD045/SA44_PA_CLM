
`timescale 1ns/1ps

module tb_switching_activity;

    reg clk;
    reg rst;
    reg valid;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [31:0] baseline_acc;
    wire signed [31:0] pa_clm_acc;
    wire zero_detect;

    integer i, j;

    // Previous sampled values of the multiplier-core signals
    reg [2:0] prev_base_A, prev_base_B;
    reg [5:0] prev_base_P;

    reg [2:0] prev_pa_A, prev_pa_B;
    reg [5:0] prev_pa_P;

    // Total bit transitions
    integer base_A_toggles;
    integer base_B_toggles;
    integer base_P_toggles;

    integer pa_A_toggles;
    integer pa_B_toggles;
    integer pa_P_toggles;

    // Number of input vectors tested
    integer vector_count;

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

    // Count the number of set bits in a 3-bit value
    function integer count3;
        input [2:0] value;
        begin
            count3 = value[0] + value[1] + value[2];
        end
    endfunction

    // Count the number of set bits in a 6-bit value
    function integer count6;
        input [5:0] value;
        begin
            count6 = value[0] + value[1] + value[2]
                   + value[3] + value[4] + value[5];
        end
    endfunction

    // Apply one input vector and measure transitions
    task apply_vector;
        input integer a;
        input integer b;

        reg [2:0] current_base_A;
        reg [2:0] current_base_B;
        reg [5:0] current_base_P;

        reg [2:0] current_pa_A;
        reg [2:0] current_pa_B;
        reg [5:0] current_pa_P;

        begin
            @(negedge clk);

            activation = a;
            weight = b;
            valid = 1'b1;

            // Allow combinational logic to settle
            #1;

            // Read baseline multiplier core signals
            current_base_A =
                baseline_inst.multiplier_inst.core_inst.A;

            current_base_B =
                baseline_inst.multiplier_inst.core_inst.B;

            current_base_P =
                baseline_inst.multiplier_inst.core_inst.P;

            // Read PA-CLM multiplier core signals
            current_pa_A =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.A;

            current_pa_B =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.B;

            current_pa_P =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.P;

            // Count baseline transitions
            base_A_toggles = base_A_toggles +
                count3(current_base_A ^ prev_base_A);

            base_B_toggles = base_B_toggles +
                count3(current_base_B ^ prev_base_B);

            base_P_toggles = base_P_toggles +
                count6(current_base_P ^ prev_base_P);

            // Count PA-CLM transitions
            pa_A_toggles = pa_A_toggles +
                count3(current_pa_A ^ prev_pa_A);

            pa_B_toggles = pa_B_toggles +
                count3(current_pa_B ^ prev_pa_B);

            pa_P_toggles = pa_P_toggles +
                count6(current_pa_P ^ prev_pa_P);

            // Save current values for the next comparison
            prev_base_A = current_base_A;
            prev_base_B = current_base_B;
            prev_base_P = current_base_P;

            prev_pa_A = current_pa_A;
            prev_pa_B = current_pa_B;
            prev_pa_P = current_pa_P;

            vector_count = vector_count + 1;

            @(posedge clk);
            #1;
        end
    endtask

    initial begin

        $dumpfile("simulation/switching_activity.vcd");
        $dumpvars(0, tb_switching_activity);

        clk = 0;
        rst = 0;
        valid = 0;
        activation = 0;
        weight = 0;

        base_A_toggles = 0;
        base_B_toggles = 0;
        base_P_toggles = 0;

        pa_A_toggles = 0;
        pa_B_toggles = 0;
        pa_P_toggles = 0;

        vector_count = 0;

        // Reset both architectures
        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 0;

        // Initialize previous values after reset
        #1;

        prev_base_A =
            baseline_inst.multiplier_inst.core_inst.A;
        prev_base_B =
            baseline_inst.multiplier_inst.core_inst.B;
        prev_base_P =
            baseline_inst.multiplier_inst.core_inst.P;

        prev_pa_A =
            proposed_inst.isolated_clm_inst.clm_inst.core_inst.A;
        prev_pa_B =
            proposed_inst.isolated_clm_inst.clm_inst.core_inst.B;
        prev_pa_P =
            proposed_inst.isolated_clm_inst.clm_inst.core_inst.P;

        // Exhaustive test: all signed values from -7 to +7
        for (i = -7; i <= 7; i = i + 1) begin
            for (j = -7; j <= 7; j = j + 1) begin
                apply_vector(i, j);
            end
        end

        // Print results
        $display("-----------------------------------------");
        $display("SWITCHING ACTIVITY COMPARISON");
        $display("-----------------------------------------");

        $display("Input vectors tested : %0d", vector_count);

        $display("");
        $display("BASELINE CLM:");
        $display("A transitions : %0d", base_A_toggles);
        $display("B transitions : %0d", base_B_toggles);
        $display("P transitions : %0d", base_P_toggles);

        $display("");
        $display("PROPOSED PA-CLM:");
        $display("A transitions : %0d", pa_A_toggles);
        $display("B transitions : %0d", pa_B_toggles);
        $display("P transitions : %0d", pa_P_toggles);

        $display("");
        $display("TOTAL BASELINE : %0d",
            base_A_toggles + base_B_toggles + base_P_toggles);

        $display("TOTAL PA-CLM   : %0d",
            pa_A_toggles + pa_B_toggles + pa_P_toggles);

        $display("-----------------------------------------");

        $finish;
    end

endmodule
