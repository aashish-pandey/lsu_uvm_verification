class lsu_monitor extends uvm_component;
  `uvm_component_utils(lsu_monitor)

  virtual lsu_if mon_vif;
  uvm_analysis_port #(lsu_mem_txn) req_ap;
  uvm_analysis_port #(lsu_mem_rsp) rsp_ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    req_ap = new("req_ap", this);
    rsp_ap = new("rsp_ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual lsu_if)::get(this, "", "mon_vif", mon_vif)) begin
      `uvm_fatal(get_type_name(), "mon_vif not found")
    end
  endfunction

  task run_phase(uvm_phase phase);
    lsu_mem_txn req;
    lsu_mem_rsp rsp;

    wait (mon_vif.rst_n === 1'b1);
    forever begin
      @(posedge mon_vif.clk);

      if (mon_vif.req_valid && mon_vif.req_ready) begin
        req      = lsu_mem_txn::type_id::create("req");
        req.op   = lsu_mem_txn::lsu_op_e'(mon_vif.req_op);
        req.addr = mon_vif.req_addr;
        req.data = mon_vif.req_data;
        req.size = mon_vif.req_size;
        req.id   = mon_vif.req_id;
        req_ap.write(req);
      end

      if (mon_vif.rsp_valid && mon_vif.rsp_ready) begin
        rsp      = lsu_mem_rsp::type_id::create("rsp");
        rsp.op   = lsu_mem_txn::lsu_op_e'(mon_vif.rsp_op);
        rsp.id   = mon_vif.rsp_id;
        rsp.data = mon_vif.rsp_data;
        rsp.err  = mon_vif.rsp_err;
        rsp_ap.write(rsp);
      end
    end
  endtask
endclass
