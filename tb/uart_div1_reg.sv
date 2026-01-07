//============================================================
// UART DIV1 (Divisor Latch LSB)
// Lower byte of baud rate divisor
//============================================================

class uart_div1_reg extends uvm_reg;

  rand uvm_reg_field div_lsb; // [7:0]

  `uvm_object_utils(uart_div1_reg)

  function new(string name = "uart_div1_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    div_lsb = uvm_reg_field::type_id::create("div_lsb");
    div_lsb.configure(this, 8, 0, "RW", 0, 0, 1, 0, 1);

  endfunction

endclass
