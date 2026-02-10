class lsu_full_buffer_test extends lsu_base_test;
  `uvm_component_utils(lsu_full_buffer_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    lsu_full_buffer_seq seq;

    phase.raise_objection(this);
    seq = lsu_full_buffer_seq::type_id::create("seq");
    seq.sb_depth = env_cfg.sb_depth;
    seq.start(env.agent.sequencer);
    #400;
    phase.drop_objection(this);
  endtask
endclass
