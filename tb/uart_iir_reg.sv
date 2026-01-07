//============================================================
// UART IIR (Interrupt Identification Register)
// Indicates pending interrupt and its type
//============================================================

class uart_iir_reg extends uvm_reg;

  // ---------------------------------------------------------
  // Field declarations
  // ---------------------------------------------------------
       uvm_reg_field int_pending;  // [0] 0 = interrupt pending
       uvm_reg_field int_id;       // [3:1] Interrupt ID
       uvm_reg_field reserved;     // [7:4] Reserved

  `uvm_object_utils(uart_iir_reg)

  function new(string name = "uart_iir_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    // Interrupt pending bit (active low)
    int_pending = uvm_reg_field::type_id::create("int_pending");
    int_pending.configure(this, 1, 0, "RO", 0, 1, 1, 0, 1);

    // Interrupt identification
    int_id = uvm_reg_field::type_id::create("int_id");
    int_id.configure(this, 3, 1, "RO", 0, 3'b000, 1, 0, 1);

    // Reserved bits
    reserved = uvm_reg_field::type_id::create("reserved");
    reserved.configure(this, 4, 4, "RO", 0, 4'hC, 1, 0, 0);

  endfunction

endclass
