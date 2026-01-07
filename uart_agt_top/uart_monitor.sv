/*class uart_monitor extends uvm_monitor;

  `uvm_component_utils(uart_monitor)

  uvm_analysis_port #(uart_xtn) mon_analysis_port;

  virtual uart_if.MON_MP vif;

  uart_xtn th;

  uart_agt_config agt_cfg;

  extern function new(string name = "uart_monitor", uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern function void connect_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);
  extern task collect_data;
endclass : uart_monitor

function uart_monitor::new(string name = "uart_monitor", uvm_component parent);
  super.new(name, parent);
  mon_analysis_port = new("mon_analysis_port", this);
endfunction : new

function void uart_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);
  if (!uvm_config_db#(uart_agt_config)::get(this, "", "uart_agt_config", agt_cfg))
    `uvm_fatal("UART_MONITOR", "GET failed")
  th = uart_xtn::type_id::create("th");
endfunction : build_phase

function void uart_monitor::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  vif = agt_cfg.vif;
endfunction : connect_phase

task uart_monitor::run_phase(uvm_phase phase);

  // forever begin
    collect_data();
  // end
endtask : run_phase


task uart_monitor::collect_data;
 
  mon_analysis_port.write(th);
  // `uvm_info("UART_MONITOR", $sformatf("\n%s", th.sprint), UVM_MEDIUM)
endtask : collect_data
*/

class uart_monitor extends uvm_monitor;

  `uvm_component_utils(uart_monitor)

  // Analysis port → scoreboard
  uvm_analysis_port #(uart_xtn) mon_analysis_port;

  // Virtual interface (monitor modport)
  virtual uart_if.MON_MP vif;

  // Transaction item
  uart_xtn th;

  // Configuration handle
  uart_agt_config agt_cfg;

  // -------------------------
  // Constructor
  // -------------------------
  function new(string name = "uart_monitor", uvm_component parent);
    super.new(name, parent);
    mon_analysis_port = new("mon_analysis_port", this);
  endfunction : new

  // -------------------------
  // Build Phase
  // -------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(uart_agt_config)::get(this, "", "uart_agt_config", agt_cfg))
      `uvm_fatal("UART_MONITOR", "Cannot GET uart_agt_config")

    th = uart_xtn::type_id::create("th");
  endfunction : build_phase

  // -------------------------
  // Connect Phase
  // -------------------------
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    vif = agt_cfg.vif;   // Get interface into monitor
  endfunction : connect_phase

  // -------------------------
  // Run Phase
  // -------------------------
  task run_phase(uvm_phase phase);
    forever begin
      collect_data();
    end
  endtask : run_phase

  // -------------------------------------------------------
  //  COLLECT_DATA — Updated with Screenshot Logic
  // -------------------------------------------------------
 task collect_data;

    // Wait for valid transfer
    @(vif.mon_cb);
    while (vif.mon_cb.Psel != 1) @(vif.mon_cb);
    while (vif.mon_cb.Pready != 1) @(vif.mon_cb);

    // Sample signals
    th.Presetn = vif.mon_cb.Presetn;
    th.Paddr   = vif.mon_cb.Paddr;
    th.Pwrite  = vif.mon_cb.Pwrite;
    th.Pwdata  = vif.mon_cb.Pwdata;
    th.Prdata  = vif.mon_cb.Prdata;
    th.Psel    = vif.mon_cb.Psel;
    th.Penable = vif.mon_cb.Penable;
    th.Pslverr = vif.mon_cb.Pslverr;
    th.IRQ     = vif.mon_cb.IRQ;

    @(vif.mon_cb);

    // -------------------------
    // UPDATE LCR (Line Control Register)
    // PADDR = 0x0C, Write
    // -------------------------
    if (th.Paddr == 32'h0C && th.Pwrite == 1'b1)
        th.LCR = th.Pwdata[7:0];

    // -------------------------
    // UPDATE IER
    // -------------------------
    if (th.Paddr == 32'h04 && th.Pwrite == 1'b1)
        th.IER = th.Pwdata[7:0];

    // -------------------------
    // UPDATE FCR
    // -------------------------
    if (th.Paddr == 32'h08 && th.Pwrite == 1'b1)
        th.FCR = th.Pwdata[7:0];

    // -------------------------
    // UPDATE IIR (READ)
    // -------------------------
    if (th.Paddr == 32'h08 && th.Pwrite == 1'b0) begin
        while (vif.mon_cb.IRQ !== 1) @(vif.mon_cb);
        th.IIR = vif.mon_cb.Prdata;
    end

    // -------------------------
    // UPDATE MCR
    // -------------------------
    if (th.Paddr == 32'h10 && th.Pwrite == 1'b0)   // chnaging read by doing 1'b0
        th.MCR = th.Pwdata[7:0];

    // -------------------------
    // UPDATE LSR (READ)
    // -------------------------
    if (th.Paddr == 32'h14 && th.Pwrite == 1'b0)
        th.LSR = th.Prdata[7:0];

    // -------------------------
    // UPDATE DIV (DLL)
    // -------------------------
    if (th.Paddr == 32'h1C && th.Pwrite == 1'b1) begin
        th.DIV[7:0] = th.Pwdata[7:0];
        th.DL_ACCESS = 1;
    end

    // -------------------------
    // UPDATE DIV (DLM)
    // -------------------------
    if (th.Paddr == 32'h20 && th.Pwrite == 1'b1) begin
        th.DIV[15:8] = th.Pwdata[7:0];
        th.DL_ACCESS = 1;
    end

    // -------------------------
    // UPDATE THR — WRITE
    // -------------------------
    if (th.Paddr == 32'h00 && th.Pwrite == 1'b1) begin
        th.DATA_IN_THR = 1;
        th.THR.push_back(th.Pwdata[7:0]);
    end

    // -------------------------
    // UPDATE RBR — READ
    // -------------------------
    if (th.Paddr == 32'h00 && th.Pwrite == 1'b0) begin
        th.DATA_IN_RBR = 1;
        th.RBR.push_back(th.Prdata[7:0]);
    end

    // PRINT AND SEND
    `uvm_info("UART_MONITOR",
              $sformatf("MONITOR COLLECTED:\n%s", th.sprint()),
              UVM_LOW)

    mon_analysis_port.write(th);

endtask : collect_data

endclass : uart_monitor

