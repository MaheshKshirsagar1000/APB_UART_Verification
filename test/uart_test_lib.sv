// uart_test_lib.sv
// Base UVM test class - implementation only.
// This file MUST NOT contain other test classes or top-level statements.
/*
`timescale 1ns/1ps

class uart_test_lib extends uvm_test;

  `uvm_component_utils(uart_test_lib)

  // configuration handles
  uart_env_config env_cfg;
  uart_agt_config agt_cfg[]; // 2 agents

  // toggles
  bit has_v_sequencer = 1;
  bit has_uart_agent  = 1;
  bit has_sb          = 1;

  // environment handle
  uart_env envh;

  // prototype: default in prototype and implementation must match for strict LRM
  extern function new(string name = "uart_test_lib", uvm_component parent = null);
  extern function void build_phase(uvm_phase phase);
  extern function void end_of_elaboration_phase(uvm_phase phase);

endclass : uart_test_lib


// ------------------------------------------------------------------
// constructor implementation (note the default matches the prototype)
// ------------------------------------------------------------------
function uart_test_lib::new(string name = "uart_test_lib", uvm_component parent = null);
  super.new(name, parent);
endfunction : new


// ------------------------------------------------------------------
// build_phase implementation
// Keep this function self-contained; no class declarations after it
// in this file.
// ------------------------------------------------------------------
function void uart_test_lib::build_phase(uvm_phase phase);
  super.build_phase(phase);

  env_cfg = uart_env_config::type_id::create("env_cfg");
  env_cfg.no_of_agents = 2;

  // allocate arrays
  agt_cfg = new[env_cfg.no_of_agents];
  env_cfg.agt_cfg = new[env_cfg.no_of_agents];

  foreach (agt_cfg[i]) begin
    agt_cfg[i] = uart_agt_config::type_id::create($sformatf("agt_cfg[%0d]", i));

    // get virtual interface from testbench, fatal if not provided
    if (!uvm_config_db#(virtual uart_if)::get(this, "", $sformatf("vif%0d", i+1), agt_cfg[i].vif)) begin
      `uvm_fatal("UART_TEST", $sformatf("GET failed for vif%0d", i+1))
    end

    agt_cfg[i].is_active = UVM_ACTIVE;
    env_cfg.agt_cfg[i]   = agt_cfg[i];
  end

  // pass global toggles into env config
  env_cfg.has_v_sequencer = has_v_sequencer;
  env_cfg.has_uart_agent  = has_uart_agent;
  env_cfg.has_sb          = has_sb;

  // publish env_cfg for env construction
  uvm_config_db#(uart_env_config)::set(this, "*", "uart_env_config", env_cfg);

  // create environment
  envh = uart_env::type_id::create("envh", this);

endfunction : build_phase


// ------------------------------------------------------------------
// end_of_elaboration_phase implementation
// ------------------------------------------------------------------
function void uart_test_lib::end_of_elaboration_phase(uvm_phase phase);
  super.end_of_elaboration_phase(phase);
  uvm_top.print_topology();
endfunction : end_of_elaboration_phase  */
// uart_test_lib.sv
// Base UVM test class - implementation only.
// This file MUST NOT contain other test classes or top-level statements.

`timescale 1ns/1ps

class uart_test_lib extends uvm_test;

  `uvm_component_utils(uart_test_lib)

  // -------------------------------------------------
  // configuration handles
  // -------------------------------------------------
  uart_env_config env_cfg;
  uart_agt_config agt_cfg[]; // 2 agents

  // -------------------------------------------------
  // RAL REGISTER MODEL HANDLE (NEW)
  // -------------------------------------------------
  // This is the UART Register Abstraction Layer (RAL)
  // model. It represents all UART registers in TB.
  // Created in TEST (owner), shared with env & scoreboard.
  uart_reg_block regmodel;

  // -------------------------------------------------
  // toggles
  // -------------------------------------------------
  bit has_v_sequencer = 1;
  bit has_uart_agent  = 1;
  bit has_sb          = 1;

  // -------------------------------------------------
  // environment handle
  // -------------------------------------------------
  uart_env envh;

  // prototype: default in prototype and implementation must match for strict LRM
  extern function new(string name = "uart_test_lib", uvm_component parent = null);
  extern function void build_phase(uvm_phase phase);
  extern function void end_of_elaboration_phase(uvm_phase phase);

endclass : uart_test_lib


// ------------------------------------------------------------------
// constructor implementation
// ------------------------------------------------------------------
function uart_test_lib::new(string name = "uart_test_lib",
                            uvm_component parent = null);
  super.new(name, parent);
endfunction : new


// ------------------------------------------------------------------
// build_phase implementation
// ------------------------------------------------------------------
function void uart_test_lib::build_phase(uvm_phase phase);
  super.build_phase(phase);

  // -------------------------------------------------
  // Create environment configuration object
  // -------------------------------------------------
  env_cfg = uart_env_config::type_id::create("env_cfg");
  env_cfg.no_of_agents = 2;

  // -------------------------------------------------
  // ================= RAL CREATION ==================
  // -------------------------------------------------
  // TEST is responsible for creating the register model
  // so that a single, consistent RAL instance is used
  // across env, scoreboard, and sequences.
  // -------------------------------------------------

  // Create UART register block
  regmodel = uart_reg_block::type_id::create("regmodel");

  // Build register fields and maps
  regmodel.build();

  // Lock model to prevent accidental structural changes
  regmodel.lock_model();

  // Store regmodel inside env_cfg so everyone can access it
  env_cfg.regmodel = regmodel;

  // -------------------------------------------------
  // allocate arrays
  // -------------------------------------------------
  agt_cfg = new[env_cfg.no_of_agents];
  env_cfg.agt_cfg = new[env_cfg.no_of_agents];

  foreach (agt_cfg[i]) begin
    agt_cfg[i] =
      uart_agt_config::type_id::create($sformatf("agt_cfg[%0d]", i));

    // get virtual interface from testbench
    if (!uvm_config_db#(virtual uart_if)::get(
          this, "", $sformatf("vif%0d", i+1), agt_cfg[i].vif)) begin
      `uvm_fatal("UART_TEST",
        $sformatf("GET failed for vif%0d", i+1))
    end

    agt_cfg[i].is_active = UVM_ACTIVE;
    env_cfg.agt_cfg[i]   = agt_cfg[i];
  end

  // -------------------------------------------------
  // pass global toggles into env config
  // -------------------------------------------------
  env_cfg.has_v_sequencer = has_v_sequencer;
  env_cfg.has_uart_agent  = has_uart_agent;
  env_cfg.has_sb          = has_sb;

  // -------------------------------------------------
  // publish env_cfg (contains regmodel also)
  // -------------------------------------------------
  uvm_config_db#(uart_env_config)::set(
    this, "*", "uart_env_config", env_cfg);

  // -------------------------------------------------
  // create environment
  // -------------------------------------------------
  envh = uart_env::type_id::create("envh", this);

endfunction : build_phase


// ------------------------------------------------------------------
// end_of_elaboration_phase implementation
// ------------------------------------------------------------------
function void uart_test_lib::end_of_elaboration_phase(uvm_phase phase);
  super.end_of_elaboration_phase(phase);
  uvm_top.print_topology();
endfunction : end_of_elaboration_phase
