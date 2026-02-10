class lsu_sequencer extends uvm_sequencer #(lsu_mem_txn);
  `uvm_component_utils(lsu_sequencer)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction
endclass
