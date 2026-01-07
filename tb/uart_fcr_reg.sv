//============================================================
// UART FCR (FIFO Control Register)
// Controls FIFO enable, clear, and trigger levels
//============================================================

class uart_fcr_reg extends uvm_reg;

  rand uvm_reg_field fifo_en;     // [0] FIFO enable
  rand uvm_reg_field rx_fifo_clr; // [1] Clear RX FIFO
  rand uvm_reg_field tx_fifo_clr; // [2] Clear TX FIFO
  rand uvm_reg_field dma_mode;    // [3] DMA mode
  rand uvm_reg_field trig_level;  // [7:6] RX trigger level
       uvm_reg_field reserved;    // [5:4]

  `uvm_object_utils(uart_fcr_reg)

  function new(string name = "uart_fcr_reg");
    super.new(name, 8, UVM_NO_COVERAGE);
  endfunction

  virtual function void build();

    fifo_en = uvm_reg_field::type_id::create("fifo_en");
    fifo_en.configure(this, 1, 0, "WO", 0, 0, 1, 0, 1);

    rx_fifo_clr = uvm_reg_field::type_id::create("rx_fifo_clr");
    rx_fifo_clr.configure(this, 1, 1, "WO", 0, 0, 1, 0, 1);

    tx_fifo_clr = uvm_reg_field::type_id::create("tx_fifo_clr");
    tx_fifo_clr.configure(this, 1, 2, "WO", 0, 0, 1, 0, 1);

    dma_mode = uvm_reg_field::type_id::create("dma_mode");
    dma_mode.configure(this, 1, 3, "WO", 0, 0, 1, 0, 1);

    reserved = uvm_reg_field::type_id::create("reserved");
    reserved.configure(this, 2, 4, "WO", 0, 0, 1, 0, 0);

    trig_level = uvm_reg_field::type_id::create("trig_level");
    trig_level.configure(this, 2, 6, "WO", 0, 2'b11, 1, 0, 1);

  endfunction

endclass
