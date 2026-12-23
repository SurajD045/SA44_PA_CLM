`timescale 1ns/1ps

module tb_adder;

reg  [3:0] a, b;
wire [4:0] sum;

integer i, j;

adder uut (
    .a(a),
    .b(b),
    .sum(sum)
);

initial begin
    $dumpfile("simulation/adder.vcd");
    $dumpvars(0, tb_adder);

    for (i = 0; i < 16; i = i + 1) begin
        for (j = 0; j < 16; j = j + 1) begin
            a = i;
            b = j;
            #10;

            if (sum !== (i + j))
                $display("FAIL: a=%0d b=%0d sum=%0d", a, b, sum);
        end
    end

    $display("Adder verification completed.");
    $finish;
end

endmodule
