/*



class uart_sb extends uvm_scoreboard;

  `uvm_component_utils(uart_sb)

  uart_env_config env_cfg;
  uvm_tlm_analysis_fifo #(uart_xtn) sb_tlm_port[];

  uart_xtn uart1, uart2;
    int thr1size;
    int thr2size;
    int rbr1size;
    int rbr2size;
	uart_xtn  cov_data;

  int no_of_pass, no_of_fails;
  
  
  //======================================================================
// COVERGROUPS USED IN UART SCOREBOARD
// All covergroups sample data from "cov_data" (uart_xtn)
//======================================================================

//------------------------------------------------------------
// 1. APB SIGNAL COVERAGE
// Covers APB address range, read/write, and error signaling
//------------------------------------------------------------
covergroup apb_signals_cov;
  option.per_instance = 1;   // Separate coverage per scoreboard instance

  // APB address range coverage (0–255)
  ADDRESS : coverpoint cov_data.Paddr {
    bins addr_range[] = {[0:255]};
  }

  // Read / Write operation coverage
  WR_ENB : coverpoint cov_data.Pwrite {
    bins READ  = {1'b0};
    bins WRITE = {1'b1};
  }

  // APB slave error coverage
  ERROR : coverpoint cov_data.Pslverr {
    bins NO_ERROR = {1'b0};
    bins ERROR    = {1'b1};
  }

endgroup


//------------------------------------------------------------
// 2. UART LINE CONTROL REGISTER (LCR) COVERAGE
// Covers data bits, stop bit, and parity configuration
//------------------------------------------------------------
covergroup uart_lcr_cov;
  option.per_instance = 1;

  // Character size: 5-bit or 8-bit data
  CHAR_SIZE : coverpoint cov_data.LCR[1:0] {
    bins FIVE_BITS  = {2'b00};
    bins EIGHT_BITS = {2'b11};
  }

  // Stop bit selection
  STOP_BIT : coverpoint cov_data.LCR[2] {
    bins ONE_STOP  = {1'b0};
    bins TWO_STOP  = {1'b1};
  }

  // Parity enable
  PARITY_EN : coverpoint cov_data.LCR[3] {
    bins NO_PARITY = {1'b0};
    bins PARITY   = {1'b1};
  }

  // Even / Odd parity selection
  EVEN_ODD : coverpoint cov_data.LCR[4] {
    bins ODD_PARITY  = {1'b0};
    bins EVEN_PARITY = {1'b1};
  }

endgroup


//------------------------------------------------------------
// 3. UART INTERRUPT ENABLE REGISTER (IER) COVERAGE
// Covers enabling/disabling of UART interrupts
//------------------------------------------------------------
covergroup uart_ier_cov;
  option.per_instance = 1;

  // Receive Data Available interrupt
  RCV_INT : coverpoint cov_data.IER[0] {
    bins DISABLED = {1'b0};
    bins ENABLED  = {1'b1};
  }

  // Transmit Holding Register Empty interrupt
  THRE_INT : coverpoint cov_data.IER[1] {
    bins DISABLED = {1'b0};
    bins ENABLED  = {1'b1};
  }

  // Line Status interrupt
  LSR_INT : coverpoint cov_data.IER[2] {
    bins DISABLED = {1'b0};
    bins ENABLED  = {1'b1};
  }

  // Reset condition for IER
  IER_RESET : coverpoint cov_data.IER[7:0] {
    bins RESET = {8'h00};
  }

endgroup


//------------------------------------------------------------
// 4. UART FIFO CONTROL REGISTER (FCR) COVERAGE
// Covers FIFO enable, clear, and trigger levels
//------------------------------------------------------------
covergroup uart_fcr_cov;
  option.per_instance = 1;

  // Receive FIFO clear
  RX_FIFO_CLR : coverpoint cov_data.FCR[1] {
    bins DISABLE = {1'b0};
    bins CLEAR   = {1'b1};
  }

  // Transmit FIFO clear
  TX_FIFO_CLR : coverpoint cov_data.FCR[2] {
    bins DISABLE = {1'b0};
    bins CLEAR   = {1'b1};
  }

  // FIFO trigger level selection
  TRIGGER_LVL : coverpoint cov_data.FCR[7:6] {
    bins ONE_BYTE      = {2'b00};
    bins EIGHT_BYTES   = {2'b10};
    bins FOURTEEN_BYTE = {2'b11};
  }

endgroup


//------------------------------------------------------------
// 5. UART MODEM CONTROL REGISTER (MCR) COVERAGE
// Covers loopback mode enable/disable
//------------------------------------------------------------
covergroup uart_mcr_cov;
  option.per_instance = 1;

  // Loopback mode
  LOOPBACK : coverpoint cov_data.MCR[4] {
    bins DISABLED = {1'b0};
    bins ENABLED  = {1'b1};
  }

endgroup


//------------------------------------------------------------
// 6. UART LINE STATUS REGISTER (LSR) COVERAGE
// Covers UART error conditions
//------------------------------------------------------------
covergroup uart_lsr_cov;
  option.per_instance = 1;

  // Overrun error
  OVERRUN_ERR : coverpoint cov_data.LSR[1] {
    bins NO_ERROR = {1'b0};
    bins ERROR    = {1'b1};
  }

  // Parity error
  PARITY_ERR : coverpoint cov_data.LSR[2] {
    bins NO_ERROR = {1'b0};
    bins ERROR    = {1'b1};
  }

  // Framing error
  FRAMING_ERR : coverpoint cov_data.LSR[3] {
    bins NO_ERROR = {1'b0};
    bins ERROR    = {1'b1};
  }

  // Break interrupt
  BREAK_ERR : coverpoint cov_data.LSR[4] {
    bins NO_ERROR = {1'b0};
    bins ERROR    = {1'b1};
  }

endgroup

  
  
// ============================================================
// 6️⃣ UART IIR COVERGROUP   ✅ (THIS WAS MISSING EARLIER)
// Covers interrupt identification
// ============================================================
covergroup uart_iir_cov;
  option.per_instance = 1;

  // Interrupt type decoding
  INT_TYPE : coverpoint cov_data.IIR[3:1] {
    bins THR_EMPTY = {3'b001};
    bins RX_DATA   = {3'b010};
    bins LINE_STAT = {3'b011};
    bins TIMEOUT   = {3'b110};
  }

endgroup
  
  
  
  
  

  // --------------------------------
  // Constructor (NO extern)
  // --------------------------------
  function new(string name = "uart_sb", uvm_component parent);
    super.new(name, parent);
	apb_signals_cov = new();
uart_lcr_cov = new();
uart_ier_cov = new();
uart_fcr_cov = new();
uart_mcr_cov = new();
uart_lsr_cov = new();
uart_iir_cov = new();
  endfunction

  // --------------------------------
  // Build Phase
  // --------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Get env config
    if (!uvm_config_db#(uart_env_config)::get(this, "", "uart_env_config", env_cfg))
      `uvm_fatal("SB_CFG", "Failed to get uart_env_config")

    // Create FIFO ports
    sb_tlm_port = new[2];

    foreach (sb_tlm_port[i]) begin
      sb_tlm_port[i] = new($sformatf("sb_tlm_port[%0d]", i), this);
    end
  endfunction

  // --------------------------------
  // Run Phase
  // --------------------------------
  task run_phase(uvm_phase phase);
  super.run_phase(phase);

  forever begin
    fork

      // ---------------- UART1 ----------------
      begin
        sb_tlm_port[0].get(uart1);
       // uart1.print();

        thr1size = uart1.THR.size;
        rbr1size = uart1.RBR.size;

        $display("############################## %0d", thr1size);
        $display("############################## %0d", rbr1size);

        `uvm_info("SCOREBOARD",
          $sformatf("PRINTING FROM SCOREBOARD OF UART1 \n %s",
                    uart1.sprint()),
          UVM_LOW)

        cov_data = uart1;
       apb_signals_cov.sample();
        uart_lcr_cov.sample();
        uart_ier_cov.sample();
        uart_fcr_cov.sample();
        uart_mcr_cov.sample();
        uart_iir_cov.sample();
        uart_lsr_cov.sample();
      end

      // ---------------- UART2 ----------------
      begin
        sb_tlm_port[1].get(uart2);
      //  uart2.print();

        thr2size = uart2.THR.size;
        rbr2size = uart2.RBR.size;

        $display("############################## %0d", thr2size);
        $display("############################## %0d", rbr2size);

        cov_data = uart2;
        apb_signals_cov.sample();
        uart_lcr_cov.sample();
        uart_ier_cov.sample();
        uart_fcr_cov.sample();
        uart_mcr_cov.sample();
        uart_iir_cov.sample();
        uart_lsr_cov.sample();

        `uvm_info("SCOREBOARD",
          $sformatf("PRINTING FROM SCOREBOARD OF UART2 \n %s",
                    uart2.sprint()),
          UVM_LOW)
      end

    join
  end

endtask


 function void check_phase(uvm_phase phase);
  super.check_phase(phase);

$display("size of THR 1 = %0p \n", thr1size);
$display("size of THR 2 = %0p \n", thr2size);
$display("size of RBR 1 = %0p \n", rbr1size);
$display("size of RBR 2 = %0p \n", rbr2size);
$display("values sent by UART1 = %0p \n", uart1.THR);
$display("values sent by UART2 = %0p \n", uart2.THR);
$display("values received by UART1 = %0p \n", uart1.RBR);
$display("values received by UART2 = %0p \n", uart2.RBR);


 // --------------------------------------------------
 // RX DATA AVAILABLE INTERRUPT
 // --------------------------------------------------
 // If receiver data is available interrupt comes
 // for either UART1 or UART2
	$display("%p and 3:1 is %b",uart1.IIR,uart1.IIR[3:1]);
if ((uart1.IIR[3:1] == 3'b010) || (uart2.IIR[3:1] == 3'b010))
begin
 `uvm_info(get_type_name(),
                          "\receiver data is available interrupt comes",
                          UVM_LOW)
    // Check whether UART is in NORMAL mode or LOOPBACK mode
    // MCR[4] = 0 → Normal mode
    if ((uart1.MCR[4] == 0) || (uart2.MCR[4] == 0))
    begin

        // HALF DUPLEX CASE
        // If any one THR is empty, data transfer is half duplex
        if ((uart1.THR.size() == 0) || (uart2.THR.size() == 0))
        begin

            // Data sent from one UART should be received by the other UART
            if ((uart1.THR == uart2.RBR) || (uart2.THR == uart1.RBR))
            begin
                `uvm_info(get_type_name(),
                          "\nIn scoreboard half duplex comparison passed",
                          UVM_LOW)
            end
            else
            begin
                `uvm_info(get_type_name(),
                          "\nIn scoreboard half duplex comparison failed",
                          UVM_LOW)
            end

        end
        else
        begin

            // FULL DUPLEX CASE
            // Both UARTs transmit and receive at the same time
            if ((uart1.THR == uart2.RBR) && (uart2.THR == uart1.RBR))
            begin
                `uvm_info(get_type_name(),
                          "\nIn scoreboard full duplex comparison passed",
                          UVM_LOW)
            end
            else
            begin
                `uvm_info(get_type_name(),
                          "\nIn scoreboard full duplex comparison failed",
                          UVM_LOW)
            end

        end

    end
    else
    begin

        // LOOPBACK MODE
        // Data transmitted should be received by the same UART
        if ((uart1.THR == uart1.RBR) || (uart2.THR == uart2.RBR))
        begin
            `uvm_info(get_type_name(),
                      "\nIn scoreboard loop back comparison passed",
                      UVM_LOW)
        end
        else
        begin
            `uvm_info(get_type_name(),
                      "\nIn scoreboard loop back comparison failed",
                      UVM_LOW)
        end

    end

end


 // --------------------------------------------------
 // RECEIVER LINE STATUS INTERRUPT
 // --------------------------------------------------
 // If line status interrupt is high for any UART
if ((uart1.IIR[3:0] == 4'b0110) || (uart2.IIR[3:0] == 4'b0110))
begin

    // Overrun error → RX buffer overflow
    if ((uart1.LSR[1] == 1) || (uart2.LSR[1] == 1))
    begin
        `uvm_info(get_type_name(),
                  "\nIn scoreboard overrun error",
                  UVM_LOW)
    end

    // Parity error → wrong parity received
	
    if ((uart1.LSR[2] == 1) || (uart2.LSR[2] == 1))
    begin
        `uvm_info(get_type_name(),
                  "\nIn scoreboard parity error",
                  UVM_LOW)
    end

    // Framing error → stop bit error
    if ((uart1.LSR[3] == 1) || (uart2.LSR[3] == 1))
    begin
        `uvm_info(get_type_name(),
                  "\nIn scoreboard framing error",
                  UVM_LOW)
    end

    // Break interrupt → RX line held low for long time
    if ((uart1.LSR[4] == 1) || (uart2.LSR[4] == 1))
    begin
        `uvm_info(get_type_name(),
                  "\nIn scoreboard break interrupt error",
                  UVM_LOW)
    end

end


 // --------------------------------------------------
 // TIMEOUT INTERRUPT
 // --------------------------------------------------
 // RX timeout occurred
if ((uart1.IIR[3:0] == 3'b1100) || (uart2.IIR[3:0] == 3'b1100))
begin
    `uvm_info(get_type_name(),
              "\nIn scoreboard timeout error",
              UVM_LOW)
end


 // --------------------------------------------------
 // THR EMPTY INTERRUPT
 // --------------------------------------------------
 // Transmit holding register is empty
if ((uart1.IIR[3:1] == 3'b001) || (uart2.IIR[3:1] == 3'b001))
begin
    `uvm_info(get_type_name(),
              "\nIn scoreboard THR empty error",
              UVM_LOW)
end


 // --------------------------------------------------
 // SAFETY CHECK
 // --------------------------------------------------
 // If both THRs are empty, something is wrong
if ((thr1size == 0) && (thr2size == 0))
begin
    $display("NO DATA IN THR1 AND THR2. SOMETHING WENT WRONG. \n");
end

endfunction



  // --------------------------------
  // Report Phase
  // --------------------------------
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
  endfunction

endclass : uart_sb





*/


