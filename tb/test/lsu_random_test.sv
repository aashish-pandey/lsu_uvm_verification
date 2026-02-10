class lsu_random_test extends lsu_base_test;
  `uvm_component_utils(lsu_random_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    lsu_base_seq seq;

    phase.raise_objection(this);
    seq = lsu_base_seq::type_id::create("seq");
    if (!seq.randomize()) begin
      `uvm_fatal(get_type_name(), "Could not randomize lsu_base_seq")
    end
    seq.start(env.agent.sequencer);
    #200;
    phase.drop_objection(this);
  endtask
endclass
