/*





//---------------------------------------------------------
// Base UART sequence
//---------------------------------------------------------
class uart_sequence extends uvm_sequence #(uart_xtn);

  `uvm_object_utils(uart_sequence)

  function new(string name = "uart_sequence");
    super.new(name);
  endfunction

endclass : uart_sequence



//---------------------------------------------------------
// Full Duplex Sequence 1
// Uses baud divisor = 27
//---------------------------------------------------------
class full_duplex_seq1 extends uart_sequence;

  `uvm_object_utils(full_duplex_seq1)

  function new(string name = "full_duplex_seq1");
    super.new(name);
  endfunction

  task body;

    // Create a transaction object
    req = uart_xtn::type_id::create("req");

    // ----------------------------------------------------
    // STEP 1: Set DIVISOR MSB (DLM)
    // Paddr = 0x20 → Divisor Latch MSB
    // Pwdata = 0 → Upper byte of baud rate divisor
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h20;   // DLM
      Pwrite == 1'b1;     // Write operation
      Pwdata == 32'h0;    // MSB of divisor
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 2: Set DIVISOR LSB (DLL)
    // Paddr = 0x1C → Divisor Latch LSB
    // Pwdata = 27 → Lower byte of baud rate divisor
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h1c;   // DLL
      Pwrite == 1'b1;
      Pwdata == 32'd27;   // LSB of divisor
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 3: Configure LCR (Line Control Register)
    // Paddr = 0x0C
    // Pwdata = 0x03 → 8-bit data, 1 stop bit, no parity
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h0c;   // LCR
      Pwrite == 1'b1;
      Pwdata == 32'h03;   // 8N1 format
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 4: Configure FCR (FIFO Control Register)
    // Paddr = 0x08
    // Pwdata = 6 → Enable FIFO, clear TX & RX FIFO
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h08;   // FCR
      Pwrite == 1'b1;
      Pwdata == 32'h6;
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 5: Enable Interrupts (IER)
    // Paddr = 0x04
    // Pwdata = 0x05 → Enable RX interrupt & line status
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h04;   // IER
      Pwrite == 1'b1;
      Pwdata == 32'h05;
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 6: Write data to THR (Transmit Holding Register)
    // Paddr = 0x00
    // Pwdata = random byte [1:255]
    // This data is transmitted on TXD pin
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h00;   // THR
      Pwrite == 1'b1;
      Pwdata inside {[1:255]};
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 7: Read IIR (Interrupt Identification Register)
    // Paddr = 0x08
    // Used to know which interrupt occurred
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h08;   // IIR
      Pwrite == 1'b0;     // Read
      Pwdata == 32'h0;
    });
    finish_item(req);

    // Get response from driver (IRQ-based response)
    get_response(req);

    // ----------------------------------------------------
    // STEP 8: If RX interrupt occurred (IIR = 4)
    // Read RBR (Receiver Buffer Register)
    // ----------------------------------------------------
    if (req.IIR[3:0] == 4'h4) begin
      start_item(req);
      assert(req.randomize with {
        Paddr  == 32'h00; // RBR
        Pwrite == 1'b0;
        Pwdata == 32'h0;
      });
      finish_item(req);
    end

    // ----------------------------------------------------
    // STEP 9: If THR empty interrupt occurred (IIR = 6)
    // Read LSR (Line Status Register)
    // ----------------------------------------------------
    if (req.IIR[3:0] == 4'h6) begin
      start_item(req);
      assert(req.randomize with {
        Paddr  == 32'h14; // LSR
        Pwrite == 1'b0;
        Pwdata == 32'h0;
      });
      finish_item(req);
    end

  endtask

endclass : full_duplex_seq1




//---------------------------------------------------------
// Full Duplex Sequence 2
// Difference from Sequence 1:
// → Baud rate divisor LSB = 54 (slower baud rate)
//---------------------------------------------------------
class full_duplex_seq2 extends uart_sequence;

  `uvm_object_utils(full_duplex_seq2)

  function new(string name = "full_duplex_seq2");
    super.new(name);
  endfunction

  task body;

    // Create a UART transaction
    req = uart_xtn::type_id::create("req");

    // ----------------------------------------------------
    // STEP 1: Set DIVISOR MSB (DLM)
    // Address 0x20 → Divisor Latch MSB
    // Pwdata = 0 → Upper byte of baud rate divisor
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h20;   // DLM
      Pwrite == 1'b1;     // Write
      Pwdata == 32'h0;    // MSB of divisor
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 2: Set DIVISOR LSB (DLL)
    // Address 0x1C → Divisor Latch LSB
    // Pwdata = 54 → Slower baud rate than sequence 1
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h1c;   // DLL
      Pwrite == 1'b1;
      Pwdata == 32'd54;   // LSB of divisor
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 3: Configure LCR (Line Control Register)
    // Address 0x0C
    // Pwdata = 0x03 → 8-bit data, 1 stop bit, no parity
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h0c;   // LCR
      Pwrite == 1'b1;
      Pwdata == 32'h03;   // 8N1 configuration
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 4: Configure FCR (FIFO Control Register)
    // Address 0x08
    // Pwdata = 6 → Enable FIFO + clear RX/TX FIFO
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h08;   // FCR
      Pwrite == 1'b1;
      Pwdata == 32'h6;
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 5: Enable Interrupts using IER
    // Address 0x04
    // Pwdata = 0x05
    // → Enable RX Data Available interrupt
    // → Enable Line Status interrupt
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h04;   // IER
      Pwrite == 1'b1;
      Pwdata == 32'h05;
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 6: Write data into THR
    // Address 0x00 → Transmit Holding Register
    // Pwdata = random byte [1:255]
    // Data goes out on TXD pin
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h00;   // THR
      Pwrite == 1'b1;
      Pwdata inside {[1:255]};
    });
    finish_item(req);

    // ----------------------------------------------------
    // STEP 7: Read IIR (Interrupt Identification Register)
    // Address 0x08 (read)
    // Used to know which interrupt occurred
    // ----------------------------------------------------
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h08;   // IIR
      Pwrite == 1'b0;     // Read
      Pwdata == 32'h0;
    });
    finish_item(req);

    // Driver sends back response after IRQ handling
    get_response(req);

    // ----------------------------------------------------
    // STEP 8: If RX interrupt occurred
    // IIR[3:0] == 4 → RX Data Available
    // Read RBR to get received data
    // ----------------------------------------------------
    if (req.IIR[3:0] == 4'h4) begin
      start_item(req);
      assert(req.randomize with {
        Paddr  == 32'h00; // RBR
        Pwrite == 1'b0;
        Pwdata == 32'h0;
      });
      finish_item(req);
    end

    // ----------------------------------------------------
    // STEP 9: If THR Empty interrupt occurred
    // IIR[3:0] == 6 → THR Empty
    // Read LSR to check line status
    // ----------------------------------------------------
    if (req.IIR[3:0] == 4'h6) begin
      start_item(req);
      assert(req.randomize with {
        Paddr  == 32'h14; // LSR
        Pwrite == 1'b0;
        Pwdata == 32'h0;
      });
      finish_item(req);
    end

  endtask

endclass : full_duplex_seq2












*/