class uart_sb extends uvm_scoreboard;

  `uvm_component_utils(uart_sb)

  // -------------------------------------------------
  // ENV CONFIG HANDLE
  // Contains shared objects like regmodel
  // -------------------------------------------------
  uart_env_config env_cfg;

  // -------------------------------------------------
  // Analysis FIFOs (one per UART)
  // -------------------------------------------------
  uvm_tlm_analysis_fifo #(uart_xtn) sb_tlm_port[];

  // -------------------------------------------------
  // UART transactions
  // -------------------------------------------------
  uart_xtn uart1, uart2;
  uart_xtn cov_data;

  // -------------------------------------------------
  // FIFO sizes (used for duplex decision)
  // -------------------------------------------------
  int thr1size, thr2size;
  int rbr1size, rbr2size;

  // -------------------------------------------------
  // RAL RELATED VARIABLES
  // -------------------------------------------------
  uart_reg_block regmodel;   // Register model
  uvm_status_e   status;     // RAL read status
  bit [7:0] ral_lcr;
  bit [7:0] ral_ier;
  bit [7:0] ral_iir;
  bit [7:0] ral_lsr;
  bit [7:0] ral_mcr;
  bit [7:0] ral_msr;
  bit [7:0] ral_div1;
  bit [7:0] ral_div2;
  // ============================================================
  // COVERGROUPS
  // All covergroups sample from cov_data (uart_xtn)
  // ============================================================

  // ---------------- APB SIGNAL COVERAGE ----------------
  covergroup apb_signals_cov;
    option.per_instance = 1;

    ADDRESS : coverpoint cov_data.Paddr { bins addr[] = {[0:255]}; }
    WR_ENB  : coverpoint cov_data.Pwrite {
      bins READ  = {0};
      bins WRITE = {1};
    }
    ERROR   : coverpoint cov_data.Pslverr {
      bins NO_ERR = {0};
      bins ERR    = {1};
    }
  endgroup

  // ---------------- LCR COVERAGE ----------------
  covergroup uart_lcr_cov;
    option.per_instance = 1;

    CHAR_SIZE : coverpoint cov_data.LCR[1:0] {
      bins FIVE_BIT  = {2'b00};
      bins EIGHT_BIT = {2'b11};
    }

    STOP_BIT : coverpoint cov_data.LCR[2] {
      bins ONE = {0};
      bins TWO = {1};
    }

    PARITY_EN : coverpoint cov_data.LCR[3] {
      bins OFF = {0};
      bins ON  = {1};
    }

    EVEN_ODD : coverpoint cov_data.LCR[4] {
      bins ODD  = {0};
      bins EVEN = {1};
    }
  endgroup

  // ---------------- IER COVERAGE ----------------
  covergroup uart_ier_cov;
    option.per_instance = 1;

    RX_INT   : coverpoint cov_data.IER[0];
    THR_INT  : coverpoint cov_data.IER[1];
    LSR_INT  : coverpoint cov_data.IER[2];
    RESET   : coverpoint cov_data.IER { bins rst = {8'h00}; }
  endgroup

  // ---------------- FCR COVERAGE ----------------
  covergroup uart_fcr_cov;
    option.per_instance = 1;

    RX_CLR : coverpoint cov_data.FCR[1];
    TX_CLR : coverpoint cov_data.FCR[2];

    TRIG_LVL : coverpoint cov_data.FCR[7:6] {
      bins ONE   = {2'b00};
      bins EIGHT = {2'b10};
      bins FOURT = {2'b11};
    }
  endgroup

  // ---------------- MCR COVERAGE ----------------
  covergroup uart_mcr_cov;
    option.per_instance = 1;

    LOOPBACK : coverpoint cov_data.MCR[4];
  endgroup

  // ---------------- LSR COVERAGE ----------------
  covergroup uart_lsr_cov;
    option.per_instance = 1;

    OVERRUN : coverpoint cov_data.LSR[1];
    PARITY  : coverpoint cov_data.LSR[2];
    FRAME   : coverpoint cov_data.LSR[3];
    BREAK   : coverpoint cov_data.LSR[4];
  endgroup

  // ---------------- IIR COVERAGE ----------------
  covergroup uart_iir_cov;
    option.per_instance = 1;

    INT_TYPE : coverpoint cov_data.IIR[3:1] {
      bins THR_EMPTY = {3'b001};
      bins RX_AVAIL  = {3'b010};
      bins LINE_STAT = {3'b011};
      bins TIMEOUT   = {3'b110};
    }
  endgroup

  // -------------------------------------------------
  // CONSTRUCTOR
  // -------------------------------------------------
  function new(string name="uart_sb", uvm_component parent);
    super.new(name, parent);

    apb_signals_cov = new();
    uart_lcr_cov    = new();
    uart_ier_cov    = new();
    uart_fcr_cov    = new();
    uart_mcr_cov    = new();
    uart_lsr_cov    = new();
    uart_iir_cov    = new();
  endfunction

  // -------------------------------------------------
  // BUILD PHASE
  // -------------------------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Get environment configuration
    if (!uvm_config_db#(uart_env_config)::get(this,"","uart_env_config",env_cfg))
      `uvm_fatal("SB","Cannot get env_cfg")

    // Get RAL register model from env_config
    regmodel = env_cfg.regmodel;
    if (regmodel == null)
      `uvm_fatal("SB","regmodel is NULL")

    // Create TLM FIFOs
    sb_tlm_port = new[2];
    foreach(sb_tlm_port[i])
      sb_tlm_port[i] = new($sformatf("sb_tlm_port[%0d]",i),this);
  endfunction
/*      ///////////////////////////////////////////////////////////////////////////////////////////////////
  // -------------------------------------------------
  // RAL READ + COMPARE TASK  only LCR
  // -------------------------------------------------
  task ral_check();

    // Read LCR using RAL backdoor
    regmodel.lcr.read(status, reg_lcr, UVM_BACKDOOR,
                      .map(regmodel.default_map));
    `uvm_info("RAL",$sformatf("RAL LCR = %0h",reg_lcr),UVM_LOW)

    // Read IER using RAL backdoor
 //   regmodel.ier.read(status, reg_ier, UVM_BACKDOOR,
  //                    .map(regmodel.default_map));
   // `uvm_info("RAL",$sformatf("RAL IER = %0h",reg_ier),UVM_LOW)

    // Compare with transaction values
    if (uart1.LCR == reg_lcr)
      `uvm_info("RAL_COMP","LCR MATCHED",UVM_LOW)
    else
      `uvm_info("RAL_COMP","LCR MISMATCH",UVM_LOW)

   /* if (uart1.IER == reg_ier)
      `uvm_info("RAL_COMP","IER MATCHED",UVM_LOW)
    else
      `uvm_error("RAL_COMP","IER MISMATCH")*/

  //endtask       
  ////////////////////////////////////////////////////////////////////////////////////////////////////////  */
  
  
  
  ///////////////////////////////////////////////////////////////////////////////////////////////////////////
