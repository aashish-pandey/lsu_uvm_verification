module lsu_dut_model #(
  parameter int ADDR_W = 12,
  parameter int DATA_W = 32,
  parameter int SB_DEPTH = 8,
  parameter int RETIRE_LATENCY = 3,
  parameter bit BUG_SLF = 1'b1
) (
  input  logic              clk,
  input  logic              rst_n,
  input  logic              req_valid,
  output logic              req_ready,
  input  logic [1:0]        req_op,
  input  logic [ADDR_W-1:0] req_addr,
  input  logic [DATA_W-1:0] req_data,
  input  logic [1:0]        req_size,
  input  logic [15:0]       req_id,
  output logic              rsp_valid,
  input  logic              rsp_ready,
  output logic [1:0]        rsp_op,
  output logic [15:0]       rsp_id,
  output logic [DATA_W-1:0] rsp_data,
  output logic              rsp_err
);
  typedef enum logic [1:0] {OP_LOAD = 2'b00, OP_STORE = 2'b01, OP_FENCE = 2'b10} op_e;

  typedef struct packed {
    logic [15:0]       id;
    logic [ADDR_W-1:0] addr;
    logic [DATA_W-1:0] data;
  } store_t;

  store_t sb_q[$];
  logic [DATA_W-1:0] mem [logic[ADDR_W-1:0]];

  int retire_ctr;
  logic fence_pending;
  logic [15:0] fence_id;

  logic pending_load_rsp_v;
  logic [15:0] pending_load_rsp_id;
  logic [DATA_W-1:0] pending_load_rsp_data;

  function automatic logic [DATA_W-1:0] get_forward_data(input logic [ADDR_W-1:0] a);
    int i;
    logic found;
    logic [DATA_W-1:0] d;
    begin
      found = 0;
      d = '0;
      for (i = sb_q.size()-1; i >= 0; i--) begin
        if (sb_q[i].addr == a) begin
          d = sb_q[i].data;
          found = 1;
          break;
        end
      end
      if (!found) d = mem.exists(a) ? mem[a] : '0;
      return d;
    end
  endfunction

  function automatic logic [DATA_W-1:0] get_cache_data(input logic [ADDR_W-1:0] a);
    return mem.exists(a) ? mem[a] : '0;
  endfunction

  always_comb begin
    req_ready = 1'b1;

    if (fence_pending) begin
      req_ready = 1'b0;
    end else if (req_op == OP_STORE && sb_q.size() >= SB_DEPTH) begin
      req_ready = 1'b0;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      rsp_valid <= 1'b0;
      rsp_op <= '0;
      rsp_id <= '0;
      rsp_data <= '0;
      rsp_err <= 1'b0;

      retire_ctr <= 0;
      fence_pending <= 1'b0;
      fence_id <= '0;

      pending_load_rsp_v <= 1'b0;
      pending_load_rsp_id <= '0;
      pending_load_rsp_data <= '0;
      sb_q.delete();
    end else begin
      if (rsp_valid && rsp_ready) begin
        rsp_valid <= 1'b0;
      end

      if (!rsp_valid && pending_load_rsp_v) begin
        rsp_valid <= 1'b1;
        rsp_op <= OP_LOAD;
        rsp_id <= pending_load_rsp_id;
        rsp_data <= pending_load_rsp_data;
        rsp_err <= 1'b0;
        pending_load_rsp_v <= 1'b0;
      end

      retire_ctr <= retire_ctr + 1;
      if (retire_ctr >= RETIRE_LATENCY-1) begin
        retire_ctr <= 0;

        if (sb_q.size() > 0 && !rsp_valid && !pending_load_rsp_v) begin
          mem[sb_q[0].addr] <= sb_q[0].data;

          rsp_valid <= 1'b1;
          rsp_op <= OP_STORE;
          rsp_id <= sb_q[0].id;
          rsp_data <= '0;
          rsp_err <= 1'b0;

          sb_q.pop_front();
        end
      end

      if (fence_pending && (sb_q.size() == 0) && !rsp_valid && !pending_load_rsp_v) begin
        rsp_valid <= 1'b1;
        rsp_op <= OP_FENCE;
        rsp_id <= fence_id;
        rsp_data <= '0;
        rsp_err <= 1'b0;
        fence_pending <= 1'b0;
      end

      if (req_valid && req_ready) begin
        unique case (op_e'(req_op))
          OP_STORE: begin
            store_t n;
            n.id = req_id;
            n.addr = req_addr;
            n.data = req_data;
            sb_q.push_back(n);
          end

          OP_LOAD: begin
            pending_load_rsp_v <= 1'b1;
            pending_load_rsp_id <= req_id;
            if (BUG_SLF) begin
              pending_load_rsp_data <= get_cache_data(req_addr);
            end else begin
              pending_load_rsp_data <= get_forward_data(req_addr);
            end
          end

          OP_FENCE: begin
            fence_pending <= 1'b1;
            fence_id <= req_id;
          end

          default: begin
          end
        endcase
      end
    end
  end

  logic _unused;
  always_comb _unused = ^req_size;
endmodule
