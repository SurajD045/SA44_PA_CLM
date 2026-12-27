
`timescale 1ns/1ps

module tb_interleaved_switching;

    reg clk, rst, valid;
    reg signed [3:0] activation, weight;

    wire signed [31:0] baseline_acc;
    wire signed [31:0] pa_acc;
    wire zero_detect;

    integer i, j;
    integer percentage;
    integer period;
    integer valid_slots;

    integer base_A, base_B, base_P, base_ACC;
    integer pa_A, pa_B, pa_P, pa_ACC;
    integer iso_A, iso_B;

    integer vector_count, fail_count;

    reg [2:0] prev_base_A, prev_base_B;
    reg [5:0] prev_base_P;

    reg [2:0] prev_pa_A, prev_pa_B;
    reg [5:0] prev_pa_P;

    reg [3:0] prev_iso_A, prev_iso_B;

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
        .accumulator(pa_acc),
        .zero_detect(zero_detect)
    );

    always #5 clk = ~clk;

    function integer count3;
        input [2:0] value;
        begin
            count3 = value[0] + value[1] + value[2];
        end
    endfunction

    function integer count6;
        input [5:0] value;
        begin
            count6 = value[0] + value[1] + value[2]
                   + value[3] + value[4] + value[5];
        end
    endfunction

    function integer count4;
        input [3:0] value;
        begin
            count4 = value[0] + value[1]
                   + value[2] + value[3];
        end
    endfunction

    function integer count32;
        input [31:0] value;
        integer k;
        begin
            count32 = 0;
            for (k=0; k<32; k=k+1)
                count32 = count32 + value[k];
        end
    endfunction

    task initialize_previous;
        begin
            prev_base_A = baseline_inst.multiplier_inst.core_inst.A;
            prev_base_B = baseline_inst.multiplier_inst.core_inst.B;
            prev_base_P = baseline_inst.multiplier_inst.core_inst.P;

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

            prev_base_acc = baseline_acc;
            prev_pa_acc = pa_acc;
        end
    endtask

    task reset_counters;
        begin
            base_A=0; base_B=0; base_P=0; base_ACC=0;
            pa_A=0; pa_B=0; pa_P=0; pa_ACC=0;
            iso_A=0; iso_B=0;
            vector_count=0;
            fail_count=0;
        end
    endtask

    task apply_vector;
        input integer a;
        input integer b;
        input integer v;

        reg [2:0] current_base_A, current_base_B;
        reg [5:0] current_base_P;

        reg [2:0] current_pa_A, current_pa_B;
        reg [5:0] current_pa_P;

        reg [3:0] current_iso_A, current_iso_B;

        begin
            @(negedge clk);

            activation = a;
            weight = b;
            valid = v;

            #1;

            current_base_A =
                baseline_inst.multiplier_inst.core_inst.A;
            current_base_B =
                baseline_inst.multiplier_inst.core_inst.B;
            current_base_P =
                baseline_inst.multiplier_inst.core_inst.P;

            current_pa_A =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.A;
            current_pa_B =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.B;
            current_pa_P =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.P;

            current_iso_A =
                proposed_inst.isolated_clm_inst.isolated_activation;
            current_iso_B =
                proposed_inst.isolated_clm_inst.isolated_weight;

            base_A = base_A + count3(current_base_A ^ prev_base_A);
            base_B = base_B + count3(current_base_B ^ prev_base_B);
            base_P = base_P + count6(current_base_P ^ prev_base_P);

            pa_A = pa_A + count3(current_pa_A ^ prev_pa_A);
            pa_B = pa_B + count3(current_pa_B ^ prev_pa_B);
            pa_P = pa_P + count6(current_pa_P ^ prev_pa_P);

            iso_A = iso_A + count4(current_iso_A ^ prev_iso_A);
            iso_B = iso_B + count4(current_iso_B ^ prev_iso_B);

            prev_base_A = current_base_A;
            prev_base_B = current_base_B;
            prev_base_P = current_base_P;

            prev_pa_A = current_pa_A;
            prev_pa_B = current_pa_B;
            prev_pa_P = current_pa_P;

            prev_iso_A = current_iso_A;
            prev_iso_B = current_iso_B;

            @(posedge clk);
            #1;

            base_ACC = base_ACC +
                count32(baseline_acc ^ prev_base_acc);

            pa_ACC = pa_ACC +
                count32(pa_acc ^ prev_pa_acc);

            prev_base_acc = baseline_acc;
            prev_pa_acc = pa_acc;

            if (baseline_acc !== pa_acc) begin
                $display(
                    "MISMATCH: A=%0d B=%0d valid=%0d",
                    a, b, v
                );
                fail_count = fail_count + 1;
            end

            vector_count = vector_count + 1;
        end
    endtask

    task run_scenario;
        input integer valid_percentage;

        integer a, b, v;

        begin
            reset_counters();

            @(negedge clk);
            rst=1;
            valid=0;
            activation=0;
            weight=0;

            @(posedge clk);
            #1;

            @(negedge clk);
            rst=0;

            #1;
            initialize_previous();

            period = 100 / valid_percentage;
            valid_slots = valid_percentage / 100;

            for (i=0; i<200; i=i+1) begin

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

                apply_vector(a,b,v);

            end

            $display("");
            $display("INTERLEAVED VALID RATE: %0d%%",
                     valid_percentage);

            $display("Vectors tested: %0d", vector_count);

            $display("Baseline CLM A/B/P: %0d",
                     base_A + base_B + base_P);

            $display("PA-CLM CLM A/B/P: %0d",
                     pa_A + pa_B + pa_P);

            $display("Baseline accumulator: %0d", base_ACC);
            $display("PA-CLM accumulator: %0d", pa_ACC);

            $display("PA isolated operands: %0d",
                     iso_A + iso_B);

            $display("Functional mismatches: %0d", fail_count);

            $display("--------------------------------");

        end
    endtask

    initial begin

        $dumpfile("simulation/interleaved_switching.vcd");
        $dumpvars(0, tb_interleaved_switching);

        clk=0;
        rst=0;
        valid=0;
        activation=0;
        weight=0;

        run_scenario(100);
        run_scenario(75);
        run_scenario(50);
        run_scenario(25);

        $display("");
        $display("INTERLEAVED SWITCHING EXPERIMENT COMPLETE");

        $finish;

    end

endmodule