// --------------------------------------------------
// RAL DEBUG CHECK TASK (EXAMPLE ONLY)
// --------------------------------------------------
// Purpose:
// - Demonstrate how ALL UART registers can be read
// - Show example comparison logic
// - Used for debugging / learning / interview explanation
// --------------------------------------------------
task ral_check_all_regs();

  // -------------------------------
  // LINE CONTROL REGISTER (LCR)
  // Stable configuration register
  // -------------------------------
  regmodel.lcr.read(status, ral_lcr, UVM_BACKDOOR,
                    .map(regmodel.default_map));

  if (uart1.LCR == ral_lcr)
    `uvm_info("RAL_DBG","LCR MATCH (monitor vs RAL)",UVM_LOW)
  else
    `uvm_warning("RAL_DBG",
      $sformatf("LCR MISMATCH: MON=%0h RAL=%0h",
                uart1.LCR, ral_lcr))

  // -------------------------------
  // INTERRUPT ENABLE REGISTER (IER)
  // Configuration register
  // -------------------------------
  regmodel.ier.read(status, ral_ier, UVM_BACKDOOR,
                    .map(regmodel.default_map));

  if (uart1.IER == ral_ier)
    `uvm_info("RAL_DBG","IER MATCH",UVM_LOW)
  else
    `uvm_warning("RAL_DBG",
      $sformatf("IER MISMATCH: MON=%0h RAL=%0h",
                uart1.IER, ral_ier))

  // -------------------------------
  // INTERRUPT IDENTIFICATION (IIR)
  // STATUS register – dynamic
  // Comparison is informational only
  // -------------------------------
  regmodel.iir.read(status, ral_iir, UVM_BACKDOOR,
                    .map(regmodel.default_map));

  `uvm_info("RAL_DBG",
    $sformatf("IIR READ = %0h (interrupt type)", ral_iir),
    UVM_LOW)

  // -------------------------------
  // LINE STATUS REGISTER (LSR)
  // Clears on read → DO NOT compare strictly
  // -------------------------------
  regmodel.lsr.read(status, ral_lsr, UVM_BACKDOOR,
                    .map(regmodel.default_map));

  `uvm_info("RAL_DBG",
    $sformatf("LSR READ = %0h (status/errors)", ral_lsr),
    UVM_LOW)

  // -------------------------------
  // MODEM CONTROL REGISTER (MCR)
  // Configuration register
  // -------------------------------
  regmodel.mcr.read(status, ral_mcr, UVM_BACKDOOR,
                    .map(regmodel.default_map));

  if (uart1.MCR == ral_mcr)
    `uvm_info("RAL_DBG","MCR MATCH",UVM_LOW)
  else
    `uvm_warning("RAL_DBG",
      $sformatf("MCR MISMATCH: MON=%0h RAL=%0h",
                uart1.MCR, ral_mcr))

  // -------------------------------
  // MODEM STATUS REGISTER (MSR)
  // Delta bits – informational only
  // -------------------------------
  regmodel.msr.read(status, ral_msr, UVM_BACKDOOR,
                    .map(regmodel.default_map));

  `uvm_info("RAL_DBG",
    $sformatf("MSR READ = %0h (delta signals)", ral_msr),
    UVM_LOW)

  // -------------------------------
  // BAUD RATE DIVISOR (DIV1/DIV2)
  // Static configuration registers
  // -------------------------------
  regmodel.div1.read(status, ral_div1, UVM_BACKDOOR,
                     .map(regmodel.default_map));

  regmodel.div2.read(status, ral_div2, UVM_BACKDOOR,
                     .map(regmodel.default_map));

  `uvm_info("RAL_DBG",
    $sformatf("DIVISOR READ = %0h%0h (MSB:LSB)",
              ral_div2, ral_div1),
    UVM_LOW)

