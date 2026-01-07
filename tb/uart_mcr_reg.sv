//============================================================
// UART MCR (Modem Control Register)
// Controls modem outputs and loopback mode
//============================================================

class uart_mcr_reg extends uvm_reg;

  rand uvm_reg_field dtr;        // [0] Data Terminal Ready
  rand uvm_reg_field rts;        // [1] Request To Send
  rand uvm_reg_field out1;       // [2] Auxiliary output 1
  rand uvm_reg_field out2;       // [3] Auxiliary output 2
  rand uvm_reg_field loopback;   // [4] Loopback enable
       uvm_reg_field reserved;   // [7:5] Reserved

  `uvm_object_utils(uart_mcr_reg)

  function new(string name = "uart_mcr_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    dtr = uvm_reg_field::type_id::create("dtr");
    dtr.configure(this, 1, 0, "RW", 0, 0, 1, 0, 1);

    rts = uvm_reg_field::type_id::create("rts");
    rts.configure(this, 1, 1, "RW", 0, 0, 1, 0, 1);

    out1 = uvm_reg_field::type_id::create("out1");
    out1.configure(this, 1, 2, "RW", 0, 0, 1, 0, 1);

    out2 = uvm_reg_field::type_id::create("out2");
    out2.configure(this, 1, 3, "RW", 0, 0, 1, 0, 1);

    loopback = uvm_reg_field::type_id::create("loopback");
    loopback.configure(this, 1, 4, "RW", 0, 0, 1, 0, 1);

    reserved = uvm_reg_field::type_id::create("reserved");
    reserved.configure(this, 3, 5, "RW", 0, 0, 1, 0, 0);

  endfunction

endclass
