class lsu_env_cfg extends uvm_object;
  int unsigned addr_space_bytes = 4096;
  int unsigned sb_depth         = 8;

  `uvm_object_utils_begin(lsu_env_cfg)
    `uvm_field_int(addr_space_bytes, UVM_ALL_ON)
    `uvm_field_int(sb_depth, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "lsu_env_cfg");
    super.new(name);
  endfunction
endclass