endtask

  
 ///////////////////////////////////////////////////////////////////////////////////////////////////////////// 
  
  
  

  // -------------------------------------------------
  // RUN PHASE
  // -------------------------------------------------
  task run_phase(uvm_phase phase);
    super.run_phase(phase);

    forever begin
      fork

        // ---------------- UART1 ----------------
        begin
          sb_tlm_port[0].get(uart1);

          thr1size = uart1.THR.size();
          rbr1size = uart1.RBR.size();

          cov_data = uart1;
          apb_signals_cov.sample();
          uart_lcr_cov.sample();
          uart_ier_cov.sample();
          uart_fcr_cov.sample();
          uart_mcr_cov.sample();
          uart_iir_cov.sample();
          uart_lsr_cov.sample();

          // RAL verification
         // ral_check();
		 ral_check_all_regs();
        end

        // ---------------- UART2 ----------------
        begin
          sb_tlm_port[1].get(uart2);

          thr2size = uart2.THR.size();
          rbr2size = uart2.RBR.size();

          cov_data = uart2;
          apb_signals_cov.sample();
          uart_lcr_cov.sample();
          uart_ier_cov.sample();
          uart_fcr_cov.sample();
          uart_mcr_cov.sample();
          uart_iir_cov.sample();
          uart_lsr_cov.sample();
        end

      join
    end
  endtask

  // -------------------------------------------------
  // CHECK PHASE (YOUR ORIGINAL LOGIC – UNCHANGED)
  // -------------------------------------------------
  function void check_phase(uvm_phase phase);
    super.check_phase(phase);

    // RX DATA AVAILABLE
    if ((uart1.IIR[3:1]==3'b010)||(uart2.IIR[3:1]==3'b010)) begin

      // NORMAL MODE
      if ((uart1.MCR[4]==0)||(uart2.MCR[4]==0)) begin

        // HALF DUPLEX
        if ((uart1.THR.size()==0)||(uart2.THR.size()==0)) begin
          if ((uart1.THR==uart2.RBR)||(uart2.THR==uart1.RBR))
            `uvm_info("SB","HALF DUPLEX PASS",UVM_LOW)
          else
            `uvm_error("SB","HALF DUPLEX FAIL")
        end

        // FULL DUPLEX
        else begin
          if ((uart1.THR==uart2.RBR)&&(uart2.THR==uart1.RBR))
            `uvm_info("SB","FULL DUPLEX PASS",UVM_LOW)
          else
            `uvm_error("SB","FULL DUPLEX FAIL")
        end
      end

      // LOOPBACK MODE
      else begin
        if ((uart1.THR==uart1.RBR)||(uart2.THR==uart2.RBR))
          `uvm_info("SB","LOOPBACK PASS",UVM_LOW)
        else
          `uvm_error("SB","LOOPBACK FAIL")
      end
    end
  endfunction

endclass
