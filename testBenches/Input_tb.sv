`timescale 1ns / 1ps


module Input_tb;

    //inputs
    logic col_1 = 0;
    logic col_2 = 0;
    logic col_3 = 0;
    logic col_4 = 0;
    logic CLK;
    
    //outputs
    logic row_1;
    logic row_2;
    logic row_3;
    logic row_4;
    logic typeOfData;
    logic valid;
    logic [3:0] data;
    
    Input dut (.CLK(CLK), .typeOfData(typeOfData), .valid(valid), .data(data), .col_1(col_1), .col_2(col_2), .col_3(col_3), .col_4(col_4), .row_1(row_1), .row_2(row_2), .row_3(row_3), .row_4(row_4) );

    initial begin
    // note: it should take 330 microseconds for the main state machine to transition between states
    
        for (int i = 0; i < 165000; i++) begin // run the clock 330 microseconds s.t. the state machine scans row_2
            CLK = 0;
            #5;
            CLK = 1;
            #5;
        end
        
        CLK = 0;
        col_1 = 1;
        
        for (int i = 0; i < 330000; i++) begin // run the clock a bunch more
            CLK = 0;
            #5;
            CLK = 1;
            #5;
        end
        
        CLK = 0;
        col_1 = 0;

        for (int i = 0; i < 500000; i++) begin // run the clock a bunch more
            CLK = 0;
            #5;
            CLK = 1;
            #5;
        end

        $finish;
    end
endmodule
