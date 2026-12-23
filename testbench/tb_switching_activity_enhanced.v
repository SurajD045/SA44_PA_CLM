
`timescale 1ns/1ps

module tb_switching_activity_enhanced;

    reg clk, rst, valid;
    reg signed [3:0] activation, weight;

    wire signed [31:0] baseline_acc;
    wire signed [31:0] pa_clm_acc;
    wire zero_detect;

    integer i, scenario;
    integer base_A, base_B, base_P, base_ACC;
    integer pa_A, pa_B, pa_P, pa_ACC;
    integer iso_A, iso_B, zd_toggles;
    integer vector_count, fail_count;

    reg [2:0] prev_base_A, prev_base_B;
    reg [5:0] prev_base_P;

    reg [2:0] prev_pa_A, prev_pa_B;
    reg [5:0] prev_pa_P;

    reg [3:0] prev_iso_A, prev_iso_B;
    reg prev_zero_detect;

    reg [31:0] prev_base_acc, prev_pa_acc;

    baseline_mac baseline_inst (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .activation(activation),
        .weight(weight),
        .accumulator(baseline_acc)
    );

    pa_clm_mac proposed_inst (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .activation(activation),
        .weight(weight),
        .accumulator(pa_clm_acc),
        .zero_detect(zero_detect)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    function integer count3;
        input [2:0] value;
        begin
            count3 = value[0] + value[1] + value[2];
        end
    endfunction

    function integer count4;
        input [3:0] value;
        begin
            count4 = value[0] + value[1]
                   + value[2] + value[3];
        end
    endfunction

    function integer count6;
        input [5:0] value;
        begin
            count6 = value[0] + value[1] + value[2]
                   + value[3] + value[4] + value[5];
        end
    endfunction

    function integer count32;
        input [31:0] value;
        integer k;
        begin
            count32 = 0;
            for (k = 0; k < 32; k = k + 1)
                count32 = count32 + value[k];
        end
    endfunction

    task sample_datapath;
        reg [2:0] bA, bB, pA, pB;
        reg [5:0] bP, pP;
        reg [3:0] isoA, isoB;
        reg zd;
        begin
            bA = baseline_inst.multiplier_inst.core_inst.A;
            bB = baseline_inst.multiplier_inst.core_inst.B;
            bP = baseline_inst.multiplier_inst.core_inst.P;

            pA = proposed_inst.isolated_clm_inst.clm_inst.core_inst.A;
            pB = proposed_inst.isolated_clm_inst.clm_inst.core_inst.B;
            pP = proposed_inst.isolated_clm_inst.clm_inst.core_inst.P;

            isoA = proposed_inst.isolated_clm_inst.isolated_activation;
            isoB = proposed_inst.isolated_clm_inst.isolated_weight;
            zd = zero_detect;

            base_A = base_A + count3(bA ^ prev_base_A);
            base_B = base_B + count3(bB ^ prev_base_B);
            base_P = base_P + count6(bP ^ prev_base_P);

            pa_A = pa_A + count3(pA ^ prev_pa_A);
            pa_B = pa_B + count3(pB ^ prev_pa_B);
            pa_P = pa_P + count6(pP ^ prev_pa_P);

            iso_A = iso_A + count4(isoA ^ prev_iso_A);
            iso_B = iso_B + count4(isoB ^ prev_iso_B);
            zd_toggles = zd_toggles + (zd ^ prev_zero_detect);

            prev_base_A = bA;
            prev_base_B = bB;
            prev_base_P = bP;

            prev_pa_A = pA;
            prev_pa_B = pB;
            prev_pa_P = pP;

            prev_iso_A = isoA;
            prev_iso_B = isoB;
            prev_zero_detect = zd;
        end
    endtask

    task apply_vector;
        input integer a;
        input integer b;
        begin
            @(negedge clk);
            activation = a;
            weight = b;
            valid = 1'b1;

            #1;
            sample_datapath();

            @(posedge clk);
            #1;

            base_ACC = base_ACC +
                count32(baseline_acc ^ prev_base_acc);

            pa_ACC = pa_ACC +
                count32(pa_clm_acc ^ prev_pa_acc);

            prev_base_acc = baseline_acc;
            prev_pa_acc = pa_clm_acc;

            if (baseline_acc !== pa_clm_acc) begin
                $display("MISMATCH: A=%0d B=%0d", a, b);
                fail_count = fail_count + 1;
            end

            vector_count = vector_count + 1;
        end
    endtask

    task reset_counters;
        begin
            base_A=0; base_B=0; base_P=0; base_ACC=0;
            pa_A=0; pa_B=0; pa_P=0; pa_ACC=0;
            iso_A=0; iso_B=0; zd_toggles=0;
            vector_count=0;
            fail_count=0;
        end
    endtask

    task initialize_previous;
        begin
            prev_base_A = baseline_inst.multiplier_inst.core_inst.A;
            prev_base_B = baseline_inst.multiplier_inst.core_inst.B;
            prev_base_P = baseline_inst.multiplier_inst.core_inst.P;

            prev_pa_A = proposed_inst.isolated_clm_inst.clm_inst.core_inst.A;
            prev_pa_B = proposed_inst.isolated_clm_inst.clm_inst.core_inst.B;
            prev_pa_P = proposed_inst.isolated_clm_inst.clm_inst.core_inst.P;

            prev_iso_A = proposed_inst.isolated_clm_inst.isolated_activation;
            prev_iso_B = proposed_inst.isolated_clm_inst.isolated_weight;
            prev_zero_detect = zero_detect;

            prev_base_acc = baseline_acc;
            prev_pa_acc = pa_clm_acc;
        end
    endtask
    
task run_scenario;
    input integer zero_percent;
    integer a, b;
    integer zero_limit;
    begin
        reset_counters();

        // Reset both architectures before each scenario.
        @(negedge clk);
        valid = 0;
        rst = 1;
        activation = 0;
        weight = 0;

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 0;

        #1;
        initialize_previous();

        // Calculate number of vectors containing a zero operand.
        zero_limit = (200 * zero_percent) / 100;

        for (i = 0; i < 200; i = i + 1) begin

            // Generate deterministic nonzero operands in -7 to +7.
            a = ((i * 3) % 15) - 7;
            b = ((i * 7 + 2) % 15) - 7;

            if (a == 0) a = 1;
            if (b == 0) b = 1;

            // Introduce zero operands according to the scenario.
            if (i < zero_limit) begin
                if ((i % 2) == 0)
                    a = 0;
                else
                    b = 0;
            end

            apply_vector(a, b);
        end

        $display("");
        $display("========== ZERO OPERAND RATE: %0d%% ==========",
                 zero_percent);

        $display("Vectors tested       : %0d", vector_count);

        $display("BASELINE datapath A/B/P: %0d",
                 base_A + base_B + base_P);

        $display("PA-CLM datapath A/B/P  : %0d",
                 pa_A + pa_B + pa_P);

        $display("Baseline accumulator   : %0d", base_ACC);
        $display("PA-CLM accumulator     : %0d", pa_ACC);

        $display("PA isolated A activity : %0d", iso_A);
        $display("PA isolated B activity : %0d", iso_B);
        $display("PA zero detector activity: %0d", zd_toggles);

        $display("Baseline total measured: %0d",
                 base_A + base_B + base_P + base_ACC);

        $display("PA datapath + control + accumulator: %0d",
                 pa_A + pa_B + pa_P +
                 iso_A + iso_B + zd_toggles + pa_ACC);

        $display("Functional mismatches  : %0d", fail_count);
        $display("==========================================");
    end
endtask
          

    initial begin
        $dumpfile("simulation/switching_activity_enhanced.vcd");
        $dumpvars(0, tb_switching_activity_enhanced);

        rst = 0;
        valid = 0;
        activation = 0;
        weight = 0;

        reset_counters();

        @(negedge clk);
        rst = 1;

        @(posedge clk);
        #1;

        @(negedge clk);
        rst = 0;

        #1;
        initialize_previous();

        run_scenario(0);
        run_scenario(25);
        run_scenario(50);
        run_scenario(75);

        $display("");
        $display("ENHANCED SWITCHING EXPERIMENT COMPLETE");

        $finish;
    end

endmodule

