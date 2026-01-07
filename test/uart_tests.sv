//===========================================================
// uart_tests.sv
// Contains all test classes. Each test starts a virtual seq.
//===========================================================




// ---------------------------------------------------------
// 1) FULL DUPLEX TEST
// ---------------------------------------------------------
class full_duplex_test extends uart_test_lib;
  `uvm_component_utils(full_duplex_test)

  full_duplex_v_seq vseqh;

  function new(string name="full_duplex_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = full_duplex_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);   // USE VIRTUAL SEQUENCER
    phase.drop_objection(this);
  endtask
endclass : full_duplex_test



// ---------------------------------------------------------
// 2) HALF DUPLEX TEST
// ---------------------------------------------------------
class half_duplex_test extends uart_test_lib;
  `uvm_component_utils(half_duplex_test)

  half_duplex_v_seq vseqh;

  function new(string name="half_duplex_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = half_duplex_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);
    phase.drop_objection(this);
  endtask
endclass : half_duplex_test



// ---------------------------------------------------------
// 3) LOOPBACK TEST
// ---------------------------------------------------------
class loopback_test extends uart_test_lib;
  `uvm_component_utils(loopback_test)

  loopback_v_seq vseqh;

  function new(string name="loopback_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = loopback_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);
    phase.drop_objection(this);
  endtask
endclass : loopback_test



// ---------------------------------------------------------
// 4) PARITY TEST
// ---------------------------------------------------------
class parity_test extends uart_test_lib;
  `uvm_component_utils(parity_test)

  parity_v_seq vseqh;

  function new(string name="parity_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = parity_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);
    phase.drop_objection(this);
  endtask
endclass : parity_test



// ---------------------------------------------------------
// 5) BREAK ERROR TEST
// ---------------------------------------------------------
class break_error_test extends uart_test_lib;
  `uvm_component_utils(break_error_test)

  break_error_v_seq vseqh;

  function new(string name="break_error_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = break_error_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);
    phase.drop_objection(this);
  endtask
endclass : break_error_test



// ---------------------------------------------------------
// 6) OVERRUN ERROR TEST
// ---------------------------------------------------------
class overrun_error_test extends uart_test_lib;
  `uvm_component_utils(overrun_error_test)

  overrun_error_v_seq vseqh;

  function new(string name="overrun_error_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = overrun_error_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);
    phase.drop_objection(this);
  endtask
endclass : overrun_error_test



// ---------------------------------------------------------
// 7) FRAMING ERROR TEST
// ---------------------------------------------------------
class framing_error_test extends uart_test_lib;
  `uvm_component_utils(framing_error_test)

  framing_error_v_seq vseqh;

  function new(string name="framing_error_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = framing_error_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);
    phase.drop_objection(this);
  endtask
endclass : framing_error_test



// ---------------------------------------------------------
// 8) THR EMPTY TEST
// ---------------------------------------------------------
class thr_empty_test extends uart_test_lib;
  `uvm_component_utils(thr_empty_test)

  thr_empty_v_seq vseqh;

  function new(string name="thr_empty_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = thr_empty_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);
    phase.drop_objection(this);
  endtask
endclass : thr_empty_test



// ---------------------------------------------------------//time_out_error_test
// 9) TIMEOUT ERROR TEST
// ---------------------------------------------------------
class time_out_error_test extends uart_test_lib;
  `uvm_component_utils(time_out_error_test)

  timeout_error_v_seq vseqh;

  function new(string name="time_out_error_test", uvm_component parent=null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    vseqh = timeout_error_v_seq::type_id::create("vseqh");
    vseqh.start(envh.vseqrh);
    phase.drop_objection(this);
  endtask
endclass  


//===========================================================
// END OF FILE
//===========================================================
