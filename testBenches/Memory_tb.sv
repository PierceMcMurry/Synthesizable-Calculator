`timescale 1ns / 1ps

module Memory_tb;

// inputs
    logic CLK;
    logic [1:0] variable;
    logic [11:0] dataIN;
    logic enableWrite;

// outputs
    logic [10:0] A;
    logic [10:0] B;
    logic [1:0] OP;
    logic [11:0] DISP;

//assignment
    Memory dut (.CLK(CLK), .variable(variable), .dataIN(dataIN), .enableWrite(enableWrite), .A(A), .B(B), .OP(OP), .DISP(DISP) );

// test bench

    initial begin
    
    CLK = 0;
    enableWrite = 1;
    #10; //initialize, set clock low
    
    variable = 2'b00;
    dataIN = 11'b00000000111;
    CLK = 1;
    #10; // give A a value
    
    CLK = 0;
    #10;
    dataIN = 11'b00000011111;
    variable = 2'b01;
    CLK = 1;
    #10; // give B a value
    
    CLK = 0;
    #10;
    dataIN = 11'b00000000001;
    variable = 2'b10;
    CLK = 1;
    #10; // give OP a value
    
    CLK = 0;
    #10;
    dataIN = 12'b000000010101;
    variable = 2'b11;
    CLK = 1;
    #10; // give Display a value
    
    CLK = 0;
    enableWrite = 0;
    #10;
    
    $finish;
    end

endmodule
