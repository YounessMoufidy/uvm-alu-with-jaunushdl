class alu_coverage extends uvm_subscriber #(alu_seq_item);
  `uvm_component_utils(alu_coverage)

  alu_seq_item tr;

  covergroup alu_cg;
    cp_op: coverpoint tr.op;
    cp_a: coverpoint tr.a {
      bins zero = {8'h00};
      bins max  = {8'hFF};
      bins msb  = {8'h80};
      bins mid  = {[8'h01:8'h7F], [8'h81:8'hFE]};
    }
    cp_b: coverpoint tr.b {
      bins zero = {8'h00};
      bins max  = {8'hFF};
      bins mid  = {[8'h01:8'hFE]};
    }
    cp_carry: coverpoint tr.carry;
    cp_zero : coverpoint tr.zero;
    op_x_a    : cross cp_op, cp_a;
    op_x_carry: cross cp_op, cp_carry {
      // Logic ops never produce a carry
      ignore_bins no_carry = binsof(cp_op) intersect {AND, OR, XOR, NOT} &&
                             binsof(cp_carry) intersect {1};
    }
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    alu_cg = new();
  endfunction

  function void write(alu_seq_item t);
    tr = t;
    alu_cg.sample();
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("COV", $sformatf("Functional coverage: %0.2f%%", alu_cg.get_coverage()), UVM_NONE)
  endfunction
endclass
