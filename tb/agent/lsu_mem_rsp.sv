class lsu_mem_rsp extends uvm_object;
  lsu_mem_txn::lsu_op_e op;
  bit [15:0]            id;
  bit [31:0]            data;
  bit                   err;

  `uvm_object_utils_begin(lsu_mem_rsp)
    `uvm_field_enum(lsu_mem_txn::lsu_op_e, op, UVM_ALL_ON)
    `uvm_field_int(id, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_int(err, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "lsu_mem_rsp");
    super.new(name);
  endfunction
endclass
