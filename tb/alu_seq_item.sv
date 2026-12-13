typedef enum logic [2:0] {
  ADD = 3'd0, SUB = 3'd1, AND = 3'd2, OR = 3'd3,
  XOR = 3'd4, NOT = 3'd5, SHL = 3'd6, SHR = 3'd7
} alu_op_e;

class alu_seq_item extends uvm_sequence_item;
  rand alu_op_e    op;
  rand logic [7:0] a;
  rand logic [7:0] b;
  rand int unsigned idle_cycles;   // gap before this op is driven

  // Filled in by the monitor from the DUT outputs
  logic [7:0] result;
  logic       carry;
  logic       zero;

  constraint c_idle { idle_cycles dist { 0 := 80, [1:3] := 20 }; }

  // Bias operands toward corner values
  constraint c_corners {
    a dist { 8'h00 := 10, 8'hFF := 10, 8'h80 := 5, 8'h01 := 5, [8'h02:8'hFE] :/ 70 };
    b dist { 8'h00 := 10, 8'hFF := 10, 8'h80 := 5, 8'h01 := 5, [8'h02:8'hFE] :/ 70 };
  }

  `uvm_object_utils_begin(alu_seq_item)
    `uvm_field_enum(alu_op_e, op, UVM_ALL_ON)
    `uvm_field_int(a,      UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(b,      UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(result, UVM_ALL_ON | UVM_HEX | UVM_NOCOMPARE)
    `uvm_field_int(carry,  UVM_ALL_ON | UVM_NOCOMPARE)
    `uvm_field_int(zero,   UVM_ALL_ON | UVM_NOCOMPARE)
  `uvm_object_utils_end

  function new(string name = "alu_seq_item");
    super.new(name);
  endfunction

  function string convert2string();
    return $sformatf("%-3s a=%02h b=%02h -> result=%02h carry=%0b zero=%0b",
                     op.name(), a, b, result, carry, zero);
  endfunction
endclass
