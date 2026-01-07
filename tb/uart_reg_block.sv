/*//============================================================
// UART Register Block
// This block groups all UART registers together
// and defines address mapping + HDL paths
//============================================================

class uart_reg_block extends uvm_reg_block;

  // ---------------------------------------------------------
  // Register handles (only enabled ones are used now)
  // ---------------------------------------------------------
  // uart_rxd_reg  rxd;   // Receiver buffer (RO)
  // uart_txd_reg  txd;   // Transmitter holding (WO)
  //uart_ier_reg  ier;     // Interrupt Enable Register
  // uart_iir_reg  iir;   // Interrupt Identification Register
  // uart_fcr_reg  fcr;   // FIFO Control Register
  uart_lcr_reg  lcr;     // Line Control Register
  // uart_mcr_reg  mcr;   // Modem Control Register
  // uart_lsr_reg  lsr;   // Line Status Register
  // uart_msr_reg  msr;   // Modem Status Register
  // uart_div1_reg div1;  // Divisor LSB
  // uart_div2_reg div2;  // Divisor MSB

  // Default register map
  uvm_reg_map default_map;

  // Factory registration
  `uvm_object_utils(uart_reg_block)

  // ---------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------
  function new(string name = "uart_reg_block");
    super.new(name, UVM_NO_COVERAGE);
  endfunction

  // ---------------------------------------------------------
  // Build function
  // Creates registers, maps them, and sets HDL paths
  // ---------------------------------------------------------
  virtual function void build();

    //=======================================================
    // STEP 1: Create register objects
    // type_id::create → factory-based creation
    // get_full_name() → hierarchical naming
    //=======================================================
   // ier = uart_ier_reg::type_id::create("ier", , get_full_name());
    lcr = uart_lcr_reg::type_id::create("lcr");

    //=======================================================
    // STEP 2: Build each register
    // build() → creates fields inside the register
    // configure() → attaches register to this block
    //=======================================================
 //   ier.build();
  //  ier.configure(this, null, "");

    lcr.build();
    lcr.configure(this);   // no parent map yet

    //=======================================================
    // STEP 3: Create default address map
    // "default_map" : map name
    // 0             : base address
    // 4             : byte addressing (APB = 32-bit)
    // LITTLE_ENDIAN : UART registers are little-endian
    //=======================================================
    default_map = create_map(
      "default_map",
      0,
      4,
      UVM_LITTLE_ENDIAN
    );

    //=======================================================
    // STEP 4: Add registers to address map
    // add_reg(register, offset, access)
    //=======================================================

    // IER at offset 0x04, Read-Write
 //   default_map.add_reg(ier, 'h04, "RW");

    // LCR at offset 0x0C, Read-Write
    default_map.add_reg(lcr, 'h0C, "RW");

    //=======================================================
    // STEP 5: HDL path mapping (for backdoor access)
    // Maps RAL register to RTL signal
    //=======================================================
    lcr.add_hdl_path_slice("LCR", 0, 7);  // LCR[7:0]
  //  ier.add_hdl_path_slice("IER", 0, 7);  // IER[7:0]

    //=======================================================
    // STEP 6: Set backdoor root path
    // Used for backdoor reads/writes
    //=======================================================
    add_hdl_path("uart_tb_top.DUV1.control", "RTL");

  endfunction

endclass
*/


//============================================================
// UART Register Block
// Groups all UART registers
// Defines address map + HDL backdoor paths
//============================================================

