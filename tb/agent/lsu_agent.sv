class lsu_agent extends uvm_component;
  `uvm_component_utils(lsu_agent)

  lsu_sequencer sequencer;
  lsu_driver    driver;
  lsu_monitor   monitor;
  lsu_agent_cfg cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(lsu_agent_cfg)::get(this, "", "cfg", cfg)) begin
      `uvm_fatal(get_type_name(), "lsu_agent_cfg not found")
    end

    monitor = lsu_monitor::type_id::create("monitor", this);
    uvm_config_db#(virtual lsu_if)::set(this, "monitor", "mon_vif", cfg.mon_vif);

    if (cfg.is_active == UVM_ACTIVE) begin
      sequencer = lsu_sequencer::type_id::create("sequencer", this);
      driver    = lsu_driver::type_id::create("driver", this);
      uvm_config_db#(virtual lsu_if)::set(this, "driver", "drv_vif", cfg.drv_vif);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.is_active == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction
endclass
