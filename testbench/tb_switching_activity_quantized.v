`timescale 1ns/1ps

module tb_switching_activity_quantized;

    reg clk, rst, valid;
    reg signed [3:0] activation, weight;

    wire signed [31:0] baseline_acc;
    wire signed [31:0] pa_clm_acc;
    wire zero_detect;

    integer i, scenario;
    integer a, b;
    integer zero_percent, zero_limit;

    integer base_A, base_B, base_P;
    integer pa_A, pa_B, pa_P;

    integer iso_A, iso_B;
    integer zd_toggles;

    integer base_ACC, pa_ACC;
    integer vector_count;
    integer valid_count, invalid_count, zero_count;
    integer fail_count;

    integer baseline_total, pa_total;
    integer reduction_percent;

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

    task reset_counters;
        begin
            base_A = 0;
            base_B = 0;
            base_P = 0;

            pa_A = 0;
            pa_B = 0;
            pa_P = 0;

            iso_A = 0;
            iso_B = 0;
            zd_toggles = 0;

            base_ACC = 0;
            pa_ACC = 0;

            vector_count = 0;
            valid_count = 0;
            invalid_count = 0;
            zero_count = 0;
            fail_count = 0;
        end
    endtask

    task initialize_previous;
        begin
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

            prev_iso_A =
                proposed_inst.isolated_clm_inst.isolated_activation;
            prev_iso_B =
                proposed_inst.isolated_clm_inst.isolated_weight;

            prev_zero_detect = zero_detect;

            prev_base_acc = baseline_acc;
            prev_pa_acc = pa_clm_acc;
        end
    endtask

    task apply_vector;
        input integer input_a;
        input integer input_b;
        input integer input_valid;

        reg [2:0] current_base_A;
        reg [2:0] current_base_B;
        reg [5:0] current_base_P;

        reg [2:0] current_pa_A;
        reg [2:0] current_pa_B;
        reg [5:0] current_pa_P;

        reg [3:0] current_iso_A;
        reg [3:0] current_iso_B;

        begin
            @(negedge clk);

            activation = input_a;
            weight = input_b;
            valid = input_valid;

            #1;

            // Sample conventional multiplier core.
            current_base_A =
                baseline_inst.multiplier_inst.core_inst.A;
            current_base_B =
                baseline_inst.multiplier_inst.core_inst.B;
            current_base_P =
                baseline_inst.multiplier_inst.core_inst.P;

            // Sample PA-CLM multiplier core.
            current_pa_A =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.A;
            current_pa_B =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.B;
            current_pa_P =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.P;

            // Sample isolated 4-bit operands.
            current_iso_A =
                proposed_inst.isolated_clm_inst.isolated_activation;
            current_iso_B =
                proposed_inst.isolated_clm_inst.isolated_weight;

            // Conventional datapath transitions.
            base_A = base_A +
                count3(current_base_A ^ prev_base_A);

            base_B = base_B +
                count3(current_base_B ^ prev_base_B);

            base_P = base_P +
                count6(current_base_P ^ prev_base_P);

            // PA-CLM datapath transitions.
            pa_A = pa_A +
                count3(current_pa_A ^ prev_pa_A);

            pa_B = pa_B +
                count3(current_pa_B ^ prev_pa_B);

            pa_P = pa_P +
                count6(current_pa_P ^ prev_pa_P);

            // Separate operand-isolation activity.
            iso_A = iso_A +
                count4(current_iso_A ^ prev_iso_A);

            iso_B = iso_B +
                count4(current_iso_B ^ prev_iso_B);

            zd_toggles = zd_toggles +
                (zero_detect ^ prev_zero_detect);

            prev_base_A = current_base_A;
            prev_base_B = current_base_B;
            prev_base_P = current_base_P;

            prev_pa_A = current_pa_A;
            prev_pa_B = current_pa_B;
            prev_pa_P = current_pa_P;

            prev_iso_A = current_iso_A;
            prev_iso_B = current_iso_B;
            prev_zero_detect = zero_detect;

            if (input_valid)
                valid_count = valid_count + 1;
            else
                invalid_count = invalid_count + 1;

            if ((input_a == 0) || (input_b == 0))
                zero_count = zero_count + 1;

            @(posedge clk);
            #1;

            // Measure accumulator transitions separately.
            base_ACC = base_ACC +
                count32(baseline_acc ^ prev_base_acc);

            pa_ACC = pa_ACC +
                count32(pa_clm_acc ^ prev_pa_acc);

            prev_base_acc = baseline_acc;
            prev_pa_acc = pa_clm_acc;

            if (baseline_acc !== pa_clm_acc) begin
                $display(
                    "MISMATCH: A=%0d B=%0d valid=%0d baseline=%0d PA=%0d",
                    input_a, input_b, input_valid,
                    baseline_acc, pa_clm_acc
                );

                fail_count = fail_count + 1;
            end

            vector_count = vector_count + 1;
        end
    endtask

    task run_scenario;
        input integer requested_zero_percent;
        begin

            zero_percent = requested_zero_percent;
            zero_limit = (200 * zero_percent) / 100;

            reset_counters();

            // Reset both architectures.
            @(negedge clk);
            rst = 1;
            valid = 0;
            activation = 0;
            weight = 0;

            @(posedge clk);
            #1;

            @(negedge clk);
            rst = 0;
            #1;

            initialize_previous();

            for (i = 0; i < 200; i = i + 1) begin

		a = ((i * 5) % 16) - 8;
		b = ((i * 7) % 16) - 8;

                // Ensure nonzero operands initially.
                if (a == 0) a = 1;
                if (b == 0) b = -1;

                // Apply the exact zero-operand percentage.
                if (i < zero_limit) begin
                    if ((i % 2) == 0)
                        a = 0;
                    else
                        b = 0;
                end

                // 20% invalid cycles, distributed throughout.
                if ((i % 5) == 0)
                    apply_vector(a, b, 0);
                else
                    apply_vector(a, b, 1);

            end

            baseline_total = base_A + base_B + base_P;
            pa_total = pa_A + pa_B + pa_P;

            $display("");
            $display("========================================");
            $display("ZERO OPERAND RATE: %0d%%", zero_percent);
            $display("========================================");

            $display("Operations             : %0d", vector_count);
            $display("Valid cycles           : %0d", valid_count);
            $display("Invalid cycles         : %0d", invalid_count);
            $display("Zero-operand operations: %0d", zero_count);

            $display("");
            $display("BASELINE CORE ACTIVITY");
            $display("A transitions          : %0d", base_A);
            $display("B transitions          : %0d", base_B);
            $display("P transitions          : %0d", base_P);
            $display("Total core transitions : %0d", baseline_total);

            $display("");
            $display("PA-CLM CORE ACTIVITY");
            $display("A transitions          : %0d", pa_A);
            $display("B transitions          : %0d", pa_B);
            $display("P transitions          : %0d", pa_P);
            $display("Total core transitions : %0d", pa_total);

            $display("");
            $display("PA-CLM CONTROL ACTIVITY");
            $display("Isolated A transitions : %0d", iso_A);
            $display("Isolated B transitions : %0d", iso_B);
            $display("Zero detector toggles  : %0d", zd_toggles);

            $display("");
            $display("ACCUMULATOR ACTIVITY");
            $display("Baseline transitions   : %0d", base_ACC);
            $display("PA-CLM transitions     : %0d", pa_ACC);

            if (baseline_total > 0) begin
                reduction_percent =
                    ((baseline_total - pa_total) * 100)
                    / baseline_total;

                $display(
                    "Core transition reduction: %0d%%",
                    reduction_percent
                );
            end
            else begin
                $display("Core transition reduction: N/A");
            end

            $display("Functional mismatches  : %0d", fail_count);

            if (fail_count == 0)
                $display("FUNCTIONAL RESULT: PASS");
            else
                $display("FUNCTIONAL RESULT: FAIL");

            $display("========================================");

        end
    endtask

    initial begin

        $dumpfile("simulation/switching_activity_quantized.vcd");
        $dumpvars(0, tb_switching_activity_quantized);

        rst = 0;
        valid = 0;
        activation = 0;
        weight = 0;

        run_scenario(0);
        run_scenario(25);
        run_scenario(50);
        run_scenario(75);
        run_scenario(100);

        $display("");
        $display("ALL SWITCHING ACTIVITY SCENARIOS COMPLETED");

        $finish;

    end

endmodule