class uart_reg_block extends uvm_reg_block;

  // ---------------------------------------------------------
  // Register handles
  // ---------------------------------------------------------
  uart_ier_reg  ier;     // Interrupt Enable Register
  uart_iir_reg  iir;     // Interrupt Identification Register (RO)
  uart_fcr_reg  fcr;     // FIFO Control Register (WO)
  uart_lcr_reg  lcr;     // Line Control Register  ⭐ KEEP SAME
  uart_mcr_reg  mcr;     // Modem Control Register
  uart_lsr_reg  lsr;     // Line Status Register (RO)
  uart_msr_reg  msr;     // Modem Status Register (RO)
  uart_div1_reg div1;    // Divisor LSB
  uart_div2_reg div2;    // Divisor MSB

  // Default register map
  uvm_reg_map default_map;

  // Factory registration
  `uvm_object_utils(uart_reg_block)

  // ---------------------------------------------------------
  // Constructor
  // ---------------------------------------------------------
  function new(string name = "uart_reg_block");
    super.new(name, UVM_NO_COVERAGE);
  endfunction

  // ---------------------------------------------------------
  // Build function
  // ---------------------------------------------------------
  virtual function void build();

    //=======================================================
    // STEP 1: Create register objects
    // Factory-based creation
    //=======================================================
    ier  = uart_ier_reg ::type_id::create("ier");
    iir  = uart_iir_reg ::type_id::create("iir");
    fcr  = uart_fcr_reg ::type_id::create("fcr");
    lcr  = uart_lcr_reg ::type_id::create("lcr"); // SAME AS BEFORE
    mcr  = uart_mcr_reg ::type_id::create("mcr");
    lsr  = uart_lsr_reg ::type_id::create("lsr");
    msr  = uart_msr_reg ::type_id::create("msr");
    div1 = uart_div1_reg::type_id::create("div1");
    div2 = uart_div2_reg::type_id::create("div2");

    //=======================================================
    // STEP 2: Build & configure registers
    // build()     → creates fields
    // configure() → attaches register to this block
    //=======================================================
    ier.build();   ier.configure(this, null, "");
    iir.build();   iir.configure(this, null, "");
    fcr.build();   fcr.configure(this, null, "");
    
    lcr.build();
    lcr.configure(this);   // ⭐ UNCHANGED (your original)

    mcr.build();   mcr.configure(this, null, "");
    lsr.build();   lsr.configure(this, null, "");
    msr.build();   msr.configure(this, null, "");
    div1.build();  div1.configure(this, null, "");
    div2.build();  div2.configure(this, null, "");

    //=======================================================
    // STEP 3: Create default address map
    // base = 0x0
    // stride = 4 bytes (APB = 32-bit)
    //=======================================================
    default_map = create_map(
      "default_map",
      0,
      4,
      UVM_LITTLE_ENDIAN
    );

    //=======================================================
    // STEP 4: Add registers to address map
    // Offset values taken from UART datasheet
    //=======================================================
    default_map.add_reg(ier , 'h04, "RW");
    default_map.add_reg(iir , 'h08, "RO");
    default_map.add_reg(fcr , 'h08, "WO");
    default_map.add_reg(lcr , 'h0C, "RW");
    default_map.add_reg(mcr , 'h10, "RW");
    default_map.add_reg(lsr , 'h14, "RO");
    default_map.add_reg(msr , 'h18, "RO");
    default_map.add_reg(div1, 'h1C, "RW");
    default_map.add_reg(div2, 'h20, "RW");

    //=======================================================
    // STEP 5: HDL path mapping (Backdoor access)
    // Each register mapped to RTL signal
    //=======================================================
    ier .add_hdl_path_slice("IER" , 0, 7);
    iir .add_hdl_path_slice("IIR" , 0, 7);
    fcr .add_hdl_path_slice("FCR" , 0, 7);
    lcr .add_hdl_path_slice("LCR" , 0, 7); // SAME AS BEFORE
    mcr .add_hdl_path_slice("MCR" , 0, 7);
    lsr .add_hdl_path_slice("LSR" , 0, 7);
    msr .add_hdl_path_slice("MSR" , 0, 7);
    div1.add_hdl_path_slice("DIV1", 0, 7);
    div2.add_hdl_path_slice("DIV2", 0, 7);

    //=======================================================
    // STEP 6: Set HDL root path
    // This is the RTL module containing UART registers
    //=======================================================
    add_hdl_path("uart_tb_top.DUV1.control", "RTL");

  endfunction

endclass
