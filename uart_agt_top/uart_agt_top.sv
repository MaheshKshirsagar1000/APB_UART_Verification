class uart_agt_top extends uvm_agent;

  `uvm_component_utils(uart_agt_top)

  uart_env_config env_cfg;

  uart_agent agth[]; // 2 agents

  extern function new(string name = "uart_agt_top", uvm_component parent);
  extern function void build_phase(uvm_phase phase);

endclass : uart_agt_top

function uart_agt_top::new(string name = "uart_agt_top", uvm_component parent);
  super.new(name, parent);
endfunction : new

function void uart_agt_top::build_phase(uvm_phase phase);
  super.build_phase(phase);
  if (!uvm_config_db#(uart_env_config)::get(this, "", "uart_env_config", env_cfg))
    `uvm_fatal("UART_AGT_TOP", "GET failed")

  agth = new[env_cfg.no_of_agents];

  foreach (agth[i]) begin
    uvm_config_db#(uart_agt_config)::set(this, 
                                          $sformatf("agth[%0d]*", i), 
                                          "uart_agt_config",
                                          env_cfg.agt_cfg[i]);
    agth[i] = uart_agent::type_id::create($sformatf("agth[%0d]", i), this);
  end
endfunction : build_phase
