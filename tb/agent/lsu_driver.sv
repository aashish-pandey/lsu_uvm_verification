class lsu_driver extends uvm_driver #(lsu_mem_txn);
  `uvm_component_utils(lsu_driver)

  virtual lsu_if drv_vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual lsu_if)::get(this, "", "drv_vif", drv_vif)) begin
      `uvm_fatal(get_type_name(), "drv_vif not found")
    end
  endfunction

  task run_phase(uvm_phase phase);
    lsu_mem_txn tr;

    drv_vif.req_valid <= 0;
    drv_vif.req_op    <= 0;
    drv_vif.req_addr  <= 0;
    drv_vif.req_data  <= 0;
    drv_vif.req_size  <= 0;
    drv_vif.req_id    <= 0;
    drv_vif.rsp_ready <= 1;

    wait (drv_vif.rst_n === 1'b1);
    @(posedge drv_vif.clk);

    forever begin
      seq_item_port.get_next_item(tr);
      drive_req(tr);
      seq_item_port.item_done();
    end
  endtask

  task drive_req(lsu_mem_txn tr);
    @(posedge drv_vif.clk);
    drv_vif.req_valid <= 1'b1;
    drv_vif.req_op    <= tr.op;
    drv_vif.req_addr  <= tr.addr;
    drv_vif.req_data  <= tr.data;
    drv_vif.req_size  <= tr.size;
    drv_vif.req_id    <= tr.id;

    do @(posedge drv_vif.clk);
    while (!(drv_vif.req_valid && drv_vif.req_ready));

    drv_vif.req_valid <= 1'b0;
    drv_vif.req_op    <= '0;
    drv_vif.req_addr  <= '0;
    drv_vif.req_data  <= '0;
    drv_vif.req_size  <= '0;
    drv_vif.req_id    <= '0;
  endtask
endclass
