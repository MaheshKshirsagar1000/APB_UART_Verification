//============================================================
// UART LCR (Line Control Register)
// Controls word length, stop bits, parity, break control
//============================================================

class uart_lcr_reg extends uvm_reg;

  // ---------------------------------------------------------
  // Field declarations (each maps to a bit/bit-field in LCR)
  // ---------------------------------------------------------
  rand uvm_reg_field word_len;      // [1:0] Word length
  rand uvm_reg_field stop_bits;     // [2]   Stop bit select
  rand uvm_reg_field parity_en;     // [3]   Parity enable
  rand uvm_reg_field even_parity;   // [4]   Even/Odd parity
  rand uvm_reg_field stick_parity;  // [5]   Stick parity
  rand uvm_reg_field break_ctrl;    // [6]   Break control
       uvm_reg_field reserved;      // [7]   Reserved bit

  // Factory registration
  `uvm_object_utils(uart_lcr_reg)

  // ---------------------------------------------------------
  // Constructor
  // name  : register name
  // 8     : register width = 8 bits
  // UVM_NO_COVERAGE : no functional coverage for now
  // ---------------------------------------------------------
  function new(string name = "uart_lcr_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  // ---------------------------------------------------------
  // Build function – defines all register fields
  // ---------------------------------------------------------
  virtual function void build();

    //=======================================================
    // word_len [1:0] – Word Length Select
    // 00 → 5 bits
    // 01 → 6 bits
    // 10 → 7 bits
    // 11 → 8 bits (default)
    //=======================================================
    word_len = uvm_reg_field::type_id::create("word_len");
    word_len.configure(
      this,       // parent register
      2,          // size (2 bits)
      0,          // lsb position
      "RW",       // access type
      0,          // volatile (stored value)
      2'h3,       // reset value = 11 → 8-bit data
      1,          // has reset
      0,          // is_rand (controlled by test)
      1           // individually accessible
    );

    //=======================================================
    // stop_bits [2]
    // 0 → 1 stop bit
    // 1 → 2 stop bits
    //=======================================================
    stop_bits = uvm_reg_field::type_id::create("stop_bits");
    stop_bits.configure(
      this,
      1,          // 1 bit
      2,          // bit position
      "RW",
      0,
      0,          // reset = 0 → 1 stop bit
      1,
      0,
      1
    );

    //=======================================================
    // parity_en [3]
    // 0 → parity disabled
    // 1 → parity enabled
    //=======================================================
    parity_en = uvm_reg_field::type_id::create("parity_en");
    parity_en.configure(
      this,
      1,
      3,
      "RW",
      0,
      0,          // parity disabled after reset
      1,
      0,
      1
    );

    //=======================================================
    // even_parity [4]
    // 0 → odd parity
    // 1 → even parity
    // Valid only when parity_en = 1
    //=======================================================
    even_parity = uvm_reg_field::type_id::create("even_parity");
    even_parity.configure(
      this,
      1,
      4,
      "RW",
      0,
      0,
      1,
      0,
      1
    );

    //=======================================================
    // stick_parity [5]
    // Forces parity bit to fixed 0 or 1
    //=======================================================
    stick_parity = uvm_reg_field::type_id::create("stick_parity");
    stick_parity.configure(
      this,
      1,
      5,
      "RW",
      0,
      0,
      1,
      0,
      1
    );

    //=======================================================
    // break_ctrl [6]
    // 1 → forces TX line to logic 0 (break condition)
    //=======================================================
    break_ctrl = uvm_reg_field::type_id::create("break_ctrl");
    break_ctrl.configure(
      this,
      1,
      6,
      "RW",
      0,
      0,
      1,
      0,
      1
    );

    //=======================================================
    // reserved [7]
    // Reserved bit – should not be accessed individually
    //=======================================================
    reserved = uvm_reg_field::type_id::create("reserved");
    reserved.configure(
      this,
      1,
      7,
      "RW",
      0,
      0,
      1,
      0,
      0          // not individually accessible
    );

  endfunction

endclass
