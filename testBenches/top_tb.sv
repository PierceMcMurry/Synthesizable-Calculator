`timescale 1us / 1ns

module top_tb;

//inputs
logic CLK;
logic col_1;
logic col_2;
logic col_3;
logic col_4;

//outputs
logic row_1;
logic row_2;
logic row_3;
logic row_4;
logic A0;
logic A1;
logic A2;
logic A3;
logic C0;
logic C1;
logic C2;
logic C3;
logic C4;
logic C5;
logic C6;

//assignment
top dut (
    .CLK(CLK), 
    .col_1(col_1),
    .col_2(col_2),
    .col_3(col_3),
    .col_4(col_4),
    .row_1(row_1),
    .row_2(row_2),
    .row_3(row_3),
    .row_4(row_4),
    .A0(A0), 
    .A1(A1), 
    .A2(A2), 
    .A3(A3), 
    .C0(C0), 
    .C1(C1), 
    .C2(C2), 
    .C3(C3), 
    .C4(C4), 
    .C5(C5), 
    .C6(C6) );

// We need to simulate the electrical connection between the wires inside of the keypad (an output drives an input)
// This abstracts that behavior into two variables that can be changed at will to simulate pressing a button

logic [3:0] pressedRow = 4'b0000; // these variables are one-hot (0000 released, 0001 row 1, 0010 row 2, 0100 row 3, 1000 row 4)
logic [3:0] pressedCol = 4'b0000;

assign col_1 = (row_1 && pressedRow[0] && pressedCol[0]) || (row_2 && pressedRow[1] && pressedCol[0]) || (row_3 && pressedRow[2] && pressedCol[0]) || (row_4 && pressedRow[3] && pressedCol[0]);
assign col_2 = (row_1 && pressedRow[0] && pressedCol[1]) || (row_2 && pressedRow[1] && pressedCol[1]) || (row_3 && pressedRow[2] && pressedCol[1]) || (row_4 && pressedRow[3] && pressedCol[1]);
assign col_3 = (row_1 && pressedRow[0] && pressedCol[2]) || (row_2 && pressedRow[1] && pressedCol[2]) || (row_3 && pressedRow[2] && pressedCol[2]) || (row_4 && pressedRow[3] && pressedCol[2]);
assign col_4 = (row_1 && pressedRow[0] && pressedCol[3]) || (row_2 && pressedRow[1] && pressedCol[3]) || (row_3 && pressedRow[2] && pressedCol[3]) || (row_4 && pressedRow[3] && pressedCol[3]);


// it's party time
    initial begin

    CLK = 0;
    pressedRow = 4'b0000; // start released, to prevent undefined behavior
    pressedCol = 4'b0000;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0001; // press 1
    pressedCol = 4'b0001;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0000; // release 1
    pressedCol = 4'b0000;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end

    pressedRow = 4'b0001; // press 2
    pressedCol = 4'b0010;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0000; // release 2
    pressedCol = 4'b0000;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0001; // press A (corresponds to +)
    pressedCol = 4'b1000;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0000; // release +
    pressedCol = 4'b0000;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0001; // press 3
    pressedCol = 4'b0100;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0000; // release 3
    pressedCol = 4'b0000; 
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0010; // press 4
    pressedCol = 4'b0001;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0000; // release 4
    pressedCol = 4'b0000;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b1000; // press # (which is equals)
    pressedCol = 4'b0100; 
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    pressedRow = 4'b0000; // release equals
    pressedCol = 4'b0000;
    
    for (int i = 0; i < 500000; i++) begin // wait a bunch
        CLK = 0; 
        #5;
        CLK = 1; 
        #5;
    end
    
    // debug stuff so I can see what's actually happening in memory
    $display("Operand A = %d", dut.a_wire);
    $display("Operand B = %d", dut.b_wire);
    $display("Operator  = %b", dut.op_wire);
    $display("Result    = %d", dut.display_wire);
    
    $finish;
    end
endmodule