// uart_sequences.sv
// All UART test sequences (Sequence1 + Sequence2 for each testcase) in one file.
// Values and test steps taken from the user's uploaded testcase sheet. :contentReference[oaicite:1]{index=1}
// NOTE: Assumes uart_xtn transaction has fields: Paddr, Pwrite, Pwdata, IIR, etc.
//       Add `import` or include statements as required by your environment.

`timescale 1ns/1ps

//---------------------------------------------------------
// Base sequence (already in your codebase; repeated here for completeness)
//---------------------------------------------------------
class uart_sequence extends uvm_sequence #(uart_xtn);
  `uvm_object_utils(uart_sequence)
  function new(string name = "uart_sequence");
    super.new(name);
  endfunction
endclass : uart_sequence

//---------------------------------------------------------
// Helper macro: start/finish used directly in each sequence
//---------------------------------------------------------
// (we keep explicit start_item/finish_item in each sequence for clarity)

// uart_sequences_all.sv
// All UART sequences (Sequence1 + Sequence2 for each testcase)
// Each sequence uses the start_item / randomize / finish_item pattern
// and contains comments explaining what & why.
// Assumes uart_xtn transaction with fields: Paddr,Pwrite,Pwdata,IIR.
//===========================================================

`timescale 1ns/1ps

//---------------------------------------------------------
// 1) Full Duplex - Sequence 1 & Sequence 2
//---------------------------------------------------------
class full_duplex_seq1 extends uart_sequence;
  `uvm_object_utils(full_duplex_seq1)
  function new(string name = "full_duplex_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req;
    req = uart_xtn::type_id::create("req");

    // STEP 1: DLM = 0 (MSB of divisor)
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h20; Pwrite == 1'b1; Pwdata == 32'h0;
    });
    finish_item(req);

    // STEP 2: DLL = 27 (LSB -> faster baud in seq1 per sheet)
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h1c; Pwrite == 1'b1; Pwdata == 32'd27;              //////////////////               ////////////////////
    });
    finish_item(req);

    // STEP 3: LCR = 8N1
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h0c; Pwrite == 1'b1; Pwdata == 32'h03;
    });
    finish_item(req);

    // STEP 4: FCR enable + clear FIFOs (6)
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h08; Pwrite == 1'b1; Pwdata == 32'h6;
    });
    finish_item(req);

    // STEP 5: IER = 0x01 (enable RX interrupt per sheet)
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h04; Pwrite == 1'b1; Pwdata == 32'h01;
    });
    finish_item(req);

    // STEP 6: THR write (random data)
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h00; Pwrite == 1'b1; Pwdata inside {[1:255]};
    });
    finish_item(req);

    // STEP 7: Read IIR (to know which interrupt occurred)
    start_item(req);
    assert(req.randomize with {
      Paddr  == 32'h08; Pwrite == 1'b0; Pwdata == 32'h0;
    });
    finish_item(req);

    get_response(req);

    // If RX data available (IIR==4) -> read RBR
    if (req.IIR[3:0] == 4'h4) begin
      start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1'b0; Pwdata==32'h0; }); finish_item(req);
    end

    // If THR empty (IIR==6) -> read LSR
    if (req.IIR[3:0] == 4'h6) begin
      start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==1'b0; Pwdata==32'h0; }); finish_item(req);
    end
  endtask
