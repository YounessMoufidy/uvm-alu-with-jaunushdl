# UVM testbench for an 8-bit ALU, run on JanusHDL.
#
#   make                              run the default test (alu_rand_test)
#   make TEST=alu_corner_test         run another test
#   make regress                      run every test, print a PASS/FAIL table
#   make SEED=42 VERBOSITY=UVM_HIGH
#   make wave                         run and open the waveforms in jhdlw
#   make clean
#
# jhdl and jhdlw must be on PATH, or set JANUS_HOME to the JanusHDL folder.

SHELL      := /bin/bash

ifdef JANUS_HOME
  JHDL     ?= $(JANUS_HOME)/bin/jhdl
  JHDLW    ?= $(JANUS_HOME)/bin/jhdlw
else
  JHDL     ?= jhdl
  JHDLW    ?= jhdlw
endif

TEST       ?= alu_rand_test
TESTS      := alu_rand_test alu_corner_test alu_full_test
SEED       ?= 1
VERBOSITY  ?= UVM_MEDIUM
UVM        ?= 1.2
OUT        := out
LOG        := $(OUT)/$(TEST)_$(SEED).log
WAVE       := $(OUT)/$(TEST)_$(SEED).jhw

JHDL_ARGS   = -f files.f --top tb_top --uvm $(UVM) --seed $(SEED) \
              --stop-time 1ms \
              +UVM_TESTNAME=$(TEST) +UVM_VERBOSITY=$(VERBOSITY)

# The run passes only if the test printed its PASSED banner
define check_log
	@grep -q "TEST PASSED" $(LOG) \
	  && echo "$(TEST) seed=$(SEED): PASS" \
	  || { echo "$(TEST) seed=$(SEED): FAIL (see $(LOG))"; exit 1; }
endef

.PHONY: all run regress wave clean

all: run

run:
	@mkdir -p $(OUT)
	$(JHDL) $(JHDL_ARGS) 2>&1 | tee $(LOG)
	$(check_log)

regress:
	@status=0; \
	for t in $(TESTS); do \
	  printf '%-20s ' $$t; \
	  if $(MAKE) --no-print-directory run TEST=$$t SEED=$(SEED) >/dev/null 2>&1; \
	  then echo PASS; else echo FAIL; status=1; fi; \
	done; exit $$status

wave:
	@mkdir -p $(OUT)
	$(JHDL) $(JHDL_ARGS) --wave $(WAVE) 2>&1 | tee $(LOG)
	$(JHDLW) $(WAVE) &

clean:
	rm -rf $(OUT) *.log *.jhw
