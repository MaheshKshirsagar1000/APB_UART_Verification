//============================================================
// UART MSR (Modem Status Register)
// Shows modem input status and change flags
//============================================================

class uart_msr_reg extends uvm_reg;

       uvm_reg_field dcts;       // [0] Delta CTS
       uvm_reg_field ddsr;       // [1] Delta DSR
       uvm_reg_field teri;       // [2] Trailing edge RI
       uvm_reg_field ddcd;       // [3] Delta DCD
       uvm_reg_field cts;        // [4] CTS
       uvm_reg_field dsr;        // [5] DSR
       uvm_reg_field ri;         // [6] RI
       uvm_reg_field dcd;        // [7] DCD

  `uvm_object_utils(uart_msr_reg)

  function new(string name = "uart_msr_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    dcts = uvm_reg_field::type_id::create("dcts");
    dcts.configure(this, 1, 0, "RO", 0, 0, 1, 0, 1);

    ddsr = uvm_reg_field::type_id::create("ddsr");
    ddsr.configure(this, 1, 1, "RO", 0, 0, 1, 0, 1);

    teri = uvm_reg_field::type_id::create("teri");
    teri.configure(this, 1, 2, "RO", 0, 0, 1, 0, 1);

    ddcd = uvm_reg_field::type_id::create("ddcd");
    ddcd.configure(this, 1, 3, "RO", 0, 0, 1, 0, 1);

    cts  = uvm_reg_field::type_id::create("cts");
    cts.configure(this, 1, 4, "RO", 0, 0, 1, 0, 1);

    dsr  = uvm_reg_field::type_id::create("dsr");
    dsr.configure(this, 1, 5, "RO", 0, 0, 1, 0, 1);

    ri   = uvm_reg_field::type_id::create("ri");
    ri.configure(this, 1, 6, "RO", 0, 0, 1, 0, 1);

    dcd  = uvm_reg_field::type_id::create("dcd");
    dcd.configure(this, 1, 7, "RO", 0, 0, 1, 0, 1);

  endfunction

endclass