endclass : full_duplex_seq1


class full_duplex_seq2 extends uart_sequence;
  `uvm_object_utils(full_duplex_seq2)
  function new(string name = "full_duplex_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req;
    req = uart_xtn::type_id::create("req");

    // STEP 1: DLM = 0
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1'b1; Pwdata==32'h0; }); finish_item(req);

    // STEP 2: DLL = 54 (slower baud)
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1'b1; Pwdata==32'd54; }); finish_item(req);            ////////////          /////////////////

    // STEP 3: LCR = 8N1
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1'b1; Pwdata==32'h03; }); finish_item(req);

    // STEP 4: FCR = 6
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1'b1; Pwdata==32'h6; }); finish_item(req);

    // STEP 5: IER = 0x05 (enable RX data and line-status per sheet)
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1'b1; Pwdata==32'h05; }); finish_item(req);

    // STEP 6: Write random THR
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1'b1; Pwdata inside {[1:255]}; }); finish_item(req);

    // STEP 7: Read IIR
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1'b0; Pwdata==32'h0; }); finish_item(req);

    get_response(req);

    // STEP 8: If RX data available, read RBR
    if (req.IIR[3:0] == 4'h4) begin
      start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1'b0; Pwdata==32'h0; }); finish_item(req);
    end
$display("ABCD %p",req.IIR);
    // STEP 9: If THR empty, read LSR
    if (req.IIR[3:0] == 4'h6) begin
      start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==1'b0; Pwdata==32'h0; }); finish_item(req);
    end
  endtask
endclass : full_duplex_seq2


//---------------------------------------------------------
// 2) Half Duplex - Sequence 1 & 2
//---------------------------------------------------------
class half_duplex_seq1 extends uart_sequence;
  `uvm_object_utils(half_duplex_seq1)
  function new(string name="half_duplex_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // Setup baud: DLM=0 DLL=54
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd27; }); finish_item(req);

    // LCR 8N1
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'h03; }); finish_item(req);

    // FCR enable
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'h6; }); finish_item(req);

    // IER enable RX + line status
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'h01; }); finish_item(req);

    // In half-duplex mode this sequence transmits
     start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);

    // optional IIR read (sheet shows sometimes '-')
   /* start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end*/
  endtask
