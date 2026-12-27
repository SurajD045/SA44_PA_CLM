// Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
// Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
// --------------------------------------------------------------------------------
// Tool Version: Vivado v.2025.2 (lin64) Build 6299465 Fri Nov 14 12:34:56 MST 2025
// Date        : Sat Dec 26 21:37:34 2026
// Host        : suraj-ASUS-TUF-Gaming-F16-FX607VJB-FX607VJB running 64-bit Ubuntu 22.04.5 LTS
// Command     : write_verilog -force /home/suraj/SA44_PA_CLM/reports/vivado/pa_clm_constrained/pa_clm_synth_netlist.v
// Design      : pa_clm_mac
// Purpose     : This is a Verilog netlist of the current design or from a specific cell of the design. The output is an
//               IEEE 1364-2001 compliant Verilog HDL file that contains netlist information obtained from the input
//               design files.
// Device      : xc7a35tcpg236-1
// --------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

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
  wire \accumulator[0]_i_10_n_0 ;
  wire \accumulator[0]_i_11_n_0 ;
  wire \accumulator[0]_i_1_n_0 ;
  wire \accumulator[0]_i_4_n_0 ;
  wire \accumulator[0]_i_5_n_0 ;
  wire \accumulator[0]_i_6_n_0 ;
  wire \accumulator[0]_i_7_n_0 ;
  wire \accumulator[0]_i_8_n_0 ;
  wire \accumulator[0]_i_9_n_0 ;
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
  wire \accumulator[4]_i_10_n_0 ;
  wire \accumulator[4]_i_11_n_0 ;
  wire \accumulator[4]_i_12_n_0 ;
  wire \accumulator[4]_i_3_n_0 ;
  wire \accumulator[4]_i_4_n_0 ;
  wire \accumulator[4]_i_5_n_0 ;
  wire \accumulator[4]_i_6_n_0 ;
  wire \accumulator[4]_i_7_n_0 ;
  wire \accumulator[4]_i_8_n_0 ;
  wire \accumulator[4]_i_9_n_0 ;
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
  wire g0_b0_n_0;
  wire g0_b1_n_0;
  wire g0_b2_i_1_n_0;
  wire g0_b2_i_2_n_0;
  wire g0_b2_i_3_n_0;
  wire g0_b2_i_4_n_0;
  wire g0_b2_i_5_n_0;
  wire g0_b2_i_6_n_0;
  wire g0_b2_i_7_n_0;
  wire g0_b2_i_8_n_0;
  wire g0_b2_i_9_n_0;
  wire g0_b2_n_0;
  wire g0_b3_n_0;
  wire g0_b4_n_0;
  wire g0_b5_n_0;
  wire [7:0]in;
  wire rst;
  wire rst_IBUF;
  wire valid;
  wire valid_IBUF;
  wire [3:0]weight;
  wire [3:0]weight_IBUF;
  wire zero_detect;
  wire zero_detect_OBUF;
  wire zero_detect_OBUF_inst_i_2_n_0;
  wire zero_detect_OBUF_inst_i_3_n_0;

  GND GND
       (.G(\<const0> ));
  LUT1 #(
    .INIT(2'h1)) 
    \accumulator[0]_i_1 
       (.I0(g0_b2_i_7_n_0),
        .O(\accumulator[0]_i_1_n_0 ));
  LUT5 #(
    .INIT(32'h0FFF1FFF)) 
    \accumulator[0]_i_10 
       (.I0(g0_b0_n_0),
        .I1(g0_b1_n_0),
        .I2(\accumulator[4]_i_9_n_0 ),
        .I3(\accumulator[4]_i_10_n_0 ),
        .I4(g0_b2_n_0),
        .O(\accumulator[0]_i_10_n_0 ));
  LUT3 #(
    .INIT(8'h14)) 
    \accumulator[0]_i_11 
       (.I0(g0_b2_i_7_n_0),
        .I1(activation_IBUF[3]),
        .I2(weight_IBUF[3]),
        .O(\accumulator[0]_i_11_n_0 ));
  LUT2 #(
    .INIT(4'h2)) 
    \accumulator[0]_i_3 
       (.I0(g0_b0_n_0),
        .I1(\accumulator[0]_i_8_n_0 ),
        .O(in[0]));
  LUT6 #(
    .INIT(64'h55555665AAAAA99A)) 
    \accumulator[0]_i_4 
       (.I0(\accumulator[0]_i_9_n_0 ),
        .I1(\accumulator[0]_i_10_n_0 ),
        .I2(weight_IBUF[3]),
        .I3(activation_IBUF[3]),
        .I4(g0_b2_i_7_n_0),
        .I5(accumulator_OBUF[3]),
        .O(\accumulator[0]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'hEEEDDDDD11122222)) 
    \accumulator[0]_i_5 
       (.I0(g0_b2_n_0),
        .I1(\accumulator[0]_i_8_n_0 ),
        .I2(g0_b0_n_0),
        .I3(g0_b1_n_0),
        .I4(\accumulator[0]_i_11_n_0 ),
        .I5(accumulator_OBUF[2]),
        .O(\accumulator[0]_i_5_n_0 ));
  LUT5 #(
    .INIT(32'hEDDD1222)) 
    \accumulator[0]_i_6 
       (.I0(g0_b1_n_0),
        .I1(\accumulator[0]_i_8_n_0 ),
        .I2(g0_b0_n_0),
        .I3(\accumulator[0]_i_11_n_0 ),
        .I4(accumulator_OBUF[1]),
        .O(\accumulator[0]_i_6_n_0 ));
  LUT3 #(
    .INIT(8'hD2)) 
    \accumulator[0]_i_7 
       (.I0(g0_b0_n_0),
        .I1(\accumulator[0]_i_8_n_0 ),
        .I2(accumulator_OBUF[0]),
        .O(\accumulator[0]_i_7_n_0 ));
  LUT6 #(
    .INIT(64'h00000004FFFFFFFF)) 
    \accumulator[0]_i_8 
       (.I0(g0_b2_i_7_n_0),
        .I1(weight_IBUF[3]),
        .I2(weight_IBUF[2]),
        .I3(weight_IBUF[1]),
        .I4(weight_IBUF[0]),
        .I5(\accumulator[4]_i_10_n_0 ),
        .O(\accumulator[0]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hC0CAC0CA00FA000A)) 
    \accumulator[0]_i_9 
       (.I0(weight_IBUF[0]),
        .I1(g0_b3_n_0),
        .I2(\accumulator[4]_i_10_n_0 ),
        .I3(g0_b2_i_7_n_0),
        .I4(activation_IBUF[0]),
        .I5(\accumulator[4]_i_9_n_0 ),
        .O(\accumulator[0]_i_9_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[12]_i_2 
       (.I0(in[7]),
        .I1(accumulator_OBUF[15]),
        .O(\accumulator[12]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[12]_i_3 
       (.I0(in[7]),
        .I1(accumulator_OBUF[14]),
        .O(\accumulator[12]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[12]_i_4 
       (.I0(in[7]),
        .I1(accumulator_OBUF[13]),
        .O(\accumulator[12]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[12]_i_5 
       (.I0(in[7]),
        .I1(accumulator_OBUF[12]),
        .O(\accumulator[12]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[16]_i_2 
       (.I0(in[7]),
        .I1(accumulator_OBUF[19]),
        .O(\accumulator[16]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[16]_i_3 
       (.I0(in[7]),
        .I1(accumulator_OBUF[18]),
        .O(\accumulator[16]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[16]_i_4 
       (.I0(in[7]),
        .I1(accumulator_OBUF[17]),
        .O(\accumulator[16]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[16]_i_5 
       (.I0(in[7]),
        .I1(accumulator_OBUF[16]),
        .O(\accumulator[16]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[20]_i_2 
       (.I0(in[7]),
        .I1(accumulator_OBUF[23]),
        .O(\accumulator[20]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[20]_i_3 
       (.I0(in[7]),
        .I1(accumulator_OBUF[22]),
        .O(\accumulator[20]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[20]_i_4 
       (.I0(in[7]),
        .I1(accumulator_OBUF[21]),
        .O(\accumulator[20]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[20]_i_5 
       (.I0(in[7]),
        .I1(accumulator_OBUF[20]),
        .O(\accumulator[20]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[24]_i_2 
       (.I0(in[7]),
        .I1(accumulator_OBUF[27]),
        .O(\accumulator[24]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[24]_i_3 
       (.I0(in[7]),
        .I1(accumulator_OBUF[26]),
        .O(\accumulator[24]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[24]_i_4 
       (.I0(in[7]),
        .I1(accumulator_OBUF[25]),
        .O(\accumulator[24]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[24]_i_5 
       (.I0(in[7]),
        .I1(accumulator_OBUF[24]),
        .O(\accumulator[24]_i_5_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[28]_i_2 
       (.I0(accumulator_OBUF[31]),
        .I1(in[7]),
        .O(\accumulator[28]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[28]_i_3 
       (.I0(in[7]),
        .I1(accumulator_OBUF[30]),
        .O(\accumulator[28]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[28]_i_4 
       (.I0(in[7]),
        .I1(accumulator_OBUF[29]),
        .O(\accumulator[28]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[28]_i_5 
       (.I0(in[7]),
        .I1(accumulator_OBUF[28]),
        .O(\accumulator[28]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFDFFFFFFFF)) 
    \accumulator[4]_i_10 
       (.I0(activation_IBUF[3]),
        .I1(activation_IBUF[2]),
        .I2(activation_IBUF[1]),
        .I3(activation_IBUF[0]),
        .I4(g0_b2_i_9_n_0),
        .I5(valid_IBUF),
        .O(\accumulator[4]_i_10_n_0 ));
  LUT6 #(
    .INIT(64'h000000000000F0F1)) 
    \accumulator[4]_i_11 
       (.I0(g0_b0_n_0),
        .I1(g0_b1_n_0),
        .I2(\accumulator[0]_i_8_n_0 ),
        .I3(g0_b2_n_0),
        .I4(\accumulator[0]_i_9_n_0 ),
        .I5(\accumulator[4]_i_7_n_0 ),
        .O(\accumulator[4]_i_11_n_0 ));
  LUT5 #(
    .INIT(32'hAFAFAFAE)) 
    \accumulator[4]_i_12 
       (.I0(\accumulator[0]_i_9_n_0 ),
        .I1(g0_b2_n_0),
        .I2(\accumulator[0]_i_8_n_0 ),
        .I3(g0_b1_n_0),
        .I4(g0_b0_n_0),
        .O(\accumulator[4]_i_12_n_0 ));
  LUT5 #(
    .INIT(32'hFFFD0000)) 
    \accumulator[4]_i_2 
       (.I0(\accumulator[0]_i_10_n_0 ),
        .I1(\accumulator[0]_i_9_n_0 ),
        .I2(\accumulator[4]_i_7_n_0 ),
        .I3(\accumulator[4]_i_8_n_0 ),
        .I4(\accumulator[0]_i_11_n_0 ),
        .O(in[7]));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[4]_i_3 
       (.I0(in[7]),
        .I1(accumulator_OBUF[7]),
        .O(\accumulator[4]_i_3_n_0 ));
  LUT4 #(
    .INIT(16'h54AB)) 
    \accumulator[4]_i_4 
       (.I0(in[7]),
        .I1(\accumulator[4]_i_9_n_0 ),
        .I2(\accumulator[4]_i_10_n_0 ),
        .I3(accumulator_OBUF[6]),
        .O(\accumulator[4]_i_4_n_0 ));
  LUT6 #(
    .INIT(64'h55555665AAAAA99A)) 
    \accumulator[4]_i_5 
       (.I0(\accumulator[4]_i_8_n_0 ),
        .I1(\accumulator[4]_i_11_n_0 ),
        .I2(weight_IBUF[3]),
        .I3(activation_IBUF[3]),
        .I4(g0_b2_i_7_n_0),
        .I5(accumulator_OBUF[5]),
        .O(\accumulator[4]_i_5_n_0 ));
  LUT6 #(
    .INIT(64'h55555995AAAAA66A)) 
    \accumulator[4]_i_6 
       (.I0(\accumulator[4]_i_7_n_0 ),
        .I1(\accumulator[4]_i_12_n_0 ),
        .I2(weight_IBUF[3]),
        .I3(activation_IBUF[3]),
        .I4(g0_b2_i_7_n_0),
        .I5(accumulator_OBUF[4]),
        .O(\accumulator[4]_i_6_n_0 ));
  LUT5 #(
    .INIT(32'hCACAFA0A)) 
    \accumulator[4]_i_7 
       (.I0(g0_b2_i_2_n_0),
        .I1(g0_b4_n_0),
        .I2(\accumulator[4]_i_10_n_0 ),
        .I3(g0_b2_i_5_n_0),
        .I4(\accumulator[4]_i_9_n_0 ),
        .O(\accumulator[4]_i_7_n_0 ));
  LUT5 #(
    .INIT(32'hCACAFA0A)) 
    \accumulator[4]_i_8 
       (.I0(g0_b2_i_3_n_0),
        .I1(g0_b5_n_0),
        .I2(\accumulator[4]_i_10_n_0 ),
        .I3(g0_b2_i_6_n_0),
        .I4(\accumulator[4]_i_9_n_0 ),
        .O(\accumulator[4]_i_8_n_0 ));
  LUT6 #(
    .INIT(64'hFFFFFFFDFFFFFFFF)) 
    \accumulator[4]_i_9 
       (.I0(weight_IBUF[3]),
        .I1(g0_b2_i_8_n_0),
        .I2(weight_IBUF[1]),
        .I3(weight_IBUF[0]),
        .I4(weight_IBUF[2]),
        .I5(valid_IBUF),
        .O(\accumulator[4]_i_9_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[8]_i_2 
       (.I0(in[7]),
        .I1(accumulator_OBUF[11]),
        .O(\accumulator[8]_i_2_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[8]_i_3 
       (.I0(in[7]),
        .I1(accumulator_OBUF[10]),
        .O(\accumulator[8]_i_3_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[8]_i_4 
       (.I0(in[7]),
        .I1(accumulator_OBUF[9]),
        .O(\accumulator[8]_i_4_n_0 ));
  LUT2 #(
    .INIT(4'h6)) 
    \accumulator[8]_i_5 
       (.I0(in[7]),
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
        .DI({accumulator_OBUF[3:1],in[0]}),
        .O({\accumulator_reg[0]_i_2_n_4 ,\accumulator_reg[0]_i_2_n_5 ,\accumulator_reg[0]_i_2_n_6 ,\accumulator_reg[0]_i_2_n_7 }),
        .S({\accumulator[0]_i_4_n_0 ,\accumulator[0]_i_5_n_0 ,\accumulator[0]_i_6_n_0 ,\accumulator[0]_i_7_n_0 }));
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
        .DI({in[7],in[7],in[7],in[7]}),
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
        .DI({in[7],in[7],in[7],in[7]}),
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
        .DI({in[7],in[7],in[7],in[7]}),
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
        .DI({in[7],in[7],in[7],in[7]}),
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
        .DI({\<const0> ,in[7],in[7],in[7]}),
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
        .DI({in[7],accumulator_OBUF[6:4]}),
        .O({\accumulator_reg[4]_i_1_n_4 ,\accumulator_reg[4]_i_1_n_5 ,\accumulator_reg[4]_i_1_n_6 ,\accumulator_reg[4]_i_1_n_7 }),
        .S({\accumulator[4]_i_3_n_0 ,\accumulator[4]_i_4_n_0 ,\accumulator[4]_i_5_n_0 ,\accumulator[4]_i_6_n_0 }));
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
        .DI({in[7],in[7],in[7],in[7]}),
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
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT2 #(
    .INIT(4'h8)) 
    g0_b0
       (.I0(g0_b2_i_1_n_0),
        .I1(g0_b2_i_4_n_0),
        .O(g0_b0_n_0));
  (* SOFT_HLUTNM = "soft_lutpair2" *) 
  LUT4 #(
    .INIT(16'h6AC0)) 
    g0_b1
       (.I0(g0_b2_i_1_n_0),
        .I1(g0_b2_i_2_n_0),
        .I2(g0_b2_i_4_n_0),
        .I3(g0_b2_i_5_n_0),
        .O(g0_b1_n_0));
  LUT6 #(
    .INIT(64'h1E665AAAB4CCF000)) 
    g0_b2
       (.I0(g0_b2_i_1_n_0),
        .I1(g0_b2_i_2_n_0),
        .I2(g0_b2_i_3_n_0),
        .I3(g0_b2_i_4_n_0),
        .I4(g0_b2_i_5_n_0),
        .I5(g0_b2_i_6_n_0),
        .O(g0_b2_n_0));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT2 #(
    .INIT(4'h2)) 
    g0_b2_i_1
       (.I0(weight_IBUF[0]),
        .I1(g0_b2_i_7_n_0),
        .O(g0_b2_i_1_n_0));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT5 #(
    .INIT(32'h14440000)) 
    g0_b2_i_2
       (.I0(g0_b2_i_8_n_0),
        .I1(weight_IBUF[1]),
        .I2(weight_IBUF[0]),
        .I3(weight_IBUF[3]),
        .I4(valid_IBUF),
        .O(g0_b2_i_2_n_0));
  LUT6 #(
    .INIT(64'h0000000028282888)) 
    g0_b2_i_3
       (.I0(valid_IBUF),
        .I1(weight_IBUF[2]),
        .I2(weight_IBUF[3]),
        .I3(weight_IBUF[0]),
        .I4(weight_IBUF[1]),
        .I5(g0_b2_i_8_n_0),
        .O(g0_b2_i_3_n_0));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT2 #(
    .INIT(4'h2)) 
    g0_b2_i_4
       (.I0(activation_IBUF[0]),
        .I1(g0_b2_i_7_n_0),
        .O(g0_b2_i_4_n_0));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT5 #(
    .INIT(32'h006C0000)) 
    g0_b2_i_5
       (.I0(activation_IBUF[3]),
        .I1(activation_IBUF[1]),
        .I2(activation_IBUF[0]),
        .I3(g0_b2_i_9_n_0),
        .I4(valid_IBUF),
        .O(g0_b2_i_5_n_0));
  LUT6 #(
    .INIT(64'h0000666C00000000)) 
    g0_b2_i_6
       (.I0(activation_IBUF[3]),
        .I1(activation_IBUF[2]),
        .I2(activation_IBUF[1]),
        .I3(activation_IBUF[0]),
        .I4(g0_b2_i_9_n_0),
        .I5(valid_IBUF),
        .O(g0_b2_i_6_n_0));
  LUT6 #(
    .INIT(64'hAAAAAAABFFFFFFFF)) 
    g0_b2_i_7
       (.I0(g0_b2_i_8_n_0),
        .I1(weight_IBUF[1]),
        .I2(weight_IBUF[0]),
        .I3(weight_IBUF[3]),
        .I4(weight_IBUF[2]),
        .I5(valid_IBUF),
        .O(g0_b2_i_7_n_0));
  (* SOFT_HLUTNM = "soft_lutpair3" *) 
  LUT4 #(
    .INIT(16'h0001)) 
    g0_b2_i_8
       (.I0(activation_IBUF[3]),
        .I1(activation_IBUF[2]),
        .I2(activation_IBUF[1]),
        .I3(activation_IBUF[0]),
        .O(g0_b2_i_8_n_0));
  (* SOFT_HLUTNM = "soft_lutpair4" *) 
  LUT4 #(
    .INIT(16'h0001)) 
    g0_b2_i_9
       (.I0(weight_IBUF[1]),
        .I1(weight_IBUF[0]),
        .I2(weight_IBUF[3]),
        .I3(weight_IBUF[2]),
        .O(g0_b2_i_9_n_0));
  LUT6 #(
    .INIT(64'h54B46CCC38F00000)) 
    g0_b3
       (.I0(g0_b2_i_1_n_0),
        .I1(g0_b2_i_2_n_0),
        .I2(g0_b2_i_3_n_0),
        .I3(g0_b2_i_4_n_0),
        .I4(g0_b2_i_5_n_0),
        .I5(g0_b2_i_6_n_0),
        .O(g0_b3_n_0));
  LUT6 #(
    .INIT(64'h983870F0C0000000)) 
    g0_b4
       (.I0(g0_b2_i_1_n_0),
        .I1(g0_b2_i_2_n_0),
        .I2(g0_b2_i_3_n_0),
        .I3(g0_b2_i_4_n_0),
        .I4(g0_b2_i_5_n_0),
        .I5(g0_b2_i_6_n_0),
        .O(g0_b4_n_0));
  LUT6 #(
    .INIT(64'hE0C0800000000000)) 
    g0_b5
       (.I0(g0_b2_i_1_n_0),
        .I1(g0_b2_i_2_n_0),
        .I2(g0_b2_i_3_n_0),
        .I3(g0_b2_i_4_n_0),
        .I4(g0_b2_i_5_n_0),
        .I5(g0_b2_i_6_n_0),
        .O(g0_b5_n_0));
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
  LUT6 #(
    .INIT(64'h10101010101010FF)) 
    zero_detect_OBUF_inst_i_1
       (.I0(weight_IBUF[2]),
        .I1(weight_IBUF[3]),
        .I2(zero_detect_OBUF_inst_i_2_n_0),
        .I3(zero_detect_OBUF_inst_i_3_n_0),
        .I4(activation_IBUF[2]),
        .I5(activation_IBUF[3]),
        .O(zero_detect_OBUF));
  (* SOFT_HLUTNM = "soft_lutpair0" *) 
  LUT2 #(
    .INIT(4'h1)) 
    zero_detect_OBUF_inst_i_2
       (.I0(weight_IBUF[0]),
        .I1(weight_IBUF[1]),
        .O(zero_detect_OBUF_inst_i_2_n_0));
  (* SOFT_HLUTNM = "soft_lutpair1" *) 
  LUT2 #(
    .INIT(4'hE)) 
    zero_detect_OBUF_inst_i_3
       (.I0(activation_IBUF[0]),
        .I1(activation_IBUF[1]),
        .O(zero_detect_OBUF_inst_i_3_n_0));
endmodule
