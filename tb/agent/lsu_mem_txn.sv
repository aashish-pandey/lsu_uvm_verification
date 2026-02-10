class lsu_mem_txn extends uvm_sequence_item;
  typedef enum bit [1:0] {LSU_OP_LOAD = 2'b00, LSU_OP_STORE = 2'b01, LSU_OP_FENCE = 2'b10} lsu_op_e;

  rand lsu_op_e         op;
  rand bit [11:0]       addr;
  rand bit [31:0]       data;
  rand bit [1:0]        size;
       bit [15:0]       id;

  constraint c_size { size inside {2'b00, 2'b01, 2'b10}; }
  constraint c_addr_space { addr < 12'h1000; }
  constraint c_op_size {
    if (op == LSU_OP_FENCE) {
      size == 2'b10;
      addr == '0;
      data == '0;
    }
  }

  `uvm_object_utils_begin(lsu_mem_txn)
    `uvm_field_enum(lsu_op_e, op, UVM_ALL_ON)
    `uvm_field_int(addr, UVM_ALL_ON)
    `uvm_field_int(data, UVM_ALL_ON)
    `uvm_field_int(size, UVM_ALL_ON)
    `uvm_field_int(id, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "lsu_mem_txn");
    super.new(name);
  endfunction

  function bit is_misaligned();
    bit [1:0] low;
    low = addr[1:0];
    case (size)
      2'b00: return 0;            // byte always aligned
      2'b01: return low[0];       // halfword
      default: return |low;       // word
    endcase
  endfunction
endclass
