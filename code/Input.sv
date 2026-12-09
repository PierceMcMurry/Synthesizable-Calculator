`timescale 1ns / 1ps

module Input(
    input CLK,
    output logic typeOfData, // zero corresponds to a number, one corresponds to an operator
    output logic valid,
    output logic [3:0] data,
    
    //assignable pins
    input logic col_1,
    input logic col_2,
    input logic col_3,
    input logic col_4,
    output logic row_1,
    output logic row_2,
    output logic row_3,
    output logic row_4
    );
    
    initial begin //initial states
        row_1 = 0;
        row_2 = 0;
        row_3 = 0;
        row_4 = 0;
        typeOfData = 0;
        valid = 0;
    end
    
    logic adjCLK = 0;
    int counter = 4'b0000;
    
    always_ff @ (posedge CLK) begin // clock adjuster --> slow the 100Mhz internal clock down to 3kHz
        counter = counter + 1;
        if (counter == 33333) begin 
            adjCLK = 1;
        end else if (counter >= 33334) begin
            adjCLK = 0;
            counter = 0;
        end else begin
            ;
        end
    end
    
    int state = 4'b0000;
    
    always_ff @ (posedge adjCLK) begin // this state machine defines how we will scan the keypad for key presses and latch into a state if a key press is detected (operates at the adjusted 3kHz clock)
        
        case (state)
// Scanning states
//////////////////////////////////////
            // state 0000 - wait
            4'b0000: begin
                row_4 = 0; 
                row_1 = 1;
                state = state + 1;
            end
            
            // state 0001 - sample row 1
            4'b0001: begin
                state = state + 1;
                case (col_1)
                    1'b1: state = 4'b1000; // 1 is pressed
                endcase
                case (col_2)
                    1'b1: state = 4'b1000; // 2 is pressed
                endcase
                case (col_3)
                    1'b1: state = 4'b1000; // 3 is pressed
                endcase
                case (col_4)
                    1'b1: state = 4'b1000; // A is pressed
                endcase
            end
            
            // state 0010 - wait
            4'b0010: begin
                row_1 = 0;
                row_2 = 1;
                state = state + 1;
            end
            
            // state 0011 - sample row 2
            4'b0011: begin
                state = state + 1;
                case (col_1)
                    1'b1: state = 4'b1001; // 4 is pressed
                endcase
                case (col_2)
                    1'b1: state = 4'b1001; // 5 is pressed
                endcase
                case (col_3)
                    1'b1: state = 4'b1001; // 6 is pressed
                endcase
                case (col_4)
                    1'b1: state = 4'b1001; // B is pressed
                endcase
            end
            
            // state 0100 - wait
            4'b0100: begin
                row_2 = 0;
                row_3 = 1;
                state = state + 1;
            end
            
            // state 0101 - sample row 3
            4'b0101: begin
                state = state + 1;
                case (col_1)
                    1'b1: state = 4'b1010; // 7 is pressed
                endcase
                case (col_2)
                    1'b1: state = 4'b1010; // 8 is pressed
                endcase
                case (col_3)
                    1'b1: state = 4'b1010; // 9 is pressed
                endcase
                case (col_4)
                    1'b1: state = 4'b1010; // C is pressed
                endcase
            end
            
            // state 0110 - wait
             4'b0110: begin
                row_3 = 0;
                row_4 = 1;
                state = state + 1;
             end
             
             // state 0111 - sample row 4
             4'b0111: begin
                state = 4'b0000; // wrap back to the original state after execution
                case (col_1)
                    1'b1: state = 4'b1011; // * is pressed
                endcase
                case (col_2)
                    1'b1: state = 4'b1011; // 0 is pressed
                endcase
                case (col_3)
                    1'b1: state = 4'b1011; // # is pressed
                endcase
                case (col_4)
                    1'b1: state = 4'b1011; // D is pressed
                endcase
             end
//////////////////////////////////////
// Latch States

            4'b1000: begin // row 1 pressed
                if (!(col_1 || col_2 || col_3 || col_4)) begin
                    valid = 1'b0;
                    state = 4'b0010;
                end
                
                case (col_1)
                    1'b1: begin
                        data = 4'b0001; // corresponds to 1
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_2)
                    1'b1: begin 
                        data = 4'b0010; // corresponds to 2
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_3)
                    1'b1: begin
                        data = 4'b0011; // corresponds to 3
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_4)
                    1'b1: begin
                        data = 4'b1010; // corresponds to A (decimal 10) - addition operator
                        typeOfData = 1;
                        valid = 1'b1;
                    end
                endcase
                
            end
            
            4'b1001: begin // row 2 pressed
                if (!(col_1 || col_2 || col_3 || col_4)) begin
                    valid = 1'b0;
                    state = 4'b0100;
                end
                
                case (col_1)
                    1'b1: begin
                        data = 4'b0100; // corresponds to 4
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_2)
                    1'b1: begin
                        data = 4'b0101; // corresponds to 5
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_3)
                    1'b1: begin
                        data = 4'b0110; // corresponds to 6
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_4)
                    1'b1: begin
                        data = 4'b1011; // corresponds to B (decimal 11) - subtraction operator
                        typeOfData = 1;
                        valid = 1'b1;
                    end
                endcase
                
            end
            
            4'b1010: begin // row 3 pressed
                if (!(col_1 || col_2 || col_3 || col_4)) begin
                    valid = 1'b0;
                    state = 4'b0110;
                end
                    
                case (col_1)
                    1'b1: begin
                        data = 4'b0111; // corresponds to 7
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_2)
                    1'b1: begin
                        data = 4'b1000; // corresponds to 8
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_3)
                    1'b1: begin
                        data = 4'b1001; // corresponds to 9
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_4)
                    1'b1: begin
                        data = 4'b1100; // corresponds to C (decimal 12) - multiplication operator
                        typeOfData = 1;
                        valid = 1'b1;
                    end
                endcase    
                    
                end
            
                
            
            
            4'b1011: begin // row 4 pressed
                if (!(col_1 || col_2 || col_3 || col_4)) begin
                    valid = 1'b0;
                    state = 4'b0000;
                end
                
                case (col_1)
                    1'b1: begin
                        data = 4'b0000; // corresponds to * (decimal 14) - unused, so this will just act like another zero
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_2)
                    1'b1: begin
                        data = 4'b0000; // corresponds to 0
                        typeOfData = 0;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_3)
                    1'b1: begin
                        data = 4'b1111; // corresponds to # (decimal 15) - this will be our equal sign
                        typeOfData = 1;
                        valid = 1'b1;
                    end
                endcase
                
                case (col_4)
                    1'b1: begin
                        data = 4'b1101; // corresponds to D (decimal 13) - division operator
                        typeOfData = 1;
                        valid = 1'b1;
                    end
                endcase
                
            end

            default: state = 4'b0000; // if the FSM somehow ends up in an undefined state, return to state 0000
        endcase
    end
    
    
    
    
endmodule
