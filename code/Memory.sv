`timescale 1ns / 1ps

module Memory(
    input logic CLK,
    input logic [1:0] variable,
    input logic signed [11:0] dataIN,
    input logic enableWrite,
    output logic [10:0] A,
    output logic [10:0] B,
    output logic [1:0] OP,
    output logic signed [11:0] DISP
    );
    
    always_ff @ (posedge CLK) begin
        if (enableWrite == 1) begin // write mode
           
            if (variable == 2'b00) begin //write to A
                A <= dataIN;
            end
            if (variable == 2'b01) begin //write to B
                B <= dataIN;
            end
            if (variable == 2'b10) begin //write to operator
                OP <= dataIN;
            end
            if (variable == 2'b11) begin //write to display
                DISP <= dataIN;
            end       
            
        end // reading is implicitly handled - outputs remain the same as they were before the clock pulse if enable = 0
    end
    
endmodule
