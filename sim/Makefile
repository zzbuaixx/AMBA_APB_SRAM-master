# =============================================================================================
# Makefile for AMBA APB SRAM Verification
# Author: UVM Verification Environment
# Description: This Makefile supports VCS compilation, simulation, and VERDI waveform viewing
# =============================================================================================

# ==================== VCS / SIM Commands ====================
VCS             := vcs -full64 -sverilog -ntb_opts uvm-1.1 \
				   -timescale=1ns/1ps \
				   -debug_access+all \
				   +lint=all,noVCDE,noFuture,noNS \
				   -assert svaext \
				   -top tb_top \
				   -l compile.log

SIM_CMD         = ./$(SIMV_EXE) +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(VERBOSITY) $(SIM_SEED)

# Output files
SIMV_EXE        := simv
SIMV_DIR        := $(SIMV_EXE).daidir
LOG_FILE        := sim_$(shell date +%Y%m%d_%H%M%S).log

# ==================== Compile Targets ====================
.PHONY: help compile sim gui_sim verdi clean distclean all

help:
	@echo "=========================================="
	@echo "  AMBA APB SRAM Verification Makefile"
	@echo "=========================================="
	@echo ""
	@echo "Available Targets:"
	@echo "  make compile   - Compile using VCS"
	@echo "  make sim       - Run simulation (batch mode)"
	@echo "  make gui_sim   - Run simulation with GUI"
	@echo "  make verdi     - Open VERDI waveform viewer"
	@echo "  make clean     - Remove simulation artifacts"
	@echo "  make distclean - Remove all generated files"
	@echo "  make all       - Compile and run simulation"
	@echo ""
	@echo "Options:"
	@echo "  TEST=<test_name> - Specify test case (default: apb_base_test)"
	@echo "  SEED=<seed>      - Specify random seed"
	@echo ""

# Unified filelist
FILELIST        := filelist.f

# Compile target
compile: check_env
	@echo "[*] Compiling AMBA APB SRAM Testbench with VCS..."
	@echo "    Filelist: $(FILELIST)"
	$(VCS) -f $(FILELIST) -o $(SIMV_EXE)
	@echo "[✓] Compilation completed successfully"
	@echo ""

# Batch mode simulation
sim: compile
	@echo "[*] Running simulation in batch mode..."
	@echo "    Test: $(TEST)"
	$(SIM_CMD) -batch -logfile $(LOG_FILE)
	@echo "[✓] Simulation completed"
	@echo "    Log file: $(LOG_FILE)"
	@echo ""

# GUI simulation
gui_sim: compile
	@echo "[*] Running simulation with GUI..."
	@echo "    Test: $(TEST)"
	$(SIM_CMD) &
	@echo ""

# VERDI waveform viewer
verdi: check_waveform
	@echo "[*] Opening VERDI waveform viewer..."
	@echo "    Database: $(SIMV_DIR)"
	verdi -dbdir $(SIMV_DIR) &
	@echo ""

# Check for VCS environment
check_env:
	@which vcs > /dev/null 2>&1 || (echo "[ERROR] VCS not found in PATH"; exit 1)
	@echo "[✓] VCS environment verified"

# Check if waveform database exists
check_waveform:
	@if [ ! -d "$(SIMV_DIR)" ]; then \
	    echo "[ERROR] Waveform database not found: $(SIMV_DIR)"; \
	    echo "        Please run 'make gui_sim' or 'make sim' first"; \
	    exit 1; \
	fi
	@which verdi > /dev/null 2>&1 || (echo "[ERROR] VERDI not found in PATH"; exit 1)
	@echo "[✓] VERDI environment verified"

# Run everything
all: compile gui_sim
	@echo "[✓] Compilation and simulation started"
	@echo "    To view waveforms, run: make verdi"
	@echo ""

# Clean simulation artifacts
clean:
	@echo "[*] Cleaning simulation artifacts..."
	@rm -f csrc_work.so
	@rm -f csrc work csrc*.c
	@rm -f INCA_libs
	@rm -rf .vcs*
	@rm -f *.wdb *.wdb.gz
	@rm -f inter.vpd inter.vpd.gz
	@rm -f traffic.log
	@rm -f uc_usage_report.txt
	@find . -name "*.log" -type f -delete
	@echo "[✓] Cleanup completed"
	@echo ""

# Remove all generated files including executable
distclean: clean
	@echo "[*] Performing full cleanup..."
	@rm -f $(SIMV_EXE)
	@rm -rf $(SIMV_DIR)
	@rm -f *.history
	@echo "[✓] Full cleanup completed"
	@echo ""

# ==================== Test Targets ====================
.PHONY: test_base test_rand test_directed test_por test_err

test_base:
	@make sim TEST=apb_base_test

test_rand:
	@make sim TEST=apb_rand_reg_write_read_test

test_directed:
	@make sim TEST=apb_directed_reg_write_read_test

test_por:
	@make sim TEST=apb_reg_por_read_test

test_err:
	@make sim TEST=apb_slv_err_test

test_simple:
	@make sim TEST=apb_simple_wr_rd_test 
# ==================== Variables Setup ====================
# Allow users to override defaults
TEST            ?= apb_base_test
VERBOSITY       ?= UVM_MEDIUM
SIM_SEED        ?= $(if $(SEED),+ntb_random_seed=$(SEED),)

# Default target
.DEFAULT_GOAL   := help

# =============================================================================================
# Usage Examples:
#   make compile                          - Compile testbench
#   make sim                              - Run default test
#   make gui_sim                          - Run with GUI
#   make TEST=apb_rand_reg_write_read_test sim  - Run specific test
#   make SEED=12345 sim                   - Run with specific seed
#   make verdi                            - Open waveform viewer
#   make clean                            - Clean artifacts
#   make all                              - Compile and simulate
# =============================================================================================