endclass : half_duplex_seq1


class half_duplex_seq2 extends uart_sequence;
  `uvm_object_utils(half_duplex_seq2)
  function new(string name="half_duplex_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=27 (other speed)
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd54; }); finish_item(req);

    // LCR, FCR, IER same as seq1
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'h03; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'h6; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'h01; }); finish_item(req);

    // Transmit
   // start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);

    // read IIR & handle interrupts if any
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
  endtask
endclass : half_duplex_seq2


//---------------------------------------------------------
// 3) Loopback - Sequence 1 & 2
//   - enable internal loopback via MCR (bit 4) and test
//---------------------------------------------------------
class loopback_seq1 extends uart_sequence;
  `uvm_object_utils(loopback_seq1)
  function new(string name="loopback_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=54
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd54; }); finish_item(req);

    // LCR = 8N1
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'h03; }); finish_item(req);

    // FCR = enable FIFO
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'h6; }); finish_item(req);

    // IER = enable RX
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'h01; }); finish_item(req);

    // Enable internal loopback via MCR (example: bit4 = loopback, use address 0x10 for MCR if DUT maps it; many UARTs map MCR at 0x10)
    // Here we use Paddr==0x10 and Pwdata==8'h10 to enable loopback per your environment convention.
    start_item(req); assert(req.randomize with { Paddr==32'h10; Pwrite==1; Pwdata==32'h10; }); finish_item(req);

    // Write THR and expect to read same data from RBR
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);

    // Read IIR and then possibly RBR
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin
      start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    end
  endtask
endclass : loopback_seq1


class loopback_seq2 extends uart_sequence;
  `uvm_object_utils(loopback_seq2)
  function new(string name="loopback_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=27 (other speed)
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd27; }); finish_item(req);

    // LCR, FCR, IER (same logic)
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'h03; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'h6; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'h01; }); finish_item(req);

    // Enable loopback
    start_item(req); assert(req.randomize with { Paddr==32'h10; Pwrite==1; Pwdata==32'h10; }); finish_item(req);

    // THR write
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);

    // IIR & RBR read if RX interrupt
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
  endtask
endclass : loopback_seq2


//---------------------------------------------------------
// 4) Parity Test - Sequence 1 & 2
//   - We'll use even parity configuration per your confirmation.
//   - LCR bits set according to sheet when provided.
//---------------------------------------------------------
class parity_seq1 extends uart_sequence;
  `uvm_object_utils(parity_seq1)
  function new(string name="parity_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=54
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd27; }); finish_item(req);

    // LCR set to parity enabled configuration from sheet (example: 8'b00001011)
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata == 32'b00001011; }); finish_item(req);

    // FCR per sheet
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata == 32'b00000110; }); finish_item(req);

    // IER per sheet (enable interrupts)
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata == 32'b00000101; }); finish_item(req);

    // Transmit data (sequence expects receiver to check parity)
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);

    // Read IIR and read RBR/LSR as indicated
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
  endtask
endclass : parity_seq1


