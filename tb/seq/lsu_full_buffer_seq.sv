class lsu_full_buffer_seq extends lsu_base_seq;
  `uvm_object_utils(lsu_full_buffer_seq)

  int unsigned sb_depth;

  function new(string name = "lsu_full_buffer_seq");
    super.new(name);
    sb_depth = 8;
  endfunction

  virtual task body();
    lsu_mem_txn tr;
    int unsigned i;

    // Phase 1: Force store buffer to fill with colliding stores.
    for (i = 0; i < sb_depth + 4; i++) begin
      tr = lsu_mem_txn::type_id::create($sformatf("fill_store_%0d", i));
      start_item(tr);
      if (!tr.randomize() with {
        op == lsu_mem_txn::LSU_OP_STORE;
        addr inside {[12'h000:12'h00f]};
        size == 2'b10;
      }) begin
        `uvm_fatal(get_type_name(), "Failed to randomize fill store")
      end
      tr.id = next_id[15:0];
      next_id++;
      finish_item(tr);
    end

    // Phase 2: Loads should see newest pending store data via forwarding.
    for (i = 0; i < 24; i++) begin
      tr = lsu_mem_txn::type_id::create($sformatf("stress_load_%0d", i));
      start_item(tr);
      if (!tr.randomize() with {
        op dist {
          lsu_mem_txn::LSU_OP_LOAD  := 70,
          lsu_mem_txn::LSU_OP_STORE := 30
        };
        addr inside {[12'h000:12'h00f]};
        size == 2'b10;
      }) begin
        `uvm_fatal(get_type_name(), "Failed to randomize stress op")
      end
      tr.id = next_id[15:0];
      next_id++;
      finish_item(tr);
    end

    // Phase 3: Fence must retire only after all stores drain.
    tr = lsu_mem_txn::type_id::create("fence_flush");
    start_item(tr);
    if (!tr.randomize() with { op == lsu_mem_txn::LSU_OP_FENCE; }) begin
      `uvm_fatal(get_type_name(), "Failed to randomize fence")
    end
    tr.id = next_id[15:0];
    next_id++;
    finish_item(tr);
  endtask
endclass
