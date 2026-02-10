interface lsu_if #(parameter ADDR_W = 12, DATA_W = 32) (input logic clk, input logic rst_n);
  logic                  req_valid;
  logic                  req_ready;
  logic [1:0]            req_op;
  logic [ADDR_W-1:0]     req_addr;
  logic [DATA_W-1:0]     req_data;
  logic [1:0]            req_size;
  logic [15:0]           req_id;

  logic                  rsp_valid;
  logic                  rsp_ready;
  logic [1:0]            rsp_op;
  logic [15:0]           rsp_id;
  logic [DATA_W-1:0]     rsp_data;
  logic                  rsp_err;

  modport drv_mp (
    input  clk, rst_n, req_ready, rsp_valid, rsp_op, rsp_id, rsp_data, rsp_err,
    output req_valid, req_op, req_addr, req_data, req_size, req_id, rsp_ready
  );

  modport mon_mp (
    input clk, rst_n,
          req_valid, req_ready, req_op, req_addr, req_data, req_size, req_id,
          rsp_valid, rsp_ready, rsp_op, rsp_id, rsp_data, rsp_err
  );
endinterface