class parity_seq2 extends uart_sequence;
  `uvm_object_utils(parity_seq2)
  function new(string name="parity_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=27 (other speed)
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd54; }); finish_item(req);

    // LCR parity config from sheet (example: 8'b00011111)
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata == 32'b00011111; }); finish_item(req);

    // FCR and IER from sheet
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata == 32'b00000110; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata == 32'b00000101; }); finish_item(req);

    // Transmit & read back
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
  endtask
endclass : parity_seq2


//---------------------------------------------------------
// 5) Break Error Test - Sequence 1 & 2
//   - Uses sheet values (DLM/DLL, LCR) that trigger break
//---------------------------------------------------------
class break_error_seq1 extends uart_sequence;
  `uvm_object_utils(break_error_seq1)
  function new(string name="break_error_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // Per sheet: DLM=1, DLL=0x46 to set baud causing break conditions in DUT
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h1; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'h46; }); finish_item(req);

    // LCR pattern from sheet that helps test break detection (e.g. 8'b01000011)
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b01000011; }); finish_item(req);

    // FCR and IER
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'h6; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==8'b00000101; }); finish_item(req);

    // Transmit data which should cause break detection on receiver
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);

    // Read IIR & RBR/LSR
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
  endtask
endclass : break_error_seq1


class break_error_seq2 extends uart_sequence;
  `uvm_object_utils(break_error_seq2)
  function new(string name="break_error_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // Per sheet: DLM=2, DLL=0x8c (other divisor)
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h2; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'h8c; }); finish_item(req);

    // LCR same as seq1
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b01000011; }); finish_item(req);

    // FCR and IER
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'h6; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==8'b00000101; }); finish_item(req);

    // Transmit
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==32'h0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==32'h0; }); finish_item(req); end
  endtask
endclass : break_error_seq2


//---------------------------------------------------------
// 6) Overrun Error - Sequence 1 & 2
//   - Use repeat(17) to overflow FIFO per sheet
//---------------------------------------------------------
class overrun_error_seq1 extends uart_sequence;
  `uvm_object_utils(overrun_error_seq1)
  function new(string name="overrun_error_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=54
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd54; }); finish_item(req);

    // LCR=8'b00000011, FCR=8'b11000110, IER=8'b00000100 per sheet
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b00000011; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'b11000110; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'b00000100; }); finish_item(req);

    // Repeat many THR writes to overflow RX FIFO
    repeat (17) begin
      start_item(req);
      assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; });
      finish_item(req);
    end

    // Read IIR & handle interrupts
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==0; }); finish_item(req); end
  endtask
endclass : overrun_error_seq1


class overrun_error_seq2 extends uart_sequence;
  `uvm_object_utils(overrun_error_seq2)
  function new(string name="overrun_error_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=27
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd27; }); finish_item(req);

    // LCR, FCR, IER as sheet
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b00000011; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'b11000110; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'b00000100; }); finish_item(req);

    repeat (17) begin
      start_item(req);
      assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; });
      finish_item(req);
    end

    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==0; }); finish_item(req); end
  endtask
endclass : overrun_error_seq2


//---------------------------------------------------------
// 7) Framing Error - Sequence 1 & 2
//---------------------------------------------------------
class framing_error_seq1 extends uart_sequence;
  `uvm_object_utils(framing_error_seq1)
  function new(string name="framing_error_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // Per sheet: DLM=1, DLL=0x46 and LCR that will enable framing test condition
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h1; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'h46; }); finish_item(req);

    // LCR per sheet (01000011) which triggers framing scenario in DUT test setup
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b01000011; }); finish_item(req);

    // FCR, IER
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'h6; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'b00000100; }); finish_item(req);

    // Transmit and then read IIR -> RBR/LSR
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==0; }); finish_item(req); end
  endtask
endclass : framing_error_seq1


