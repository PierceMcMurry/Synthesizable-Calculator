`timescale 1ns / 1ps

module ALU(
    input logic [1:0] op,
    input logic [10:0] num_1,
    input logic [10:0] num_2,
    output logic signed [11:0] result
    );
    always_comb begin
    
    result = 12'b0;
    
    
    if (op[1] == 0 && op[0] == 0) begin //addition
        result = num_1 + num_2;
    end
    
    
    if (op[1] == 0 && op[0] == 1) begin //subtraction
        result = num_1 - num_2;
    end
    
    
    if (op[1] == 1 && op[0] == 0) begin //multiplication
        result = num_1 * num_2;
    end
    
    
    if (op[1] == 1 && op[0] == 1) begin //division
        result = num_1 / num_2;
    end
    
    
    end
endmodule

