package uart_pkg;

  import uvm_pkg::*;

  `include "uvm_macros.svh"
  // -------------------------------------------------
// UART RAL Register Classes
// -------------------------------------------------
`include "uart_lcr_reg.sv"     // Line Control Register
`include "uart_ier_reg.sv"     // Interrupt Enable Register
`include "uart_iir_reg.sv"     // Interrupt Identification Register
`include "uart_fcr_reg.sv"     // FIFO Control Register
`include "uart_mcr_reg.sv"     // Modem Control Register
`include "uart_lsr_reg.sv"     // Line Status Register
`include "uart_msr_reg.sv"     // Modem Status Register
`include "uart_div1_reg.sv"    // Divisor LSB
`include "uart_div2_reg.sv"    // Divisor MSB

   `include "uart_reg_block.sv"
  // Config
  `include "uart_agt_config.sv"
  `include "uart_env_config.sv"

  // Trans
  `include "uart_trans.sv"

  // Inside Agent
  `include "uart_sequencer.sv"
  `include "uart_sequence.sv"
  `include "uart_driver.sv"
  `include "uart_monitor.sv"

  // Inside Agent Top
  `include "uart_agent.sv"

  // Inside ENV
  `include "v_sequencer.sv"
  `include "v_sequence.sv"
  `include "uart_sb.sv"
  `include "uart_agt_top.sv"

  // Inside TEST
  `include "uart_env.sv"

  // Inside TOP
  `include "uart_test_lib.sv"
  `include "uart_tests.sv"

endpackage : uart_pkg
