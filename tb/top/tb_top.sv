`timescale 1ns/1ps

module tb_top;
  import uvm_pkg::*;
  import lsu_pkg::*;

  localparam int ADDR_W = 12;
  localparam int DATA_W = 32;

  logic clk;
  logic rst_n;

  lsu_if #(ADDR_W, DATA_W) lsu_vif(.clk(clk), .rst_n(rst_n));

  lsu_dut_model #(
    .ADDR_W(ADDR_W),
    .DATA_W(DATA_W),
    .SB_DEPTH(8),
    .RETIRE_LATENCY(3),
    .BUG_SLF(1'b1)
  ) dut (
    .clk      (clk),
    .rst_n    (rst_n),
    .req_valid(lsu_vif.req_valid),
    .req_ready(lsu_vif.req_ready),
    .req_op   (lsu_vif.req_op),
    .req_addr (lsu_vif.req_addr),
    .req_data (lsu_vif.req_data),
    .req_size (lsu_vif.req_size),
    .req_id   (lsu_vif.req_id),
    .rsp_valid(lsu_vif.rsp_valid),
    .rsp_ready(lsu_vif.rsp_ready),
    .rsp_op   (lsu_vif.rsp_op),
    .rsp_id   (lsu_vif.rsp_id),
    .rsp_data (lsu_vif.rsp_data),
    .rsp_err  (lsu_vif.rsp_err)
  );

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  initial begin
    rst_n = 0;
    repeat (5) @(posedge clk);
    rst_n = 1;
  end

  initial begin
    uvm_config_db#(virtual lsu_if)::set(null, "uvm_test_top", "vif", lsu_vif);
    run_test();
  end
endmodule
