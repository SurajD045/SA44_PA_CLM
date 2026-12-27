
`timescale 1ns/1ps

module tb_switching_activity_signed;

    reg clk, rst, valid;
    reg signed [3:0] activation, weight;

    wire signed [31:0] baseline_acc;
    wire signed [31:0] pa_clm_acc;
    wire zero_detect;

    integer i, j;
    integer vector_count, fail_count;

    // Matched datapath transition counters
    integer base_A, base_B, base_P;
    integer base_abs_A, base_abs_B;
    integer base_mag_P, base_product;

    integer pa_A, pa_B, pa_P;
    integer pa_abs_A, pa_abs_B;
    integer pa_mag_P, pa_product;

    // Additional PA-CLM activity
    integer iso_A, iso_B, zd_toggles;

    // Accumulator activity
    integer base_ACC, pa_ACC;

    // Previous signal values
    reg [2:0] prev_base_A, prev_base_B;
    reg [5:0] prev_base_P;

    reg [3:0] prev_base_abs_A, prev_base_abs_B;
    reg [7:0] prev_base_mag_P;
    reg [7:0] prev_base_product;

    reg [2:0] prev_pa_A, prev_pa_B;
    reg [5:0] prev_pa_P;

    reg [3:0] prev_pa_abs_A, prev_pa_abs_B;
    reg [7:0] prev_pa_mag_P;
    reg [7:0] prev_pa_product;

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

    function integer count8;
        input [7:0] value;
        integer k;
        begin
            count8 = 0;
            for (k = 0; k < 8; k = k + 1)
                count8 = count8 + value[k];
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

    task initialize_previous;
        begin
            prev_base_abs_A =
                baseline_inst.multiplier_inst.abs_activation;
            prev_base_abs_B =
                baseline_inst.multiplier_inst.abs_weight;

            prev_base_A =
                baseline_inst.multiplier_inst.core_inst.A;
            prev_base_B =
                baseline_inst.multiplier_inst.core_inst.B;
            prev_base_P =
                baseline_inst.multiplier_inst.core_inst.P;

            prev_base_mag_P =
                baseline_inst.multiplier_inst.magnitude_product;
            prev_base_product =
                baseline_inst.multiplier_inst.product;

            prev_pa_abs_A =
                proposed_inst.isolated_clm_inst.clm_inst.abs_activation;
            prev_pa_abs_B =
                proposed_inst.isolated_clm_inst.clm_inst.abs_weight;

            prev_pa_A =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.A;
            prev_pa_B =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.B;
            prev_pa_P =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.P;

            prev_pa_mag_P =
                proposed_inst.isolated_clm_inst.clm_inst.magnitude_product;
            prev_pa_product =
                proposed_inst.isolated_clm_inst.product;

            prev_iso_A =
                proposed_inst.isolated_clm_inst.isolated_activation;
            prev_iso_B =
                proposed_inst.isolated_clm_inst.isolated_weight;

            prev_zero_detect = zero_detect;

            prev_base_acc = baseline_acc;
            prev_pa_acc = pa_clm_acc;
        end
    endtask

    task sample_datapath;
        reg [3:0] bAbsA, bAbsB, pAbsA, pAbsB;
        reg [2:0] bA, bB, pA, pB;
        reg [5:0] bP, pP;
        reg [7:0] bMagP, pMagP, bProd, pProd;
        reg [3:0] isoA, isoB;
        reg zd;

        begin
            bAbsA = baseline_inst.multiplier_inst.abs_activation;
            bAbsB = baseline_inst.multiplier_inst.abs_weight;

            bA = baseline_inst.multiplier_inst.core_inst.A;
            bB = baseline_inst.multiplier_inst.core_inst.B;
            bP = baseline_inst.multiplier_inst.core_inst.P;

            bMagP = baseline_inst.multiplier_inst.magnitude_product;
            bProd = baseline_inst.multiplier_inst.product;

            pAbsA =
                proposed_inst.isolated_clm_inst.clm_inst.abs_activation;
            pAbsB =
                proposed_inst.isolated_clm_inst.clm_inst.abs_weight;

            pA =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.A;
            pB =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.B;
            pP =
                proposed_inst.isolated_clm_inst.clm_inst.core_inst.P;

            pMagP =
                proposed_inst.isolated_clm_inst.clm_inst.magnitude_product;
            pProd = proposed_inst.isolated_clm_inst.product;

            isoA = proposed_inst.isolated_clm_inst.isolated_activation;
            isoB = proposed_inst.isolated_clm_inst.isolated_weight;

            zd = zero_detect;

            base_abs_A = base_abs_A + count4(bAbsA ^ prev_base_abs_A);
            base_abs_B = base_abs_B + count4(bAbsB ^ prev_base_abs_B);

            base_A = base_A + count3(bA ^ prev_base_A);
            base_B = base_B + count3(bB ^ prev_base_B);
            base_P = base_P + count6(bP ^ prev_base_P);

            base_mag_P = base_mag_P + count8(bMagP ^ prev_base_mag_P);
            base_product = base_product + count8(bProd ^ prev_base_product);

            pa_abs_A = pa_abs_A + count4(pAbsA ^ prev_pa_abs_A);
            pa_abs_B = pa_abs_B + count4(pAbsB ^ prev_pa_abs_B);

            pa_A = pa_A + count3(pA ^ prev_pa_A);
            pa_B = pa_B + count3(pB ^ prev_pa_B);
            pa_P = pa_P + count6(pP ^ prev_pa_P);

            pa_mag_P = pa_mag_P + count8(pMagP ^ prev_pa_mag_P);
            pa_product = pa_product + count8(pProd ^ prev_pa_product);

            iso_A = iso_A + count4(isoA ^ prev_iso_A);
            iso_B = iso_B + count4(isoB ^ prev_iso_B);

            zd_toggles = zd_toggles + (zd ^ prev_zero_detect);

            prev_base_abs_A = bAbsA;
            prev_base_abs_B = bAbsB;
            prev_base_A = bA;
            prev_base_B = bB;
            prev_base_P = bP;
            prev_base_mag_P = bMagP;
            prev_base_product = bProd;

            prev_pa_abs_A = pAbsA;
            prev_pa_abs_B = pAbsB;
            prev_pa_A = pA;
            prev_pa_B = pB;
            prev_pa_P = pP;
            prev_pa_mag_P = pMagP;
            prev_pa_product = pProd;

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
                $display(
                    "MISMATCH: A=%0d B=%0d BASE=%0d PA=%0d",
                    a, b, baseline_acc, pa_clm_acc
                );
                fail_count = fail_count + 1;
            end

            vector_count = vector_count + 1;
        end
    endtask

    task reset_counters;
        begin
            base_A=0; base_B=0; base_P=0;
            base_abs_A=0; base_abs_B=0;
            base_mag_P=0; base_product=0;

            pa_A=0; pa_B=0; pa_P=0;
            pa_abs_A=0; pa_abs_B=0;
            pa_mag_P=0; pa_product=0;

            iso_A=0; iso_B=0; zd_toggles=0;

            base_ACC=0; pa_ACC=0;

            vector_count=0;
            fail_count=0;
        end
    endtask

    initial begin

        $dumpfile("simulation/switching_activity_signed.vcd");
        $dumpvars(0, tb_switching_activity_signed);

        clk=0;
        rst=0;
        valid=0;
        activation=0;
        weight=0;

        reset_counters();

        @(negedge clk);
        rst=1;

        @(posedge clk);
        #1;

        @(negedge clk);
        rst=0;

        #1;
        initialize_previous();

        // Exhaustive signed INT4 input combinations.
        for (i=-8; i<=7; i=i+1) begin
            for (j=-8; j<=7; j=j+1) begin
                apply_vector(i,j);
            end
        end

        $display("");
        $display("========================================");
        $display("SIGNED INT4 SWITCHING ACTIVITY RESULTS");
        $display("========================================");

        $display("Input vectors: %0d", vector_count);
        $display("Functional mismatches: %0d", fail_count);

        $display("");
        $display("BASELINE MATCHED DATAPATH:");
        $display("Absolute conversion: %0d", base_abs_A + base_abs_B);
        $display("CLM A/B/P: %0d", base_A + base_B + base_P);
        $display("Magnitude product: %0d", base_mag_P);
        $display("Signed product: %0d", base_product);
        $display("Accumulator: %0d", base_ACC);

        $display("");
        $display("PA-CLM MATCHED DATAPATH:");
        $display("Absolute conversion: %0d", pa_abs_A + pa_abs_B);
        $display("CLM A/B/P: %0d", pa_A + pa_B + pa_P);
        $display("Magnitude product: %0d", pa_mag_P);
        $display("Signed product: %0d", pa_product);
        $display("Accumulator: %0d", pa_ACC);

        $display("");
        $display("ADDITIONAL PA-CLM ACTIVITY:");
        $display("Isolated operands: %0d", iso_A + iso_B);
        $display("Zero detector: %0d", zd_toggles);

        $display("========================================");

        $finish;

    end

endmodule

