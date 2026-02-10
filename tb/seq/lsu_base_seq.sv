class lsu_base_seq extends uvm_sequence #(lsu_mem_txn);
  `uvm_object_utils(lsu_base_seq)

  rand int unsigned num_ops;
  int unsigned next_id;

  constraint c_num_ops { num_ops inside {[150:300]}; }

  function new(string name = "lsu_base_seq");
    super.new(name);
    next_id = 0;
  endfunction

  virtual task body();
    lsu_mem_txn tr;
    int unsigned i;

    for (i = 0; i < num_ops; i++) begin
      tr = lsu_mem_txn::type_id::create($sformatf("tr_%0d", i));
      start_item(tr);

      if (!tr.randomize() with {
        op dist {
          lsu_mem_txn::LSU_OP_LOAD  := 45,
          lsu_mem_txn::LSU_OP_STORE := 45,
          lsu_mem_txn::LSU_OP_FENCE := 10
        };
        if (op != lsu_mem_txn::LSU_OP_FENCE) {
          addr dist {
            [12'h000:12'h03f] := 50,
            [12'h040:12'h0ff] := 30,
            [12'h100:12'hfff] := 20
          };
        }
      }) begin
        `uvm_fatal(get_type_name(), "Failed to randomize lsu_mem_txn")
      end

      tr.id = next_id[15:0];
      next_id++;

      finish_item(tr);
    end
  endtask
endclass
