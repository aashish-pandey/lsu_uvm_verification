`uvm_analysis_imp_decl(_req)
`uvm_analysis_imp_decl(_rsp)

class lsu_scoreboard extends uvm_component;
  `uvm_component_utils(lsu_scoreboard)

  typedef struct packed {
    bit [15:0] id;
    bit [11:0] addr;
    bit [31:0] data;
  } store_entry_t;

  typedef struct packed {
    bit [31:0] exp_data;
    bit        from_store_buffer;
    bit [11:0] addr;
  } load_expect_t;

  uvm_analysis_imp_req #(lsu_mem_txn, lsu_scoreboard) req_imp;
  uvm_analysis_imp_rsp #(lsu_mem_rsp, lsu_scoreboard) rsp_imp;

  lsu_env_cfg env_cfg;

  store_entry_t pending_stores[$];
  bit [31:0] memory_model [bit[11:0]];
  load_expect_t outstanding_loads [bit[15:0]];
  bit fence_outstanding;
  bit [15:0] fence_id;

  int unsigned sb_occupancy;
  int unsigned max_sb_occupancy;

  // Coverage hooks
  lsu_mem_txn::lsu_op_e cov_op;
  bit cov_misaligned;
  bit cov_same_addr_as_prev;
  bit cov_load_after_store_same_addr;
  bit cov_store_overwrite_same_addr;
  int cov_sb_bucket;
  bit [11:0] prev_addr;
  bit prev_valid;

  covergroup lsu_cg;
    option.per_instance = 1;

    cp_op: coverpoint cov_op {
      bins load  = {lsu_mem_txn::LSU_OP_LOAD};
      bins store = {lsu_mem_txn::LSU_OP_STORE};
      bins fence = {lsu_mem_txn::LSU_OP_FENCE};
    }

    cp_misaligned: coverpoint cov_misaligned;

    cp_same_addr: coverpoint cov_same_addr_as_prev;

    cp_las_same_addr: coverpoint cov_load_after_store_same_addr;

    cp_sas_same_addr: coverpoint cov_store_overwrite_same_addr;

    cp_sb_occ: coverpoint cov_sb_bucket {
      bins empty = {0};
      bins low   = {[1:2]};
      bins mid   = {[3:5]};
      bins high  = {[6:7]};
      bins full  = {8};
    }

    op_x_misaligned: cross cp_op, cp_misaligned;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    req_imp = new("req_imp", this);
    rsp_imp = new("rsp_imp", this);
    lsu_cg = new();
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(lsu_env_cfg)::get(this, "", "env_cfg", env_cfg)) begin
      env_cfg = lsu_env_cfg::type_id::create("env_cfg_default");
      `uvm_warning(get_type_name(), "env_cfg not found, using defaults")
    end
  endfunction

  function void write_req(lsu_mem_txn req);
    load_expect_t exp;
    bit found;
    int i;
    bit [11:0] last_store_addr;
    bit last_store_valid;

    cov_op = req.op;
    cov_misaligned = req.is_misaligned();
    cov_same_addr_as_prev = prev_valid && (prev_addr == req.addr);
    cov_load_after_store_same_addr = 0;
    cov_store_overwrite_same_addr = 0;

    sb_occupancy = pending_stores.size();
    if (sb_occupancy > max_sb_occupancy) begin
      max_sb_occupancy = sb_occupancy;
    end

    cov_sb_bucket = (sb_occupancy > env_cfg.sb_depth) ? env_cfg.sb_depth : sb_occupancy;

    last_store_valid = 0;
    for (i = pending_stores.size()-1; i >= 0; i--) begin
      if (!last_store_valid) begin
        last_store_addr = pending_stores[i].addr;
        last_store_valid = 1;
      end
      if (pending_stores[i].addr == req.addr && req.op == lsu_mem_txn::LSU_OP_STORE) begin
        cov_store_overwrite_same_addr = 1;
      end
    end

    case (req.op)
      lsu_mem_txn::LSU_OP_STORE: begin
        store_entry_t se;
        se.id   = req.id;
        se.addr = req.addr;
        se.data = req.data;
        pending_stores.push_back(se);
      end

      lsu_mem_txn::LSU_OP_LOAD: begin
        found = 0;
        for (i = pending_stores.size()-1; i >= 0; i--) begin
          if (pending_stores[i].addr == req.addr) begin
            exp.exp_data = pending_stores[i].data;
            exp.from_store_buffer = 1;
            exp.addr = req.addr;
            found = 1;
            cov_load_after_store_same_addr = 1;
            break;
          end
        end

        if (!found) begin
          exp.exp_data = memory_model.exists(req.addr) ? memory_model[req.addr] : 32'h0;
          exp.from_store_buffer = 0;
          exp.addr = req.addr;
        end

        outstanding_loads[req.id] = exp;
      end

      lsu_mem_txn::LSU_OP_FENCE: begin
        if (fence_outstanding) begin
          `uvm_error(get_type_name(), $sformatf("Fence %0d arrived while fence %0d already outstanding", req.id, fence_id))
        end
        fence_outstanding = 1;
        fence_id = req.id;
      end

      default: begin
      end
    endcase

    lsu_cg.sample();

    prev_addr = req.addr;
    prev_valid = (req.op != lsu_mem_txn::LSU_OP_FENCE);
  endfunction

  function void write_rsp(lsu_mem_rsp rsp);
    int i;
    bit found;
    load_expect_t exp;

    case (rsp.op)
      lsu_mem_txn::LSU_OP_STORE: begin
        found = 0;
        for (i = 0; i < pending_stores.size(); i++) begin
          if (pending_stores[i].id == rsp.id) begin
            memory_model[pending_stores[i].addr] = pending_stores[i].data;
            pending_stores.delete(i);
            found = 1;
            break;
          end
        end
        if (!found) begin
          `uvm_error(get_type_name(), $sformatf("Store response id=%0d did not match pending store", rsp.id))
        end
      end

      lsu_mem_txn::LSU_OP_LOAD: begin
        if (!outstanding_loads.exists(rsp.id)) begin
          `uvm_error(get_type_name(), $sformatf("Load response id=%0d without expected entry", rsp.id))
          return;
        end

        exp = outstanding_loads[rsp.id];
        if (rsp.data !== exp.exp_data) begin
          if (exp.from_store_buffer) begin
            `uvm_error(get_type_name(), $sformatf(
              "SLF RAW hazard: load id=%0d addr=0x%0h expected forwarded=0x%0h got=0x%0h",
              rsp.id, exp.addr, exp.exp_data, rsp.data
            ))
          end else begin
            `uvm_error(get_type_name(), $sformatf(
              "Load mismatch: id=%0d addr=0x%0h expected=0x%0h got=0x%0h",
              rsp.id, exp.addr, exp.exp_data, rsp.data
            ))
          end
        end
        outstanding_loads.delete(rsp.id);
      end

      lsu_mem_txn::LSU_OP_FENCE: begin
        if (!fence_outstanding || rsp.id != fence_id) begin
          `uvm_error(get_type_name(), $sformatf("Fence response id=%0d does not match outstanding fence", rsp.id))
        end
        if (pending_stores.size() != 0) begin
          `uvm_error(get_type_name(), $sformatf("Fence retired with %0d pending stores", pending_stores.size()))
        end
        fence_outstanding = 0;
      end

      default: begin
      end
    endcase

    sb_occupancy = pending_stores.size();
    if (sb_occupancy > max_sb_occupancy) begin
      max_sb_occupancy = sb_occupancy;
    end
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    if (outstanding_loads.num() != 0) begin
      `uvm_error(get_type_name(), $sformatf("Unretired loads at end of test: %0d", outstanding_loads.num()))
    end
    if (fence_outstanding) begin
      `uvm_error(get_type_name(), "Fence still outstanding at end of test")
    end

    `uvm_info(get_type_name(), $sformatf("Max store-buffer occupancy observed: %0d", max_sb_occupancy), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Coverage percentage: %0.2f", lsu_cg.get_inst_coverage()), UVM_LOW)
  endfunction
endclass
