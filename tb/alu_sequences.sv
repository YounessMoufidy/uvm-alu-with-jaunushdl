// Random stimulus
class alu_rand_seq extends uvm_sequence #(alu_seq_item);
  `uvm_object_utils(alu_rand_seq)

  rand int unsigned num_items = 200;
  constraint c_num { num_items inside {[50:500]}; }

  function new(string name = "alu_rand_seq");
    super.new(name);
  endfunction

  task body();
    repeat (num_items) begin
      req = alu_seq_item::type_id::create("req");
      start_item(req);
      if (!req.randomize())
        `uvm_fatal("RAND", "randomize failed")
      finish_item(req);
    end
  endtask
endclass

// Every op against every corner-value pair, back to back
class alu_corner_seq extends uvm_sequence #(alu_seq_item);
  `uvm_object_utils(alu_corner_seq)

  function new(string name = "alu_corner_seq");
    super.new(name);
  endfunction

  task body();
    logic [7:0] corners[$] = '{8'h00, 8'h01, 8'h7F, 8'h80, 8'hFE, 8'hFF};
    alu_op_e op;
    op = op.first();
    do begin
      foreach (corners[i]) foreach (corners[j]) begin
        req = alu_seq_item::type_id::create("req");
        start_item(req);
        if (!req.randomize() with { op == local::op;
                                    a  == corners[i];
                                    b  == corners[j];
                                    idle_cycles == 0; })
          `uvm_fatal("RAND", "randomize failed")
        finish_item(req);
      end
      op = op.next();
    end while (op != op.first());
  endtask
endclass
