`timescale 1ns / 1ps

module ALU_tb;
    logic [1:0] op;
    logic [9:0] num_1;
    logic [9:0] num_2;
    logic [19:0] result;
    
    ALU dut (.op(op), .num_1(num_1), .num_2(num_2), .result(result) );
    
    initial begin
    
        // Addition
        op   = 2'b00;
        num_1 = 10'd5;
        num_2 = 10'd3;
        #10;

        // Subtraction
        op   = 2'b01;
        num_1 = 10'd10;
        num_2 = 10'd4;
        #10;

        // Multiplication
        op   = 2'b10;
        num_1 = 10'd7;
        num_2 = 10'd8;
        #10;

        // Division
        op   = 2'b11;
        num_1 = 10'd20;
        num_2 = 10'd6;
        #10;
        
        $finish;

    end
endmodule
