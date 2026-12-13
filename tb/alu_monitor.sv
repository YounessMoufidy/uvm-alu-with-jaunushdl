// Captures each accepted input and pairs it with the DUT response that
// arrives when out_valid is high, then publishes the complete transaction.
class alu_monitor extends uvm_monitor;
  `uvm_component_utils(alu_monitor)

  virtual alu_if vif;
  uvm_analysis_port #(alu_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface not set for monitor")
  endfunction

  task run_phase(uvm_phase phase);
    alu_seq_item pending[$];
    forever begin
      @(vif.mon_cb);
      if (vif.rst_n !== 1'b1) begin
        pending.delete();
        continue;
      end

      // Output side first: it belongs to an input sampled on an earlier edge
      if (vif.mon_cb.out_valid) begin
        if (pending.size() == 0) begin
          `uvm_error("MON", "out_valid with no outstanding input")
        end else begin
          alu_seq_item tr = pending.pop_front();
          tr.result = vif.mon_cb.result;
          tr.carry  = vif.mon_cb.carry;
          tr.zero   = vif.mon_cb.zero;
          `uvm_info("MON", tr.convert2string(), UVM_HIGH)
          ap.write(tr);
        end
      end

      if (vif.mon_cb.in_valid) begin
        alu_seq_item tr = alu_seq_item::type_id::create("tr");
        tr.op = alu_op_e'(vif.mon_cb.op);
        tr.a  = vif.mon_cb.a;
        tr.b  = vif.mon_cb.b;
        pending.push_back(tr);
      end
    end
  endtask
endclass
