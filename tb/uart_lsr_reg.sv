//============================================================
// UART LSR (Line Status Register)
// Indicates data readiness and error conditions
//============================================================

class uart_lsr_reg extends uvm_reg;

       uvm_reg_field data_ready;     // [0] RX data available
       uvm_reg_field overrun_err;    // [1] Overrun error
       uvm_reg_field parity_err;     // [2] Parity error
       uvm_reg_field framing_err;    // [3] Framing error
       uvm_reg_field break_int;      // [4] Break interrupt
       uvm_reg_field thr_empty;      // [5] THR empty
       uvm_reg_field tx_empty;       // [6] Transmitter empty
       uvm_reg_field reserved;       // [7]

  `uvm_object_utils(uart_lsr_reg)

  function new(string name = "uart_lsr_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    data_ready  = uvm_reg_field::type_id::create("data_ready");
    data_ready.configure(this, 1, 0, "RO", 0, 0, 1, 0, 1);

    overrun_err = uvm_reg_field::type_id::create("overrun_err");
    overrun_err.configure(this, 1, 1, "RO", 0, 0, 1, 0, 1);

    parity_err  = uvm_reg_field::type_id::create("parity_err");
    parity_err.configure(this, 1, 2, "RO", 0, 0, 1, 0, 1);

    framing_err = uvm_reg_field::type_id::create("framing_err");
    framing_err.configure(this, 1, 3, "RO", 0, 0, 1, 0, 1);

    break_int   = uvm_reg_field::type_id::create("break_int");
    break_int.configure(this, 1, 4, "RO", 0, 0, 1, 0, 1);

    thr_empty   = uvm_reg_field::type_id::create("thr_empty");
    thr_empty.configure(this, 1, 5, "RO", 0, 1, 1, 0, 1);

    tx_empty    = uvm_reg_field::type_id::create("tx_empty");
    tx_empty.configure(this, 1, 6, "RO", 0, 1, 1, 0, 1);

    reserved    = uvm_reg_field::type_id::create("reserved");
    reserved.configure(this, 1, 7, "RO", 0, 0, 1, 0, 0);

  endfunction

endclass
