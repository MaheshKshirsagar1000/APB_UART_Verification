class uart_env_config extends uvm_object;

  `uvm_object_utils(uart_env_config)

  // -------------------------------------------------
  // Environment enable flags (AS-IS)
  // -------------------------------------------------
  bit has_v_sequencer;
  bit has_uart_agent;
  bit has_sb;

  // -------------------------------------------------
  // Agent configuration array (AS-IS)
  // -------------------------------------------------
  uart_agt_config agt_cfg[];   // 2 agents
  int no_of_agents = 2;

  // -------------------------------------------------
  // RAL register model handle (NEW – naming SAFE)
  // -------------------------------------------------
  uart_reg_block regmodel;

  // -------------------------------------------------
  // Constructor (AS-IS)
  // -------------------------------------------------
  extern function new(string name = "uart_env_config");

endclass : uart_env_config


function uart_env_config::new(string name = "uart_env_config");
  super.new(name);
endfunction : new
