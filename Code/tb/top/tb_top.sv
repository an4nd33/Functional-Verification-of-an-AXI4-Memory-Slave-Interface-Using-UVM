`timescale 1ns / 1ps

`define WIDTH 32
`define SIZE  3

`include "../rtl/axi_slave_dut.sv"
`include "../interface/my_interface.sv"
`include "../agent/my_seq_item.sv"
`include "../agent/my_sqncr.sv"
`include "../agent/axi_m_seq.sv"
`include "../agent/axi_m_drv.sv"
`include "../agent/axi_m_mon.sv"
`include "../agent/axi_m_agent.sv"
`include "../env/axi_sb.sv"
`include "../env/axi_subscriber.sv"
`include "../env/axi_env.sv"
`include "axi_test.sv"
`include "axi_top.sv"