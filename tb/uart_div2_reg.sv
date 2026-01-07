//============================================================
// UART DIV2 (Divisor Latch MSB)
// Upper byte of baud rate divisor
//============================================================

class uart_div2_reg extends uvm_reg;

  rand uvm_reg_field div_msb; // [7:0]

  `uvm_object_utils(uart_div2_reg)

  function new(string name = "uart_div2_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    div_msb = uvm_reg_field::type_id::create("div_msb");
    div_msb.configure(this, 8, 0, "RW", 0, 0, 1, 0, 1);

  endfunction

endclass
