`timescale 1ns/1ps

module tb_quantized_mac;

    reg clk;
    reg rst;
    reg valid;

    reg signed [3:0] activation;
    reg signed [3:0] weight;

    wire signed [31:0] accumulator;
    wire zero_detect;

    reg [63:0] vectors [0:1023];
    reg [63:0] current_vector;

    reg signed [31:0] expected_accumulator;

    integer i;
    integer passed;
    integer failed;
    integer file_status;

    reg [1023:0] filename;

    pa_clm_mac dut (
        .clk(clk),
        .rst(rst),
        .valid(valid),
        .activation(activation),
        .weight(weight),
        .accumulator(accumulator),
        .zero_detect(zero_detect)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 0;
        valid = 0;
        activation = 0;
        weight = 0;

        passed = 0;
        failed = 0;

        file_status = $value$plusargs("VEC=%s", filename);

        if (!file_status) begin
            $display("ERROR: Provide vector file using +VEC=");
            $finish;
        end

        $readmemh(filename, vectors);

        for (i = 0; i < 1024; i = i + 1) begin

            @(negedge clk);

            current_vector = vectors[i];

            rst = current_vector[41];
            valid = current_vector[40];

            activation = current_vector[39:36];
            weight = current_vector[35:32];

            expected_accumulator = current_vector[31:0];

            #1;

            // Verify zero detector.
            if (zero_detect !==
                ((activation == 0) || (weight == 0))) begin

                $display(
                    "ZERO DETECTOR FAIL at test %0d",
                    i
                );

                failed = failed + 1;
            end

            @(posedge clk);
            #1;

            if (accumulator !== expected_accumulator) begin

                $display(
                    "MAC FAIL at test %0d: A=%0d W=%0d Valid=%b Expected=%0d Actual=%0d",
                    i,
                    activation,
                    weight,
                    valid,
                    expected_accumulator,
                    accumulator
                );

                failed = failed + 1;

            end
            else begin
                passed = passed + 1;
            end

        end

        $display("--------------------------------");
        $display("QUANTIZED PA-CLM MAC VERIFICATION");
        $display("Tests passed : %0d", passed);
        $display("Tests failed : %0d", failed);
        $display("--------------------------------");

        if (failed == 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: FAIL");

        $finish;

    end

endmodule
