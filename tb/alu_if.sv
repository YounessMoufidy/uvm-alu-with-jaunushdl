`timescale 1ns/1ps

interface alu_if #(parameter int WIDTH = 8) (input logic clk);
  logic             rst_n;
  logic             in_valid;
  logic [2:0]       op;
  logic [WIDTH-1:0] a;
  logic [WIDTH-1:0] b;
  logic             out_valid;
  logic [WIDTH-1:0] result;
  logic             carry;
  logic             zero;

  clocking drv_cb @(posedge clk);
    default input #1step output #1;
    output in_valid, op, a, b;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step;
    input in_valid, op, a, b, out_valid, result, carry, zero;
  endclocking
endinterface
