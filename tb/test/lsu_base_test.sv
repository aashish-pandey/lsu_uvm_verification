class lsu_base_test extends uvm_test;
  `uvm_component_utils(lsu_base_test)

  lsu_env      env;
  lsu_agent_cfg agent_cfg;
  lsu_env_cfg   env_cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    virtual lsu_if vif;

    super.build_phase(phase);

    if (!uvm_config_db#(virtual lsu_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal(get_type_name(), "virtual interface 'vif' not found")
    end

    agent_cfg = lsu_agent_cfg::type_id::create("agent_cfg");
    agent_cfg.drv_vif = vif;
    agent_cfg.mon_vif = vif;
    agent_cfg.is_active = UVM_ACTIVE;

    env_cfg = lsu_env_cfg::type_id::create("env_cfg");
    void'($value$plusargs("SB_DEPTH=%0d", env_cfg.sb_depth));

    uvm_config_db#(lsu_agent_cfg)::set(this, "env", "agent_cfg", agent_cfg);
    uvm_config_db#(lsu_env_cfg)::set(this, "env", "env_cfg", env_cfg);

    env = lsu_env::type_id::create("env", this);
  endfunction
endclass
