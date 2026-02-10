QUESTA ?= vsim
VLOG   ?= vlog
TOP    ?= tb_top
TEST   ?= lsu_full_buffer_test
UVM_HOME ?= $(QUESTA_HOME)/verilog_src/uvm-1.2

VLOG_FLAGS = -sv +acc -timescale 1ns/1ps +incdir+../tb +incdir+../tb/top \
             +define+UVM_NO_DPI

SRC = \
  ../tb/top/lsu_if.sv \
  ../tb/lsu_pkg.sv \
  ../rtl/lsu_dut_model.sv \
  ../tb/top/tb_top.sv

.PHONY: compile run clean

compile:
	$(VLOG) $(VLOG_FLAGS) $(SRC)

run: compile
	$(QUESTA) -c $(TOP) -do "run -all; quit" +UVM_TESTNAME=$(TEST)

clean:
	rm -rf work transcript vsim.wlf