class framing_error_seq2 extends uart_sequence;
  `uvm_object_utils(framing_error_seq2)
  function new(string name="framing_error_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // Per sheet: DLM=2, DLL=0x8c and LCR maybe cleared to induce framing in receiver
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h2; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'h8c; }); finish_item(req);

    // LCR per sheet (00000000) for this scenario
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b00000000; }); finish_item(req);

    // FCR/IER
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'h6; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'b00000100; }); finish_item(req);

    // Transmit & check IIR
    start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==0; }); finish_item(req); end
  endtask
endclass : framing_error_seq2


//---------------------------------------------------------
// 8) THR Empty Test - Sequence 1 & 2
//---------------------------------------------------------
class thr_empty_seq1 extends uart_sequence;
  `uvm_object_utils(thr_empty_seq1)
  function new(string name="thr_empty_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=54
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd54; }); finish_item(req);

    // LCR = 8'b00000011, FCR = 11000110, IER = 00000010 (THR empty interrupt enabled)
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b00000011; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'b11000110; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'b00000010; }); finish_item(req);

    // Read IIR and if THR empty, read LSR
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==0; }); finish_item(req); end
  endtask
endclass : thr_empty_seq1


class thr_empty_seq2 extends uart_sequence;
  `uvm_object_utils(thr_empty_seq2)
  function new(string name="thr_empty_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=27
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd27; }); finish_item(req);

    // LCR/FCR/IER as sheet
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b00000011; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'b11000110; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'b00000010; }); finish_item(req);

    // Read IIR & LSR on THR empty
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==0; }); finish_item(req); end
  endtask
endclass : thr_empty_seq2


//---------------------------------------------------------
// 9) Timeout Error - Sequence 1 & 2
//   - Use repeat(17) to generate conditions; IER=0 to rely on timeout
//---------------------------------------------------------
class timeout_error_seq1 extends uart_sequence;
  `uvm_object_utils(timeout_error_seq1)
  function new(string name="timeout_error_seq1"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=54
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd54; }); finish_item(req);

    // LCR, FCR per sheet (LCR=00001011, FCR=10000110)
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b00001011; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'b10000110; }); finish_item(req);

    // IER = 0x00 (no interrupt, expect timeout behavior)
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'b00000000; }); finish_item(req);

    // repeat transmissions to setup timeout scenario (sheet uses repeat 17)
    repeat (17) begin
      start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);
    end

    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==0; }); finish_item(req); end
  endtask
endclass : timeout_error_seq1


class timeout_error_seq2 extends uart_sequence;
  `uvm_object_utils(timeout_error_seq2)
  function new(string name="timeout_error_seq2"); super.new(name); endfunction

  task body;
    uart_xtn req = uart_xtn::type_id::create("req");

    // DLM=0 DLL=27
    start_item(req); assert(req.randomize with { Paddr==32'h20; Pwrite==1; Pwdata==32'h0; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h1c; Pwrite==1; Pwdata==32'd27; }); finish_item(req);

    // LCR per sheet, FCR = 11000110, IER = 0x00
    start_item(req); assert(req.randomize with { Paddr==32'h0c; Pwrite==1; Pwdata==32'b00001011; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==1; Pwdata==32'b11000110; }); finish_item(req);
    start_item(req); assert(req.randomize with { Paddr==32'h04; Pwrite==1; Pwdata==32'b00000000; }); finish_item(req);

    repeat (17) begin
      start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==1; Pwdata inside {[1:255]}; }); finish_item(req);
    end

    start_item(req); assert(req.randomize with { Paddr==32'h08; Pwrite==0; Pwdata==0; }); finish_item(req);
    get_response(req);
    if (req.IIR[3:0] == 4'h4) begin start_item(req); assert(req.randomize with { Paddr==32'h00; Pwrite==0; Pwdata==0; }); finish_item(req); end
    if (req.IIR[3:0] == 4'h6) begin start_item(req); assert(req.randomize with { Paddr==32'h14; Pwrite==0; Pwdata==0; }); finish_item(req); end
  endtask
endclass : timeout_error_seq2

//===========================================================
// END OF FILE
//===========================================================
