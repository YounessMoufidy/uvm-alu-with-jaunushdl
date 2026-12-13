class alu_base_test extends uvm_test;
  `uvm_component_utils(alu_base_test)

  alu_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = alu_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    uvm_top.print_topology();
  endfunction

  // Subclasses override this to run their stimulus
  virtual task run_stimulus();
  endtask

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    run_stimulus();
    #50ns;  // let the last results drain through the pipeline
    phase.drop_objection(this);
  endtask

  function void report_phase(uvm_phase phase);
    uvm_report_server rs = uvm_report_server::get_server();
    if (rs.get_severity_count(UVM_ERROR) + rs.get_severity_count(UVM_FATAL) == 0)
      `uvm_info("TEST", "*** TEST PASSED ***", UVM_NONE)
    else
      `uvm_info("TEST", "*** TEST FAILED ***", UVM_NONE)
  endfunction
endclass

class alu_rand_test extends alu_base_test;
  `uvm_component_utils(alu_rand_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_stimulus();
    alu_rand_seq seq = alu_rand_seq::type_id::create("seq");
    if (!seq.randomize() with { num_items == 500; })
      `uvm_fatal("RAND", "randomize failed")
    seq.start(env.agt.sqr);
  endtask
endclass

class alu_corner_test extends alu_base_test;
  `uvm_component_utils(alu_corner_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_stimulus();
    alu_corner_seq seq = alu_corner_seq::type_id::create("seq");
    seq.start(env.agt.sqr);
  endtask
endclass

// Corner cases followed by random traffic
class alu_full_test extends alu_base_test;
  `uvm_component_utils(alu_full_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_stimulus();
    alu_corner_seq cseq = alu_corner_seq::type_id::create("cseq");
    alu_rand_seq   rseq = alu_rand_seq::type_id::create("rseq");
    cseq.start(env.agt.sqr);
    if (!rseq.randomize() with { num_items == 500; })
      `uvm_fatal("RAND", "randomize failed")
    rseq.start(env.agt.sqr);
  endtask
endclass
