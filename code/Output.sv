`timescale 1ns / 1ps

module Output(
    input logic [11:0] fromMem,
    input CLK,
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
    output logic C6
    );
    
    initial begin
        A0 = 1;
        A1 = 1;
        A2 = 1;
        A3 = 1;
        C0 = 1;
        C1 = 1;
        C2 = 1;
        C3 = 1;
        C4 = 1;
        C5 = 1;
        C6 = 1;
    end
    
    logic [11:0] magnitude;
    bit isNegative;
    bit [3:0] hundreds;
    bit [3:0] tens;
    bit [3:0] ones; 
    
    logic adjCLK = 0;
    int counter = 4'b0000;
    
    always_ff @ (posedge CLK) begin // clock adjuster --> slow the 100Mhz internal clock down to 1kHz
        counter = counter + 1;
        if (counter == 99999) begin // I tried to make this a case statement but it makes more sense as an if/elif
            adjCLK = 1;
        end else if (counter >= 100000) begin
            adjCLK = 0;
            counter = 0;
        end else begin
            ;
        end
    end
    
    always_comb begin

        // Extract the sign bit
        isNegative = fromMem[11];

        // Convert two's complement to absolute magnitude
        if (isNegative)
            magnitude = (~fromMem) + 12'd1;
        else
            magnitude = fromMem;

        // Extract decimal digits
        hundreds = (magnitude / 100) % 10;
        tens     = (magnitude / 10) % 10;
        ones     = magnitude % 10;

    end
    
    logic [3:0] state = 4'b1111;
    
    always_ff @ (posedge adjCLK) begin
    
        state = state + 1; //increment once per clock edge
    
        case (state) // world's most painful case statement
    
        // state 0000 - turn on the first display and display a negative sign if necessary
        4'b0000 : begin
            A0 = 0;
            case (isNegative)
                1: C6 = 0;
                default : C6 = 1;
            endcase
        end
    
        // state 0001 - wait
        4'b0001: ;
    
        // state 0010 - turn off anode 0
        4'b0010: begin
            A0 = 1; 
            C6 = 1;
        end
        
        // state 0011 - wait
        4'b0011: ;
        
        // state 0100 - turn on second display and show hundreds place
        4'b0100: begin
            A1 = 0;
            case (hundreds)
                4'b0000: begin //0
                   C0 = 0;
                   C1 = 0;
                   C2 = 0;
                   C3 = 0;
                   C4 = 0;
                   C5 = 0; 
                   C6 = 1;
                end
                4'b0001: begin //1
                    C0 = 1;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
                4'b0010: begin //2
                    C0 = 0;
                    C1 = 0;
                    C2 = 1;
                    C3 = 0;
                    C4 = 0;
                    C5 = 1;
                    C6 = 0;
                end
                4'b0011: begin //3
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 1;
                    C6 = 0;
                end
                4'b0100: begin //4
                    C0 = 1;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0101: begin //5
                    C0 = 0;
                    C1 = 1;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0110: begin //6
                    C0 = 0;
                    C1 = 1;
                    C2 = 0;
                    C3 = 0;
                    C4 = 0;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0111: begin //7
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
                4'b1000: begin //8
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 0;
                    C5 = 0;
                    C6 = 0;
                end
                4'b1001: begin //9
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                default: begin // turn off the display in case of some broken value
                    A1 = 1;
                    C0 = 1;
                    C1 = 1;
                    C2 = 1;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
            endcase
        end
        
        // state 0101 - wait
        4'b0101: ;
        
        // state 0110 - turn anode 1 off
        4'b0110: begin
            A1 = 1;
            C0 = 1;
            C1 = 1;
            C2 = 1;
            C3 = 1;
            C4 = 1;
            C5 = 1;
            C6 = 1;
        end
        
        // state 0111 - wait
        4'b0111: ;
        
        // state 1000 - turn on third display and show tens place
        4'b1000: begin
        A2 = 0;
        case (tens)
                4'b0000: begin //0
                   C0 = 0;
                   C1 = 0;
                   C2 = 0;
                   C3 = 0;
                   C4 = 0;
                   C5 = 0; 
                   C6 = 1;
                end
                4'b0001: begin //1
                    C0 = 1;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
                4'b0010: begin //2
                    C0 = 0;
                    C1 = 0;
                    C2 = 1;
                    C3 = 0;
                    C4 = 0;
                    C5 = 1;
                    C6 = 0;
                end
                4'b0011: begin //3
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 1;
                    C6 = 0;
                end
                4'b0100: begin //4
                    C0 = 1;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0101: begin //5
                    C0 = 0;
                    C1 = 1;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0110: begin //6
                    C0 = 0;
                    C1 = 1;
                    C2 = 0;
                    C3 = 0;
                    C4 = 0;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0111: begin //7
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
                4'b1000: begin //8
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 0;
                    C5 = 0;
                    C6 = 0;
                end
                4'b1001: begin //9
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                default: begin // turn off the display in case of some broken value
                    A2 = 1;
                    C0 = 1;
                    C1 = 1;
                    C2 = 1;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
            endcase
        end
        
        // state 1001 - wait
        4'b1001: ;
        
        // state 1010 - turn off third display
        4'b1010: begin
            A2 = 1;
            C0 = 1;
            C1 = 1;
            C2 = 1;
            C3 = 1;
            C4 = 1;
            C5 = 1;
            C6 = 1;
        end
        
        // state 1011 - wait
        4'b1011: ;
        
        // state 1100 - turn on the fourth display and show the ones place
        4'b1100: begin
            A3 = 0;
            case (ones)
                4'b0000: begin //0
                   C0 = 0;
                   C1 = 0;
                   C2 = 0;
                   C3 = 0;
                   C4 = 0;
                   C5 = 0; 
                   C6 = 1;
                end
                4'b0001: begin //1
                    C0 = 1;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
                4'b0010: begin //2
                    C0 = 0;
                    C1 = 0;
                    C2 = 1;
                    C3 = 0;
                    C4 = 0;
                    C5 = 1;
                    C6 = 0;
                end
                4'b0011: begin //3
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 1;
                    C6 = 0;
                end
                4'b0100: begin //4
                    C0 = 1;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0101: begin //5
                    C0 = 0;
                    C1 = 1;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0110: begin //6
                    C0 = 0;
                    C1 = 1;
                    C2 = 0;
                    C3 = 0;
                    C4 = 0;
                    C5 = 0;
                    C6 = 0;
                end
                4'b0111: begin //7
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
                4'b1000: begin //8
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 0;
                    C5 = 0;
                    C6 = 0;
                end
                4'b1001: begin //9
                    C0 = 0;
                    C1 = 0;
                    C2 = 0;
                    C3 = 0;
                    C4 = 1;
                    C5 = 0;
                    C6 = 0;
                end
                default: begin // turn off the display in case of some broken value
                    A3 = 1;
                    C0 = 1;
                    C1 = 1;
                    C2 = 1;
                    C3 = 1;
                    C4 = 1;
                    C5 = 1;
                    C6 = 1;
                end
            endcase
        end
        
        // state 1101 - wait
        4'b1101: ;
        
        // state 1110 - turn fourth display off
        4'b1110: begin
            A3 = 1;
            C0 = 1;
            C1 = 1;
            C2 = 1;
            C3 = 1;
            C4 = 1;
            C5 = 1;
            C6 = 1;
        end
        
        // state 1111 - wait
        4'b1111: ;
        
        default: ;
        
        endcase
    end
endmodule

