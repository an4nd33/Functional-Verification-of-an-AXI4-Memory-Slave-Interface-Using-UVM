`timescale 1ns / 1ps

`ifndef SLAVE_DRIVER
`define SLAVE_DRIVER

import uvm_pkg::*;
`include "uvm_macros.svh"

class axi_s_driver #(int WIDTH = 32, int SIZE = 3)
    extends uvm_driver#(axi_m_Sequence_Item#(WIDTH, SIZE));

  virtual axi_intf #(WIDTH, SIZE) intf;

  `uvm_component_param_utils(axi_s_driver#(WIDTH, SIZE))

  byte unsigned m_mem[1024];

  axi_m_Sequence_Item #(WIDTH, SIZE) tx;

  function new(string name = "axi_s_driver", uvm_component parent);
    super.new(name, parent);
    $display("Inside Driver Cons");
  endfunction : new

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    tx = axi_m_Sequence_Item#(WIDTH, SIZE)::type_id::create("tx");
  endfunction : build_phase

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (!uvm_config_db#(virtual axi_intf#(WIDTH, SIZE))::get(this, "", "intf", intf))
      `uvm_error("NOVIF", {"virtual interface must be set for: ", get_full_name(), ".intf"})
  endfunction : connect_phase

  task run_phase(uvm_phase phase);
    phase.raise_objection(phase);
    sent_addr_write_trx();
    phase.drop_objection(phase);
  endtask : run_phase

  task sent_addr_write_trx();
    @(posedge intf.clk);
    intf.AWREADY <= 1'b0;
    intf.AWREADY <= 1'b1;
    @(posedge intf.clk);
    intf.AWVALID <= 1'b1;
  endtask

endclass

`endif
