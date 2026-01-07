//============================================================
// UART IER (Interrupt Enable Register)
// Enables individual UART interrupt sources
//============================================================

class uart_ier_reg extends uvm_reg;

  // ---------------------------------------------------------
  // Field declarations
  // ---------------------------------------------------------
  rand uvm_reg_field rx_data_int;    // [0] RX data available interrupt enable
  rand uvm_reg_field thr_empty_int;  // [1] THR empty interrupt enable
  rand uvm_reg_field line_stat_int;  // [2] Line status interrupt enable
  rand uvm_reg_field modem_stat_int; // [3] Modem status interrupt enable
       uvm_reg_field reserved;       // [7:4] Reserved

  `uvm_object_utils(uart_ier_reg)

  function new(string name = "uart_ier_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    // RX Data Available interrupt
    rx_data_int = uvm_reg_field::type_id::create("rx_data_int");
    rx_data_int.configure(this, 1, 0, "RW", 0, 0, 1, 0, 1);

    // THR Empty interrupt
    thr_empty_int = uvm_reg_field::type_id::create("thr_empty_int");
    thr_empty_int.configure(this, 1, 1, "RW", 0, 0, 1, 0, 1);

    // Line Status interrupt
    line_stat_int = uvm_reg_field::type_id::create("line_stat_int");
    line_stat_int.configure(this, 1, 2, "RW", 0, 0, 1, 0, 1);

    // Modem Status interrupt
    modem_stat_int = uvm_reg_field::type_id::create("modem_stat_int");
    modem_stat_int.configure(this, 1, 3, "RW", 0, 0, 1, 0, 1);

    // Reserved bits [7:4]
    reserved = uvm_reg_field::type_id::create("reserved");
    reserved.configure(this, 4, 4, "RW", 0, 0, 1, 0, 0);

  endfunction

endclass
