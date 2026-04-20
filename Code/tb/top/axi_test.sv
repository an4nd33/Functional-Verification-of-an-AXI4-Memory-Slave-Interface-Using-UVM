`timescale 1ns / 1ps

`ifndef TEST
`define TEST

import uvm_pkg::*;
`include "uvm_macros.svh"

class axi_Test extends uvm_test;

  `uvm_component_utils(axi_Test)

  axi_Environment              #(`WIDTH, `SIZE) env;
  axi_m_wr_Sequence            #(`WIDTH, `SIZE) seq_m_write;   // TP1-TP5
  axi_tp6_fixed_burst_Sequence #(`WIDTH, `SIZE) seq_tp6_fixed; // TP6

  function new(string name = "axi_Test", uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    $display("HR:: AXI Test is Here");
    env           = axi_Environment             #(`WIDTH,`SIZE)::type_id::create("env",           this);
    seq_m_write   = axi_m_wr_Sequence          #(`WIDTH,`SIZE)::type_id::create("seq_m_write",   this);
    seq_tp6_fixed = axi_tp6_fixed_burst_Sequence#(`WIDTH,`SIZE)::type_id::create("seq_tp6_fixed", this);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);

    // TP1-TP5: seq_m_write.body() calls all sub-sequences internally.
    // start() blocks until the entire body() completes, so no #delay needed
    // between TP1-TP5 and TP6.
    seq_m_write.start(env.agent_m.seq);

    // TP6: Fixed burst   4 write beats + 4 read beats at address 0x60
    $display("\n========== TP6: Fixed Burst Test ==========");
    seq_tp6_fixed.start(env.agent_m.seq);

        #500ns;

    $display("\n=== ALL TEST PLANS COMPLETE ===");
    phase.drop_objection(this);
  endtask

endclass

`endif