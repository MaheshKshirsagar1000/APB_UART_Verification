class v_sequence extends uvm_sequence #(uart_xtn);

  `uvm_object_utils(v_sequence)

  v_sequencer vseqrh;

  extern function new(string name = "v_sequence");
  extern task body;
endclass : v_sequence

function v_sequence::new(string name = "v_sequence");
  super.new(name);
endfunction : new

task v_sequence::body;
  if (!$cast(vseqrh, m_sequencer)) `uvm_fatal("V_SEQUENCE", "CAST failed")
endtask : body

//===========================================================
// uart_vseqs.sv
// All UART virtual sequences (matching your v_sequence base)
//===========================================================

`timescale 1ns/1ps


// ---------------------------------------------------------
// 1) FULL DUPLEX VSEQ (already correct) 
// ---------------------------------------------------------
class full_duplex_v_seq extends v_sequence;

  `uvm_object_utils(full_duplex_v_seq)

  full_duplex_seq1 seq1h;
  full_duplex_seq2 seq2h;

  function new(string name="full_duplex_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;  

    seq1h = full_duplex_seq1::type_id::create("seq1h");
    seq2h = full_duplex_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass




// ---------------------------------------------------------
// 2) HALF DUPLEX VSEQ
// ---------------------------------------------------------
class half_duplex_v_seq extends v_sequence;

  `uvm_object_utils(half_duplex_v_seq)

  half_duplex_seq1 seq1h;
  half_duplex_seq2 seq2h;

  function new(string name="half_duplex_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;

    seq1h = half_duplex_seq1::type_id::create("seq1h");
    seq2h = half_duplex_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass




// ---------------------------------------------------------
// 3) LOOPBACK VSEQ
// ---------------------------------------------------------
class loopback_v_seq extends v_sequence;

  `uvm_object_utils(loopback_v_seq)

  loopback_seq1 seq1h;
  loopback_seq2 seq2h;

  function new(string name="loopback_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;

    seq1h = loopback_seq1::type_id::create("seq1h");
    seq2h = loopback_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass




// ---------------------------------------------------------
// 4) PARITY VSEQ
// ---------------------------------------------------------
class parity_v_seq extends v_sequence;

  `uvm_object_utils(parity_v_seq)

  parity_seq1 seq1h;
  parity_seq2 seq2h;

  function new(string name="parity_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;

    seq1h = parity_seq1::type_id::create("seq1h");
    seq2h = parity_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass




// ---------------------------------------------------------
// 5) BREAK ERROR VSEQ
// ---------------------------------------------------------
class break_error_v_seq extends v_sequence;

  `uvm_object_utils(break_error_v_seq)

  break_error_seq1 seq1h;
  break_error_seq2 seq2h;

  function new(string name="break_error_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;

    seq1h = break_error_seq1::type_id::create("seq1h");
    seq2h = break_error_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass




// ---------------------------------------------------------
// 6) OVERRUN ERROR VSEQ
// ---------------------------------------------------------
class overrun_error_v_seq extends v_sequence;

  `uvm_object_utils(overrun_error_v_seq)

  overrun_error_seq1 seq1h;
  overrun_error_seq2 seq2h;

  function new(string name="overrun_error_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;

    seq1h = overrun_error_seq1::type_id::create("seq1h");
    seq2h = overrun_error_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass




// ---------------------------------------------------------
// 7) FRAMING ERROR VSEQ
// ---------------------------------------------------------
class framing_error_v_seq extends v_sequence;

  `uvm_object_utils(framing_error_v_seq)

  framing_error_seq1 seq1h;
  framing_error_seq2 seq2h;

  function new(string name="framing_error_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;

    seq1h = framing_error_seq1::type_id::create("seq1h");
    seq2h = framing_error_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass




// ---------------------------------------------------------
// 8) THR EMPTY VSEQ
// ---------------------------------------------------------
class thr_empty_v_seq extends v_sequence;

  `uvm_object_utils(thr_empty_v_seq)

  thr_empty_seq1 seq1h;
  thr_empty_seq2 seq2h;

  function new(string name="thr_empty_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;

    seq1h = thr_empty_seq1::type_id::create("seq1h");
    seq2h = thr_empty_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass




// ---------------------------------------------------------
// 9) TIMEOUT ERROR VSEQ
// ---------------------------------------------------------
class timeout_error_v_seq extends v_sequence;

  `uvm_object_utils(timeout_error_v_seq)

  timeout_error_seq1 seq1h;
  timeout_error_seq2 seq2h;

  function new(string name="timeout_error_v_seq");
    super.new(name);
  endfunction

  task body;
    super.body;

    seq1h = timeout_error_seq1::type_id::create("seq1h");
    seq2h = timeout_error_seq2::type_id::create("seq2h");

    fork
      seq1h.start(vseqrh.seqrh[0]);
      seq2h.start(vseqrh.seqrh[1]);
    join
  endtask
endclass


//===========================================================
// END OF FILE
//===========================================================


