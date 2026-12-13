class alu_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(alu_scoreboard)

  uvm_analysis_imp #(alu_seq_item, alu_scoreboard) imp;

  int unsigned num_pass;
  int unsigned num_fail;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    imp = new("imp", this);
  endfunction

  // Reference model
  static function void predict(alu_seq_item t,
                               output logic [7:0] res, output logic c, output logic z);
    logic [8:0] r;
    case (t.op)
      ADD: r = t.a + t.b;
      SUB: r = {1'b0, t.a} - {1'b0, t.b};
      AND: r = {1'b0, t.a & t.b};
      OR : r = {1'b0, t.a | t.b};
      XOR: r = {1'b0, t.a ^ t.b};
      NOT: r = {1'b0, ~t.a};
      SHL: r = {t.a, 1'b0};
      SHR: r = {t.a[0], 1'b0, t.a[7:1]};
    endcase
    res = r[7:0];
    c   = r[8];
    z   = (r[7:0] == 8'h00);
  endfunction

  function void write(alu_seq_item t);
    logic [7:0] exp_res;
    logic       exp_c, exp_z;
    predict(t, exp_res, exp_c, exp_z);
    if (t.result === exp_res && t.carry === exp_c && t.zero === exp_z) begin
      num_pass++;
      `uvm_info("SB", {"PASS ", t.convert2string()}, UVM_HIGH)
    end else begin
      num_fail++;
      `uvm_error("SB", $sformatf("FAIL %s | expected result=%02h carry=%0b zero=%0b",
                                 t.convert2string(), exp_res, exp_c, exp_z))
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB", $sformatf("Checked %0d transactions: %0d passed, %0d failed",
                              num_pass + num_fail, num_pass, num_fail), UVM_NONE)
    if (num_pass + num_fail == 0)
      `uvm_error("SB", "no transactions were checked")
  endfunction
endclass
