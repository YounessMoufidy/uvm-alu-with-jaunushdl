`timescale 1ns/1ps

// 8-bit ALU with registered outputs (1-cycle latency).
//   in_valid  qualifies a, b, op; out_valid follows one cycle later.
//   carry: carry-out for ADD, borrow for SUB, shifted-out bit for SHL/SHR.
//   zero : result == 0.
module alu #(
  parameter int WIDTH = 8
) (
  input  logic             clk,
  input  logic             rst_n,
  input  logic             in_valid,
  input  logic [2:0]       op,
  input  logic [WIDTH-1:0] a,
  input  logic [WIDTH-1:0] b,
  output logic             out_valid,
  output logic [WIDTH-1:0] result,
  output logic             carry,
  output logic             zero
);

  localparam logic [2:0] OP_ADD = 3'd0,
                         OP_SUB = 3'd1,
                         OP_AND = 3'd2,
                         OP_OR  = 3'd3,
                         OP_XOR = 3'd4,
                         OP_NOT = 3'd5,
                         OP_SHL = 3'd6,
                         OP_SHR = 3'd7;

  logic [WIDTH:0] res_c;

  always_comb begin
    res_c = '0;
    case (op)
      OP_ADD: res_c = {1'b0, a} + {1'b0, b};
      OP_SUB: res_c = {1'b0, a} - {1'b0, b};
      OP_AND: res_c = {1'b0, a & b};
      OP_OR : res_c = {1'b0, a | b};
      OP_XOR: res_c = {1'b0, a ^ b};
      OP_NOT: res_c = {1'b0, ~a};
      OP_SHL: res_c = {a, 1'b0};
      OP_SHR: res_c = {a[0], 1'b0, a[WIDTH-1:1]};
      default: res_c = '0;
    endcase
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      out_valid <= 1'b0;
      result    <= '0;
      carry     <= 1'b0;
      zero      <= 1'b0;
    end else begin
      out_valid <= in_valid;
      if (in_valid) begin
        result <= res_c[WIDTH-1:0];
        carry  <= res_c[WIDTH];
        zero   <= (res_c[WIDTH-1:0] == '0);
      end
    end
  end

endmodule
