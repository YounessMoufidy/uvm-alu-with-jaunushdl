class alu_driver extends uvm_driver #(alu_seq_item);
  `uvm_component_utils(alu_driver)

  virtual alu_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual interface not set for driver")
  endfunction

  task run_phase(uvm_phase phase);
    vif.drv_cb.in_valid <= 1'b0;
    vif.drv_cb.op       <= '0;
    vif.drv_cb.a        <= '0;
    vif.drv_cb.b        <= '0;
    wait (vif.rst_n === 1'b1);
    @(vif.drv_cb);

    forever begin
      seq_item_port.get_next_item(req);
      repeat (req.idle_cycles) begin
        vif.drv_cb.in_valid <= 1'b0;
        @(vif.drv_cb);
      end
      vif.drv_cb.in_valid <= 1'b1;
      vif.drv_cb.op       <= req.op;
      vif.drv_cb.a        <= req.a;
      vif.drv_cb.b        <= req.b;
      @(vif.drv_cb);
      vif.drv_cb.in_valid <= 1'b0;
      seq_item_port.item_done();
    end
  endtask
endclass
