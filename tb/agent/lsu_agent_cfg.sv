class lsu_agent_cfg extends uvm_object;
  virtual lsu_if drv_vif;
  virtual lsu_if mon_vif;
  uvm_active_passive_enum is_active = UVM_ACTIVE;

  `uvm_object_utils_begin(lsu_agent_cfg)
    `uvm_field_enum(uvm_active_passive_enum, is_active, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "lsu_agent_cfg");
    super.new(name);
  endfunction
endclass
