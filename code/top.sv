`timescale 1ns / 1ps

module top(
    input logic CLK,
    // 7 segment anodes and cathodes
    output logic A0,
    output logic A1,
    output logic A2,
    output logic A3,
    output logic C0,
    output logic C1,
    output logic C2,
    output logic C3,
    output logic C4,
    output logic C5,
    output logic C6,
    // Keypad sampling pins
    input logic col_1,
    input logic col_2,
    input logic col_3,
    input logic col_4,
    output logic row_1,
    output logic row_2,
    output logic row_3,
    output logic row_4
    );
    
// memory control
logic [10:0] dataIN;
logic [1:0] variable;
logic outputReady;
logic enableWrite;

logic [11:0] data_wire;
logic [11:0] result_wire;
logic [11:0] display_wire;
logic [10:0] a_wire;
logic [10:0] b_wire;
logic [1:0] op_wire;
logic [11:0] display;

    ALU alu (
        .op    (op_wire),
        .num_1    (a_wire),
        .num_2    (b_wire),
        .result   (result_wire)
    );
    
    Memory memory (
        .CLK    (CLK),
        .variable   (variable),
        .dataIN     (data_wire),
        .enableWrite    (enableWrite),
        .A    (a_wire),
        .B    (b_wire),
        .OP    (op_wire),
        .DISP    (display_wire)
    );
    
assign data_wire = (variable == 2'b11) // multiplexer -- memory accepts input from the input IO block except when writing to display. It then only accepts input from the ALU
                 ? result_wire
                 : {1'b0, dataIN};
                 
    
    Output out (
        .fromMem    (display),
        .CLK    (CLK),
        .A0 (A0),
        .A1 (A1),
        .A2 (A2),
        .A3 (A3),
        .C0 (C0),
        .C1 (C1),
        .C2 (C2),
        .C3 (C3),
        .C4 (C4),
        .C5 (C5),
        .C6 (C6)
    );
    
    logic typeOfData;
    logic valid;
    logic [3:0] dataFromInput;
    
    Input in (
        .CLK (CLK),
        .typeOfData (typeOfData),
        .valid (valid),
        .data (dataFromInput),
        .col_1 (col_1),
        .col_2 (col_2),
        .col_3 (col_3),
        .col_4 (col_4),
        .row_1 (row_1),
        .row_2 (row_2),
        .row_3 (row_3),
        .row_4 (row_4)
    );
    
    // input control and processing
    
    logic validSync1 = 0;
    logic validSync2 = 0;
    logic validPrev  = 0;

    // valid sync
    // Originally, the number entry tracking state machine considered a number to be "entered" on the falling edge of valid.
    // Implementing the always_ff @(negedge valid) caused clock domain issues and inconsistent behavior in the state variable.
    // This state machine keeps track of when valid has a falling edge while staying synced to the built in CLK.
    
    wire keyReleased = validPrev && !validSync2; // this has to be a wire
    always_ff @(posedge CLK) begin
        validSync1 <= valid;
        validSync2 <= validSync1;
        validPrev  <= validSync2;
    end
   
   
    logic [10:0] currentNumber = 0;
    logic [1:0] digitCount = 0;
    logic [10:0] firstOperand = 0;
    logic [1:0] selectedOp = 0;
    
    logic [2:0] state = 3'b000;

    always_ff @(posedge CLK) begin // number entry tracker - tracks the sequence of number entries so inputs are stored in the right part of memory
        case (state)
        
            3'b000: begin //enter first operand
                if (keyReleased) begin
                    if (typeOfData == 1'b0) begin
                        if (digitCount < 3) begin
                            currentNumber <= currentNumber * 10 + dataFromInput;
                            digitCount <= digitCount + 1;
                        end
                    end
                
                    else if (dataFromInput >= 4'd10 && dataFromInput <= 4'd13 && digitCount != 0) begin // operator entered
                        firstOperand <= currentNumber;
                        selectedOp <= dataFromInput - 4'd10;
                        currentNumber <= 0;
                        digitCount <= 0;
                        state <= 3'b001;
                    end
                end
            end

            3'b001: begin //write first operand to memory
                state <= 3'b010;
            end

            3'b010: begin
                state <= 3'b011; //write operator to memory
            end

            3'b011: begin //enter second operand
                if (keyReleased) begin
                    if (typeOfData == 1'b0) begin
                        if (digitCount < 3) begin
                            currentNumber <= currentNumber * 10 + dataFromInput;
                            digitCount <= digitCount + 1;
                        end
                    end

                    else if (dataFromInput == 4'd15 && digitCount != 0) begin // equals entered
                        state <= 3'b100;
                    end
                end
            end
        
            3'b100: begin //write second operand to memory
                state <= 3'b101;
            end
        
            3'b101: begin //write ALU result to display
                currentNumber <= 0;
                digitCount <= 0;
                state <= 3'b110;
            end

            3'b110: begin //enable display
                if (keyReleased && typeOfData == 1'b0) begin
                    currentNumber <= dataFromInput;
                    digitCount <= 1;
                    state <= 3'b000;
                end
            end

            default: begin
                state <= 3'b000;
            end

        endcase
    end

    always_comb begin // execute actions based on the state of the FSM above
        enableWrite = 0;
        variable = 0;
        dataIN = 0;

        case (state)

            // store operand A
            3'b001: begin
                variable = 2'b00;
                dataIN = firstOperand;
                enableWrite = 1;
            end

            // store operator
            3'b010: begin
                variable = 2'b10;
                dataIN = {9'b0, selectedOp};
                enableWrite = 1;
            end

            // store operand B
            3'b100: begin
                variable = 2'b01;
                dataIN = currentNumber;
                enableWrite = 1;
            end

            // store ALU result
            3'b101: begin
                variable = 2'b11;
                enableWrite = 1;
            end

            default: begin
                enableWrite = 0;
            end

    endcase
end

      
assign display = outputReady ? display_wire : {1'b0, currentNumber}; // display the current number as it's typed (normal, non debug)

//assign display = 12'd246; // debug statement to test display wiring
//assign display = {1'b0, currentNumber}; //debug statement to test for bouncing
//assign display = {8'b0, dataFromInput}; //debug statement that shows raw input stream


assign outputReady = (state == 3'b110);
    
endmodule
