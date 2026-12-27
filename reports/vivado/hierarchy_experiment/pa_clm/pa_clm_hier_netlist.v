// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2025.2 (lin64) Build 6299465 Fri Nov 14 12:34:56 MST 2025
// Date        : Sat Dec 26 23:21:06 2026
// Host        : suraj-ASUS-TUF-Gaming-F16-FX607VJB-FX607VJB running 64-bit Ubuntu 22.04.5 LTS
// Command     : write_verilog -force
//               /home/suraj/SA44_PA_CLM/reports/vivado/hierarchy_experiment/pa_clm/pa_clm_hier_netlist.v
// Design      : pa_clm_mac
// Purpose     : This is a Verilog netlist of the current design or from a specific cell of the design. The output is an
//               IEEE 1364-2001 compliant Verilog HDL file that contains netlist information obtained from the input
//               design files.
// Device      : xc7a35tcpg236-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module clm_core
   (A,
    B,
    P);
  input [2:0]A;
  input [2:0]B;
  output [5:0]P;

  wire [2:0]A;
  wire [2:0]B;
  wire [5:0]P;

  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT2 #(
    .INIT(4'h8)) 
    g0_b0
       (.I0(B[0]),
        .I1(A[0]),
        .O(P[0]));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT4 #(
    .INIT(16'h6AC0)) 
    g0_b1
       (.I0(B[0]),
        .I1(B[1]),
        .I2(A[0]),
        .I3(A[1]),
        .O(P[1]));
  LUT6 #(
    .INIT(64'h1E665AAAB4CCF000)) 
    g0_b2
       (.I0(B[0]),
        .I1(B[1]),
        .I2(B[2]),
        .I3(A[0]),
        .I4(A[1]),
        .I5(A[2]),
        .O(P[2]));
  LUT6 #(
    .INIT(64'h54B46CCC38F00000)) 
    g0_b3
       (.I0(B[0]),
        .I1(B[1]),
        .I2(B[2]),
        .I3(A[0]),
        .I4(A[1]),
        .I5(A[2]),
        .O(P[3]));
  LUT6 #(
    .INIT(64'h983870F0C0000000)) 
    g0_b4
       (.I0(B[0]),
        .I1(B[1]),
        .I2(B[2]),
        .I3(A[0]),
        .I4(A[1]),
        .I5(A[2]),
        .O(P[4]));
  LUT6 #(
    .INIT(64'hE0C0800000000000)) 
    g0_b5
       (.I0(B[0]),
        .I1(B[1]),
        .I2(B[2]),
        .I3(A[0]),
        .I4(A[1]),
        .I5(A[2]),
        .O(P[5]));
endmodule

module clm_isolated
   (clk_valid,
    activation,
    weight,
    product,
    zero_detect,
    isolated_activation,
    isolated_weight);
  input clk_valid;
  input [3:0]activation;
  input [3:0]weight;
  output [7:0]product;
  output zero_detect;
  output [3:0]isolated_activation;
  output [3:0]isolated_weight;

  wire \<const0> ;
  wire [3:0]activation;
  wire clk_valid;
  wire clm_inst_i_1_n_0;
  wire clm_inst_i_2_n_0;
  wire clm_inst_i_3_n_0;
  wire clm_inst_i_4_n_0;
  wire clm_inst_i_5_n_0;
  wire clm_inst_i_6_n_0;
  wire clm_inst_i_7_n_0;
  wire clm_inst_i_8_n_0;
  wire [7:0]product;
  wire [3:0]weight;
  wire zero_detect;

  assign isolated_activation[3] = \<const0> ;
  assign isolated_activation[2] = \<const0> ;
  assign isolated_activation[1] = \<const0> ;
  assign isolated_activation[0] = \<const0> ;
  assign isolated_weight[3] = \<const0> ;
  assign isolated_weight[2] = \<const0> ;
  assign isolated_weight[1] = \<const0> ;
  assign isolated_weight[0] = \<const0> ;
  GND GND
       (.G(\<const0> ));
  clm_signed clm_inst
       (.activation({clm_inst_i_1_n_0,clm_inst_i_2_n_0,clm_inst_i_3_n_0,clm_inst_i_4_n_0}),
        .product(product),
        .weight({clm_inst_i_5_n_0,clm_inst_i_6_n_0,clm_inst_i_7_n_0,clm_inst_i_8_n_0}));
  (* SOFT_HLUTNM = "soft_lutpair6" *) 
  LUT3 #(
    .INIT(8'h40)) 
    clm_inst_i_1
       (.I0(zero_detect),
        .I1(clk_valid),
        .I2(activation[3]),
        .O(clm_inst_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair6" *) 
  LUT3 #(
    .INIT(8'h40)) 
    clm_inst_i_2
       (.I0(zero_detect),
        .I1(clk_valid),
        .I2(activation[2]),
        .O(clm_inst_i_2_n_0));
  (* SOFT_HLUTNM = "soft_lutpair5" *) 
  LUT3 #(
    .INIT(8'h40)) 
    clm_inst_i_3
       (.I0(zero_detect),
        .I1(clk_valid),
        .I2(activation[1]),
        .O(clm_inst_i_3_n_0));
  (* SOFT_HLUTNM = "soft_lutpair5" *) 
  LUT3 #(
    .INIT(8'h40)) 
    clm_inst_i_4
       (.I0(zero_detect),
        .I1(clk_valid),
        .I2(activation[0]),
        .O(clm_inst_i_4_n_0));
  (* SOFT_HLUTNM = "soft_lutpair7" *) 
  LUT3 #(
    .INIT(8'h40)) 
    clm_inst_i_5
       (.I0(zero_detect),
        .I1(clk_valid),
        .I2(weight[3]),
        .O(clm_inst_i_5_n_0));
  (* SOFT_HLUTNM = "soft_lutpair7" *) 
  LUT3 #(
    .INIT(8'h40)) 
    clm_inst_i_6
       (.I0(zero_detect),
        .I1(clk_valid),
        .I2(weight[2]),
        .O(clm_inst_i_6_n_0));
  (* SOFT_HLUTNM = "soft_lutpair8" *) 
  LUT3 #(
    .INIT(8'h40)) 
    clm_inst_i_7
       (.I0(zero_detect),
        .I1(clk_valid),
        .I2(weight[1]),
        .O(clm_inst_i_7_n_0));
  (* SOFT_HLUTNM = "soft_lutpair8" *) 
  LUT3 #(
    .INIT(8'h40)) 
    clm_inst_i_8
       (.I0(zero_detect),
        .I1(clk_valid),
        .I2(weight[0]),
        .O(clm_inst_i_8_n_0));
  zero_detector zd_inst
       (.activation(activation),
        .weight(weight),
        .zero_detect(zero_detect));
endmodule

module clm_signed
   (activation,
    weight,
    product);
  input [3:0]activation;
  input [3:0]weight;
  output [7:0]product;

  wire [3:0]activation;
  wire core_inst_i_1_n_0;
  wire core_inst_i_2_n_0;
  wire core_inst_i_3_n_0;
  wire core_inst_i_4_n_0;
  wire [5:0]core_product;
  wire [7:0]product;
  wire \product[2]_INST_0_i_1_n_0 ;
  wire \product[2]_INST_0_i_2_n_0 ;
  wire \product[6]_INST_0_i_1_n_0 ;
  wire \product[6]_INST_0_i_2_n_0 ;
  wire \product[7]_INST_0_i_1_n_0 ;
  wire \product[7]_INST_0_i_2_n_0 ;
  wire \product[7]_INST_0_i_3_n_0 ;
  wire \product[7]_INST_0_i_4_n_0 ;
  wire \product[7]_INST_0_i_5_n_0 ;
  wire [3:0]weight;

  clm_core core_inst
       (.A({core_inst_i_1_n_0,core_inst_i_2_n_0,activation[0]}),
        .B({core_inst_i_3_n_0,core_inst_i_4_n_0,weight[0]}),
        .P(core_product));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT4 #(
    .INIT(16'h56AA)) 
    core_inst_i_1
       (.I0(activation[2]),
        .I1(activation[1]),
        .I2(activation[0]),
        .I3(activation[3]),
        .O(core_inst_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT3 #(
    .INIT(8'h78)) 
    core_inst_i_2
       (.I0(activation[0]),
        .I1(activation[3]),
        .I2(activation[1]),
        .O(core_inst_i_2_n_0));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT4 #(
    .INIT(16'h666A)) 
    core_inst_i_3
       (.I0(weight[2]),
        .I1(weight[3]),
        .I2(weight[1]),
        .I3(weight[0]),
        .O(core_inst_i_3_n_0));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT3 #(
    .INIT(8'h78)) 
    core_inst_i_4
       (.I0(weight[0]),
        .I1(weight[3]),
        .I2(weight[1]),
        .O(core_inst_i_4_n_0));
  LUT6 #(
    .INIT(64'h8888888888808888)) 
    \product[0]_INST_0 
       (.I0(core_product[0]),
        .I1(\product[2]_INST_0_i_2_n_0 ),
        .I2(activation[0]),
        .I3(activation[1]),
        .I4(activation[3]),
        .I5(activation[2]),
        .O(product[0]));
  LUT6 #(
    .INIT(64'h00009F0000006000)) 
    \product[1]_INST_0 
       (.I0(weight[3]),
        .I1(activation[3]),
        .I2(core_product[0]),
        .I3(\product[2]_INST_0_i_2_n_0 ),
        .I4(\product[2]_INST_0_i_1_n_0 ),
        .I5(core_product[1]),
        .O(product[1]));
  LUT6 #(
    .INIT(64'h050600000A0A0000)) 
    \product[2]_INST_0 
       (.I0(core_product[2]),
        .I1(core_product[0]),
        .I2(\product[2]_INST_0_i_1_n_0 ),
        .I3(core_product[1]),
        .I4(\product[2]_INST_0_i_2_n_0 ),
        .I5(\product[6]_INST_0_i_2_n_0 ),
        .O(product[2]));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT4 #(
    .INIT(16'h0010)) 
    \product[2]_INST_0_i_1 
       (.I0(activation[0]),
        .I1(activation[1]),
        .I2(activation[3]),
        .I3(activation[2]),
        .O(\product[2]_INST_0_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT4 #(
    .INIT(16'hFFFD)) 
    \product[2]_INST_0_i_2 
       (.I0(weight[3]),
        .I1(weight[2]),
        .I2(weight[0]),
        .I3(weight[1]),
        .O(\product[2]_INST_0_i_2_n_0 ));
  LUT4 #(
    .INIT(16'hA99A)) 
    \product[3]_INST_0 
       (.I0(\product[7]_INST_0_i_2_n_0 ),
        .I1(\product[7]_INST_0_i_3_n_0 ),
        .I2(activation[3]),
        .I3(weight[3]),
        .O(product[3]));
  LUT5 #(
    .INIT(32'hAA5959AA)) 
    \product[4]_INST_0 
       (.I0(\product[7]_INST_0_i_4_n_0 ),
        .I1(\product[7]_INST_0_i_3_n_0 ),
        .I2(\product[7]_INST_0_i_2_n_0 ),
        .I3(activation[3]),
        .I4(weight[3]),
        .O(product[4]));
  LUT6 #(
    .INIT(64'hAAAA55655565AAAA)) 
    \product[5]_INST_0 
       (.I0(\product[7]_INST_0_i_1_n_0 ),
        .I1(\product[7]_INST_0_i_2_n_0 ),
        .I2(\product[7]_INST_0_i_3_n_0 ),
        .I3(\product[7]_INST_0_i_4_n_0 ),
        .I4(activation[3]),
        .I5(weight[3]),
        .O(product[5]));
  LUT6 #(
    .INIT(64'hFFFFFFEFAAAAAAAA)) 
    \product[6]_INST_0 
       (.I0(\product[6]_INST_0_i_1_n_0 ),
        .I1(\product[7]_INST_0_i_4_n_0 ),
        .I2(\product[7]_INST_0_i_3_n_0 ),
        .I3(\product[7]_INST_0_i_2_n_0 ),
        .I4(\product[7]_INST_0_i_1_n_0 ),
        .I5(\product[6]_INST_0_i_2_n_0 ),
        .O(product[6]));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT5 #(
    .INIT(32'h00000004)) 
    \product[6]_INST_0_i_1 
       (.I0(activation[2]),
        .I1(activation[3]),
        .I2(activation[1]),
        .I3(activation[0]),
        .I4(\product[2]_INST_0_i_2_n_0 ),
        .O(\product[6]_INST_0_i_1_n_0 ));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT2 #(
    .INIT(4'h6)) 
    \product[6]_INST_0_i_2 
       (.I0(activation[3]),
        .I1(weight[3]),
        .O(\product[6]_INST_0_i_2_n_0 ));
  LUT6 #(
    .INIT(64'h6666666666606666)) 
    \product[7]_INST_0 
       (.I0(weight[3]),
        .I1(activation[3]),
        .I2(\product[7]_INST_0_i_1_n_0 ),
        .I3(\product[7]_INST_0_i_2_n_0 ),
        .I4(\product[7]_INST_0_i_3_n_0 ),
        .I5(\product[7]_INST_0_i_4_n_0 ),
        .O(product[7]));
  LUT6 #(
    .INIT(64'hFFBF0080CFB0CFB0)) 
    \product[7]_INST_0_i_1 
       (.I0(core_inst_i_3_n_0),
        .I1(\product[7]_INST_0_i_5_n_0 ),
        .I2(activation[3]),
        .I3(activation[2]),
        .I4(core_product[5]),
        .I5(\product[2]_INST_0_i_2_n_0 ),
        .O(\product[7]_INST_0_i_1_n_0 ));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    \product[7]_INST_0_i_2 
       (.I0(weight[0]),
        .I1(\product[2]_INST_0_i_1_n_0 ),
        .I2(core_product[3]),
        .I3(\product[2]_INST_0_i_2_n_0 ),
        .I4(activation[0]),
        .O(\product[7]_INST_0_i_2_n_0 ));
  LUT5 #(
    .INIT(32'hFFFF01FF)) 
    \product[7]_INST_0_i_3 
       (.I0(core_product[1]),
        .I1(core_product[0]),
        .I2(core_product[2]),
        .I3(\product[2]_INST_0_i_2_n_0 ),
        .I4(\product[2]_INST_0_i_1_n_0 ),
        .O(\product[7]_INST_0_i_3_n_0 ));
  LUT5 #(
    .INIT(32'hB8BBB888)) 
    \product[7]_INST_0_i_4 
       (.I0(core_inst_i_4_n_0),
        .I1(\product[2]_INST_0_i_1_n_0 ),
        .I2(core_product[4]),
        .I3(\product[2]_INST_0_i_2_n_0 ),
        .I4(core_inst_i_2_n_0),
        .O(\product[7]_INST_0_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h1)) 
    \product[7]_INST_0_i_5 
       (.I0(activation[1]),
        .I1(activation[0]),
        .O(\product[7]_INST_0_i_5_n_0 ));
endmodule

(* STRUCTURAL_NETLIST = "yes" *)
module pa_clm_mac
   (clk,
    rst,
    valid,
    activation,
    weight,
    accumulator,
    zero_detect);
  input clk;
  input rst;
  input valid;
  input [3:0]activation;
  input [3:0]weight;
  output [31:0]accumulator;
  output zero_detect;

  wire \<const0> ;
  wire [31:0]accumulator;
  wire \accumulator[0]_i_1_n_0 ;
  wire \accumulator[0]_i_3_n_0 ;
  wire \accumulator[0]_i_4_n_0 ;
  wire \accumulator[0]_i_5_n_0 ;
  wire \accumulator[0]_i_6_n_0 ;
  wire \accumulator[12]_i_2_n_0 ;
  wire \accumulator[12]_i_3_n_0 ;
  wire \accumulator[12]_i_4_n_0 ;
  wire \accumulator[12]_i_5_n_0 ;
  wire \accumulator[16]_i_2_n_0 ;
  wire \accumulator[16]_i_3_n_0 ;
  wire \accumulator[16]_i_4_n_0 ;
  wire \accumulator[16]_i_5_n_0 ;
  wire \accumulator[20]_i_2_n_0 ;
  wire \accumulator[20]_i_3_n_0 ;
  wire \accumulator[20]_i_4_n_0 ;
  wire \accumulator[20]_i_5_n_0 ;
  wire \accumulator[24]_i_2_n_0 ;
  wire \accumulator[24]_i_3_n_0 ;
  wire \accumulator[24]_i_4_n_0 ;
  wire \accumulator[24]_i_5_n_0 ;
  wire \accumulator[28]_i_2_n_0 ;
  wire \accumulator[28]_i_3_n_0 ;
  wire \accumulator[28]_i_4_n_0 ;
  wire \accumulator[28]_i_5_n_0 ;
  wire \accumulator[4]_i_2_n_0 ;
  wire \accumulator[4]_i_3_n_0 ;
  wire \accumulator[4]_i_4_n_0 ;
  wire \accumulator[4]_i_5_n_0 ;
  wire \accumulator[8]_i_2_n_0 ;
  wire \accumulator[8]_i_3_n_0 ;
  wire \accumulator[8]_i_4_n_0 ;
  wire \accumulator[8]_i_5_n_0 ;
  wire [31:0]accumulator_OBUF;
  wire \accumulator_reg[0]_i_2_n_0 ;
  wire \accumulator_reg[0]_i_2_n_1 ;
  wire \accumulator_reg[0]_i_2_n_2 ;
  wire \accumulator_reg[0]_i_2_n_3 ;
  wire \accumulator_reg[0]_i_2_n_4 ;
  wire \accumulator_reg[0]_i_2_n_5 ;
  wire \accumulator_reg[0]_i_2_n_6 ;
  wire \accumulator_reg[0]_i_2_n_7 ;
  wire \accumulator_reg[12]_i_1_n_0 ;
  wire \accumulator_reg[12]_i_1_n_1 ;
  wire \accumulator_reg[12]_i_1_n_2 ;
  wire \accumulator_reg[12]_i_1_n_3 ;
  wire \accumulator_reg[12]_i_1_n_4 ;
  wire \accumulator_reg[12]_i_1_n_5 ;
  wire \accumulator_reg[12]_i_1_n_6 ;
  wire \accumulator_reg[12]_i_1_n_7 ;
  wire \accumulator_reg[16]_i_1_n_0 ;
  wire \accumulator_reg[16]_i_1_n_1 ;
  wire \accumulator_reg[16]_i_1_n_2 ;
  wire \accumulator_reg[16]_i_1_n_3 ;
  wire \accumulator_reg[16]_i_1_n_4 ;
  wire \accumulator_reg[16]_i_1_n_5 ;
  wire \accumulator_reg[16]_i_1_n_6 ;
  wire \accumulator_reg[16]_i_1_n_7 ;
  wire \accumulator_reg[20]_i_1_n_0 ;
  wire \accumulator_reg[20]_i_1_n_1 ;
  wire \accumulator_reg[20]_i_1_n_2 ;
  wire \accumulator_reg[20]_i_1_n_3 ;
  wire \accumulator_reg[20]_i_1_n_4 ;
  wire \accumulator_reg[20]_i_1_n_5 ;
  wire \accumulator_reg[20]_i_1_n_6 ;
  wire \accumulator_reg[20]_i_1_n_7 ;
  wire \accumulator_reg[24]_i_1_n_0 ;
  wire \accumulator_reg[24]_i_1_n_1 ;
  wire \accumulator_reg[24]_i_1_n_2 ;
  wire \accumulator_reg[24]_i_1_n_3 ;
  wire \accumulator_reg[24]_i_1_n_4 ;
  wire \accumulator_reg[24]_i_1_n_5 ;
  wire \accumulator_reg[24]_i_1_n_6 ;
  wire \accumulator_reg[24]_i_1_n_7 ;
  wire \accumulator_reg[28]_i_1_n_1 ;
  wire \accumulator_reg[28]_i_1_n_2 ;
  wire \accumulator_reg[28]_i_1_n_3 ;
  wire \accumulator_reg[28]_i_1_n_4 ;
  wire \accumulator_reg[28]_i_1_n_5 ;
  wire \accumulator_reg[28]_i_1_n_6 ;
  wire \accumulator_reg[28]_i_1_n_7 ;
  wire \accumulator_reg[4]_i_1_n_0 ;
  wire \accumulator_reg[4]_i_1_n_1 ;
  wire \accumulator_reg[4]_i_1_n_2 ;
  wire \accumulator_reg[4]_i_1_n_3 ;
  wire \accumulator_reg[4]_i_1_n_4 ;
  wire \accumulator_reg[4]_i_1_n_5 ;
  wire \accumulator_reg[4]_i_1_n_6 ;
  wire \accumulator_reg[4]_i_1_n_7 ;
  wire \accumulator_reg[8]_i_1_n_0 ;
  wire \accumulator_reg[8]_i_1_n_1 ;
  wire \accumulator_reg[8]_i_1_n_2 ;
  wire \accumulator_reg[8]_i_1_n_3 ;
  wire \accumulator_reg[8]_i_1_n_4 ;
  wire \accumulator_reg[8]_i_1_n_5 ;
  wire \accumulator_reg[8]_i_1_n_6 ;
  wire \accumulator_reg[8]_i_1_n_7 ;
  wire [3:0]activation;
  wire [3:0]activation_IBUF;
  wire clk;
  wire clk_IBUF;
  wire clk_IBUF_BUFG;
  wire [7:0]product;
  wire rst;
  wire rst_IBUF;
  wire valid;
  wire valid_IBUF;
  wire [3:0]weight;
  wire [3:0]weight_IBUF;
  wire zero_detect;
  wire zero_detect_OBUF;

  GND GND
       (.G(\<const0> ));
  LUT2 #(
    .INIT(4'h2)) 
    \accumulator[0]_i_1 
       (.I0(valid_IBUF),
        .I1(zero_detect_OBUF),
        .O(\accumulator[0]_i_1_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[0]_i_3 
       (.I0(product[3]),
        .I1(accumulator_OBUF[3]),
        .O(\accumulator[0]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[0]_i_4 
       (.I0(product[2]),
        .I1(accumulator_OBUF[2]),
        .O(\accumulator[0]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[0]_i_5 
       (.I0(product[1]),
        .I1(accumulator_OBUF[1]),
        .O(\accumulator[0]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[0]_i_6 
       (.I0(product[0]),
        .I1(accumulator_OBUF[0]),
        .O(\accumulator[0]_i_6_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[12]_i_2 
       (.I0(product[7]),
        .I1(accumulator_OBUF[15]),
        .O(\accumulator[12]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[12]_i_3 
       (.I0(product[7]),
        .I1(accumulator_OBUF[14]),
        .O(\accumulator[12]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[12]_i_4 
       (.I0(product[7]),
        .I1(accumulator_OBUF[13]),
        .O(\accumulator[12]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[12]_i_5 
       (.I0(product[7]),
        .I1(accumulator_OBUF[12]),
        .O(\accumulator[12]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[16]_i_2 
       (.I0(product[7]),
        .I1(accumulator_OBUF[19]),
        .O(\accumulator[16]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[16]_i_3 
       (.I0(product[7]),
        .I1(accumulator_OBUF[18]),
        .O(\accumulator[16]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[16]_i_4 
       (.I0(product[7]),
        .I1(accumulator_OBUF[17]),
        .O(\accumulator[16]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[16]_i_5 
       (.I0(product[7]),
        .I1(accumulator_OBUF[16]),
        .O(\accumulator[16]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[20]_i_2 
       (.I0(product[7]),
        .I1(accumulator_OBUF[23]),
        .O(\accumulator[20]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[20]_i_3 
       (.I0(product[7]),
        .I1(accumulator_OBUF[22]),
        .O(\accumulator[20]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[20]_i_4 
       (.I0(product[7]),
        .I1(accumulator_OBUF[21]),
        .O(\accumulator[20]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[20]_i_5 
       (.I0(product[7]),
        .I1(accumulator_OBUF[20]),
        .O(\accumulator[20]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[24]_i_2 
       (.I0(product[7]),
        .I1(accumulator_OBUF[27]),
        .O(\accumulator[24]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[24]_i_3 
       (.I0(product[7]),
        .I1(accumulator_OBUF[26]),
        .O(\accumulator[24]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[24]_i_4 
       (.I0(product[7]),
        .I1(accumulator_OBUF[25]),
        .O(\accumulator[24]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[24]_i_5 
       (.I0(product[7]),
        .I1(accumulator_OBUF[24]),
        .O(\accumulator[24]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[28]_i_2 
       (.I0(product[7]),
        .I1(accumulator_OBUF[31]),
        .O(\accumulator[28]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[28]_i_3 
       (.I0(product[7]),
        .I1(accumulator_OBUF[30]),
        .O(\accumulator[28]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[28]_i_4 
       (.I0(product[7]),
        .I1(accumulator_OBUF[29]),
        .O(\accumulator[28]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[28]_i_5 
       (.I0(product[7]),
        .I1(accumulator_OBUF[28]),
        .O(\accumulator[28]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[4]_i_2 
       (.I0(product[7]),
        .I1(accumulator_OBUF[7]),
        .O(\accumulator[4]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[4]_i_3 
       (.I0(product[6]),
        .I1(accumulator_OBUF[6]),
        .O(\accumulator[4]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[4]_i_4 
       (.I0(product[5]),
        .I1(accumulator_OBUF[5]),
        .O(\accumulator[4]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[4]_i_5 
       (.I0(product[4]),
        .I1(accumulator_OBUF[4]),
        .O(\accumulator[4]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[8]_i_2 
       (.I0(product[7]),
        .I1(accumulator_OBUF[11]),
        .O(\accumulator[8]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[8]_i_3 
       (.I0(product[7]),
        .I1(accumulator_OBUF[10]),
        .O(\accumulator[8]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[8]_i_4 
       (.I0(product[7]),
        .I1(accumulator_OBUF[9]),
        .O(\accumulator[8]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[8]_i_5 
       (.I0(product[7]),
        .I1(accumulator_OBUF[8]),
        .O(\accumulator[8]_i_5_n_0 ));
  OBUF \accumulator_OBUF[0]_inst 
       (.I(accumulator_OBUF[0]),
        .O(accumulator[0]));
  OBUF \accumulator_OBUF[10]_inst 
       (.I(accumulator_OBUF[10]),
        .O(accumulator[10]));
  OBUF \accumulator_OBUF[11]_inst 
       (.I(accumulator_OBUF[11]),
        .O(accumulator[11]));
  OBUF \accumulator_OBUF[12]_inst 
       (.I(accumulator_OBUF[12]),
        .O(accumulator[12]));
  OBUF \accumulator_OBUF[13]_inst 
       (.I(accumulator_OBUF[13]),
        .O(accumulator[13]));
  OBUF \accumulator_OBUF[14]_inst 
       (.I(accumulator_OBUF[14]),
        .O(accumulator[14]));
  OBUF \accumulator_OBUF[15]_inst 
       (.I(accumulator_OBUF[15]),
        .O(accumulator[15]));
  OBUF \accumulator_OBUF[16]_inst 
       (.I(accumulator_OBUF[16]),
        .O(accumulator[16]));
  OBUF \accumulator_OBUF[17]_inst 
       (.I(accumulator_OBUF[17]),
        .O(accumulator[17]));
  OBUF \accumulator_OBUF[18]_inst 
       (.I(accumulator_OBUF[18]),
        .O(accumulator[18]));
  OBUF \accumulator_OBUF[19]_inst 
       (.I(accumulator_OBUF[19]),
        .O(accumulator[19]));
  OBUF \accumulator_OBUF[1]_inst 
       (.I(accumulator_OBUF[1]),
        .O(accumulator[1]));
  OBUF \accumulator_OBUF[20]_inst 
       (.I(accumulator_OBUF[20]),
        .O(accumulator[20]));
  OBUF \accumulator_OBUF[21]_inst 
       (.I(accumulator_OBUF[21]),
        .O(accumulator[21]));
  OBUF \accumulator_OBUF[22]_inst 
       (.I(accumulator_OBUF[22]),
        .O(accumulator[22]));
  OBUF \accumulator_OBUF[23]_inst 
       (.I(accumulator_OBUF[23]),
        .O(accumulator[23]));
  OBUF \accumulator_OBUF[24]_inst 
       (.I(accumulator_OBUF[24]),
        .O(accumulator[24]));
  OBUF \accumulator_OBUF[25]_inst 
       (.I(accumulator_OBUF[25]),
        .O(accumulator[25]));
  OBUF \accumulator_OBUF[26]_inst 
       (.I(accumulator_OBUF[26]),
        .O(accumulator[26]));
  OBUF \accumulator_OBUF[27]_inst 
       (.I(accumulator_OBUF[27]),
        .O(accumulator[27]));
  OBUF \accumulator_OBUF[28]_inst 
       (.I(accumulator_OBUF[28]),
        .O(accumulator[28]));
  OBUF \accumulator_OBUF[29]_inst 
       (.I(accumulator_OBUF[29]),
        .O(accumulator[29]));
  OBUF \accumulator_OBUF[2]_inst 
       (.I(accumulator_OBUF[2]),
        .O(accumulator[2]));
  OBUF \accumulator_OBUF[30]_inst 
       (.I(accumulator_OBUF[30]),
        .O(accumulator[30]));
  OBUF \accumulator_OBUF[31]_inst 
       (.I(accumulator_OBUF[31]),
        .O(accumulator[31]));
  OBUF \accumulator_OBUF[3]_inst 
       (.I(accumulator_OBUF[3]),
        .O(accumulator[3]));
  OBUF \accumulator_OBUF[4]_inst 
       (.I(accumulator_OBUF[4]),
        .O(accumulator[4]));
  OBUF \accumulator_OBUF[5]_inst 
       (.I(accumulator_OBUF[5]),
        .O(accumulator[5]));
  OBUF \accumulator_OBUF[6]_inst 
       (.I(accumulator_OBUF[6]),
        .O(accumulator[6]));
  OBUF \accumulator_OBUF[7]_inst 
       (.I(accumulator_OBUF[7]),
        .O(accumulator[7]));
  OBUF \accumulator_OBUF[8]_inst 
       (.I(accumulator_OBUF[8]),
        .O(accumulator[8]));
  OBUF \accumulator_OBUF[9]_inst 
       (.I(accumulator_OBUF[9]),
        .O(accumulator[9]));
  FDRE \accumulator_reg[0] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[0]_i_2_n_7 ),
        .Q(accumulator_OBUF[0]),
        .R(rst_IBUF));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \accumulator_reg[0]_i_2 
       (.CI(\<const0> ),
        .CO({\accumulator_reg[0]_i_2_n_0 ,\accumulator_reg[0]_i_2_n_1 ,\accumulator_reg[0]_i_2_n_2 ,\accumulator_reg[0]_i_2_n_3 }),
        .CYINIT(\<const0> ),
        .DI(product[3:0]),
        .O({\accumulator_reg[0]_i_2_n_4 ,\accumulator_reg[0]_i_2_n_5 ,\accumulator_reg[0]_i_2_n_6 ,\accumulator_reg[0]_i_2_n_7 }),
        .S({\accumulator[0]_i_3_n_0 ,\accumulator[0]_i_4_n_0 ,\accumulator[0]_i_5_n_0 ,\accumulator[0]_i_6_n_0 }));
  FDRE \accumulator_reg[10] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[8]_i_1_n_5 ),
        .Q(accumulator_OBUF[10]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[11] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[8]_i_1_n_4 ),
        .Q(accumulator_OBUF[11]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[12] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[12]_i_1_n_7 ),
        .Q(accumulator_OBUF[12]),
        .R(rst_IBUF));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \accumulator_reg[12]_i_1 
       (.CI(\accumulator_reg[8]_i_1_n_0 ),
        .CO({\accumulator_reg[12]_i_1_n_0 ,\accumulator_reg[12]_i_1_n_1 ,\accumulator_reg[12]_i_1_n_2 ,\accumulator_reg[12]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI({product[7],product[7],product[7],product[7]}),
        .O({\accumulator_reg[12]_i_1_n_4 ,\accumulator_reg[12]_i_1_n_5 ,\accumulator_reg[12]_i_1_n_6 ,\accumulator_reg[12]_i_1_n_7 }),
        .S({\accumulator[12]_i_2_n_0 ,\accumulator[12]_i_3_n_0 ,\accumulator[12]_i_4_n_0 ,\accumulator[12]_i_5_n_0 }));
  FDRE \accumulator_reg[13] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[12]_i_1_n_6 ),
        .Q(accumulator_OBUF[13]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[14] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[12]_i_1_n_5 ),
        .Q(accumulator_OBUF[14]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[15] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[12]_i_1_n_4 ),
        .Q(accumulator_OBUF[15]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[16] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[16]_i_1_n_7 ),
        .Q(accumulator_OBUF[16]),
        .R(rst_IBUF));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \accumulator_reg[16]_i_1 
       (.CI(\accumulator_reg[12]_i_1_n_0 ),
        .CO({\accumulator_reg[16]_i_1_n_0 ,\accumulator_reg[16]_i_1_n_1 ,\accumulator_reg[16]_i_1_n_2 ,\accumulator_reg[16]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI({product[7],product[7],product[7],product[7]}),
        .O({\accumulator_reg[16]_i_1_n_4 ,\accumulator_reg[16]_i_1_n_5 ,\accumulator_reg[16]_i_1_n_6 ,\accumulator_reg[16]_i_1_n_7 }),
        .S({\accumulator[16]_i_2_n_0 ,\accumulator[16]_i_3_n_0 ,\accumulator[16]_i_4_n_0 ,\accumulator[16]_i_5_n_0 }));
  FDRE \accumulator_reg[17] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[16]_i_1_n_6 ),
        .Q(accumulator_OBUF[17]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[18] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[16]_i_1_n_5 ),
        .Q(accumulator_OBUF[18]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[19] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[16]_i_1_n_4 ),
        .Q(accumulator_OBUF[19]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[1] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[0]_i_2_n_6 ),
        .Q(accumulator_OBUF[1]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[20] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[20]_i_1_n_7 ),
        .Q(accumulator_OBUF[20]),
        .R(rst_IBUF));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \accumulator_reg[20]_i_1 
       (.CI(\accumulator_reg[16]_i_1_n_0 ),
        .CO({\accumulator_reg[20]_i_1_n_0 ,\accumulator_reg[20]_i_1_n_1 ,\accumulator_reg[20]_i_1_n_2 ,\accumulator_reg[20]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI({product[7],product[7],product[7],product[7]}),
        .O({\accumulator_reg[20]_i_1_n_4 ,\accumulator_reg[20]_i_1_n_5 ,\accumulator_reg[20]_i_1_n_6 ,\accumulator_reg[20]_i_1_n_7 }),
        .S({\accumulator[20]_i_2_n_0 ,\accumulator[20]_i_3_n_0 ,\accumulator[20]_i_4_n_0 ,\accumulator[20]_i_5_n_0 }));
  FDRE \accumulator_reg[21] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[20]_i_1_n_6 ),
        .Q(accumulator_OBUF[21]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[22] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[20]_i_1_n_5 ),
        .Q(accumulator_OBUF[22]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[23] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[20]_i_1_n_4 ),
        .Q(accumulator_OBUF[23]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[24] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[24]_i_1_n_7 ),
        .Q(accumulator_OBUF[24]),
        .R(rst_IBUF));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \accumulator_reg[24]_i_1 
       (.CI(\accumulator_reg[20]_i_1_n_0 ),
        .CO({\accumulator_reg[24]_i_1_n_0 ,\accumulator_reg[24]_i_1_n_1 ,\accumulator_reg[24]_i_1_n_2 ,\accumulator_reg[24]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI({product[7],product[7],product[7],product[7]}),
        .O({\accumulator_reg[24]_i_1_n_4 ,\accumulator_reg[24]_i_1_n_5 ,\accumulator_reg[24]_i_1_n_6 ,\accumulator_reg[24]_i_1_n_7 }),
        .S({\accumulator[24]_i_2_n_0 ,\accumulator[24]_i_3_n_0 ,\accumulator[24]_i_4_n_0 ,\accumulator[24]_i_5_n_0 }));
  FDRE \accumulator_reg[25] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[24]_i_1_n_6 ),
        .Q(accumulator_OBUF[25]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[26] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[24]_i_1_n_5 ),
        .Q(accumulator_OBUF[26]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[27] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[24]_i_1_n_4 ),
        .Q(accumulator_OBUF[27]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[28] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[28]_i_1_n_7 ),
        .Q(accumulator_OBUF[28]),
        .R(rst_IBUF));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \accumulator_reg[28]_i_1 
       (.CI(\accumulator_reg[24]_i_1_n_0 ),
        .CO({\accumulator_reg[28]_i_1_n_1 ,\accumulator_reg[28]_i_1_n_2 ,\accumulator_reg[28]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI({\<const0> ,product[7],product[7],product[7]}),
        .O({\accumulator_reg[28]_i_1_n_4 ,\accumulator_reg[28]_i_1_n_5 ,\accumulator_reg[28]_i_1_n_6 ,\accumulator_reg[28]_i_1_n_7 }),
        .S({\accumulator[28]_i_2_n_0 ,\accumulator[28]_i_3_n_0 ,\accumulator[28]_i_4_n_0 ,\accumulator[28]_i_5_n_0 }));
  FDRE \accumulator_reg[29] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[28]_i_1_n_6 ),
        .Q(accumulator_OBUF[29]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[2] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[0]_i_2_n_5 ),
        .Q(accumulator_OBUF[2]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[30] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[28]_i_1_n_5 ),
        .Q(accumulator_OBUF[30]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[31] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[28]_i_1_n_4 ),
        .Q(accumulator_OBUF[31]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[3] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[0]_i_2_n_4 ),
        .Q(accumulator_OBUF[3]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[4] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[4]_i_1_n_7 ),
        .Q(accumulator_OBUF[4]),
        .R(rst_IBUF));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \accumulator_reg[4]_i_1 
       (.CI(\accumulator_reg[0]_i_2_n_0 ),
        .CO({\accumulator_reg[4]_i_1_n_0 ,\accumulator_reg[4]_i_1_n_1 ,\accumulator_reg[4]_i_1_n_2 ,\accumulator_reg[4]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI(product[7:4]),
        .O({\accumulator_reg[4]_i_1_n_4 ,\accumulator_reg[4]_i_1_n_5 ,\accumulator_reg[4]_i_1_n_6 ,\accumulator_reg[4]_i_1_n_7 }),
        .S({\accumulator[4]_i_2_n_0 ,\accumulator[4]_i_3_n_0 ,\accumulator[4]_i_4_n_0 ,\accumulator[4]_i_5_n_0 }));
  FDRE \accumulator_reg[5] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[4]_i_1_n_6 ),
        .Q(accumulator_OBUF[5]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[6] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[4]_i_1_n_5 ),
        .Q(accumulator_OBUF[6]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[7] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[4]_i_1_n_4 ),
        .Q(accumulator_OBUF[7]),
        .R(rst_IBUF));
  FDRE \accumulator_reg[8] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[8]_i_1_n_7 ),
        .Q(accumulator_OBUF[8]),
        .R(rst_IBUF));
  (* ADDER_THRESHOLD = "35" *) 
  CARRY4 \accumulator_reg[8]_i_1 
       (.CI(\accumulator_reg[4]_i_1_n_0 ),
        .CO({\accumulator_reg[8]_i_1_n_0 ,\accumulator_reg[8]_i_1_n_1 ,\accumulator_reg[8]_i_1_n_2 ,\accumulator_reg[8]_i_1_n_3 }),
        .CYINIT(\<const0> ),
        .DI({product[7],product[7],product[7],product[7]}),
        .O({\accumulator_reg[8]_i_1_n_4 ,\accumulator_reg[8]_i_1_n_5 ,\accumulator_reg[8]_i_1_n_6 ,\accumulator_reg[8]_i_1_n_7 }),
        .S({\accumulator[8]_i_2_n_0 ,\accumulator[8]_i_3_n_0 ,\accumulator[8]_i_4_n_0 ,\accumulator[8]_i_5_n_0 }));
  FDRE \accumulator_reg[9] 
       (.C(clk_IBUF_BUFG),
        .CE(\accumulator[0]_i_1_n_0 ),
        .D(\accumulator_reg[8]_i_1_n_6 ),
        .Q(accumulator_OBUF[9]),
        .R(rst_IBUF));
  IBUF \activation_IBUF[0]_inst 
       (.I(activation[0]),
        .O(activation_IBUF[0]));
  IBUF \activation_IBUF[1]_inst 
       (.I(activation[1]),
        .O(activation_IBUF[1]));
  IBUF \activation_IBUF[2]_inst 
       (.I(activation[2]),
        .O(activation_IBUF[2]));
  IBUF \activation_IBUF[3]_inst 
       (.I(activation[3]),
        .O(activation_IBUF[3]));
  BUFG clk_IBUF_BUFG_inst
       (.I(clk_IBUF),
        .O(clk_IBUF_BUFG));
  IBUF clk_IBUF_inst
       (.I(clk),
        .O(clk_IBUF));
  clm_isolated isolated_clm_inst
       (.activation(activation_IBUF),
        .clk_valid(valid_IBUF),
        .product(product),
        .weight(weight_IBUF),
        .zero_detect(zero_detect_OBUF));
  IBUF rst_IBUF_inst
       (.I(rst),
        .O(rst_IBUF));
  IBUF valid_IBUF_inst
       (.I(valid),
        .O(valid_IBUF));
  IBUF \weight_IBUF[0]_inst 
       (.I(weight[0]),
        .O(weight_IBUF[0]));
  IBUF \weight_IBUF[1]_inst 
       (.I(weight[1]),
        .O(weight_IBUF[1]));
  IBUF \weight_IBUF[2]_inst 
       (.I(weight[2]),
        .O(weight_IBUF[2]));
  IBUF \weight_IBUF[3]_inst 
       (.I(weight[3]),
        .O(weight_IBUF[3]));
  OBUF zero_detect_OBUF_inst
       (.I(zero_detect_OBUF),
        .O(zero_detect));
endmodule

module zero_detector
   (activation,
    weight,
    zero_detect);
  input [3:0]activation;
  input [3:0]weight;
  output zero_detect;

  wire [3:0]activation;
  wire [3:0]weight;
  wire weight_zero;
  wire zero_detect;

  LUT5 #(
    .INIT(32'hFFFF0001)) 
    zero_detect_INST_0
       (.I0(activation[1]),
        .I1(activation[0]),
        .I2(activation[2]),
        .I3(activation[3]),
        .I4(weight_zero),
        .O(zero_detect));
  LUT4 #(
    .INIT(16'h0001)) 
    zero_detect_INST_0_i_1
       (.I0(weight[3]),
        .I1(weight[2]),
        .I2(weight[0]),
        .I3(weight[1]),
        .O(weight_zero));
endmodule
