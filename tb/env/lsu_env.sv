class lsu_env extends uvm_env;
  `uvm_component_utils(lsu_env)

  lsu_agent      agent;
  lsu_scoreboard sb;
  lsu_agent_cfg  agent_cfg;
  lsu_env_cfg    env_cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if (!uvm_config_db#(lsu_agent_cfg)::get(this, "", "agent_cfg", agent_cfg)) begin
      `uvm_fatal(get_type_name(), "agent_cfg not found")
    end
    if (!uvm_config_db#(lsu_env_cfg)::get(this, "", "env_cfg", env_cfg)) begin
      env_cfg = lsu_env_cfg::type_id::create("env_cfg_default");
    end

    agent = lsu_agent::type_id::create("agent", this);
    sb    = lsu_scoreboard::type_id::create("sb", this);

    uvm_config_db#(lsu_agent_cfg)::set(this, "agent", "cfg", agent_cfg);
    uvm_config_db#(lsu_env_cfg)::set(this, "sb", "env_cfg", env_cfg);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agent.monitor.req_ap.connect(sb.req_imp);
    agent.monitor.rsp_ap.connect(sb.rsp_imp);
  endfunction
endclass
