`timescale 1ns/1ps
`default_nettype none

module testbench;

//defining all the opcodes from the alu into the testbench
localparam PASS = 4'd0, 
    ADD = 4'd1,
    SUB = 4'd2, 
    DIV = 4'd3, 
    MUL = 4'd4, 
    REM = 4'd5, 
    COM = 4'd6, 
    RS_B = 4'd7, 
    LS_B = 4'd8, 
    NOT = 4'd9, 
    OR = 4'd10,
    AND = 4'd11, 
    XOR = 4'd12, 
    XNOR = 4'd13, 
    ARS = 4'd14, 
    CLR = 4'd15;

reg [15:0] a_tb, b_tb;
reg [3:0] opcode_tb;
reg isequal;
wire [15:0] num;
wire [3:0] status;
 
arithmetic_logic_unit DUT(
    .a(a_tb),
    .b(b_tb),
    .opcode(opcode_tb),
    .out_num(num),
    .status(status)
);

initial begin 
    $display("testbench for a user-configuable arithmetic logic unit");
end

always #32 begin 
    //using randomly generated values to input into the alu
    a_tb = $urandom_range(0,65535);
    b_tb = $urandom_range(0,65535);
end

integer i;
initial begin 
    //2 lines of code needed for iverilog and gtkwave simulation
    $dumpfile("sim.vcd");
    $dumpvars(0,testbench);

    //testing the alu 100-times to verify its output by using every single opcode possible 
    repeat(100) begin 
    for(i=0;i<16;i=i+1)begin 
    opcode_tb = i;
    #2 case(opcode_tb)
    PASS: isequal = (a_tb==num);
    ADD: isequal = (a_tb+b_tb==num);
    SUB: isequal = (num == a_tb-b_tb);
    DIV: begin 
        if(b_tb==0) isequal = (status[0] == 1'b1 && num == 16'hffff);
        else isequal = (num == a_tb/b_tb);
    end
    MUL: isequal = (num==((a_tb*b_tb)&16'hffff));
    REM: isequal = (num==a_tb%b_tb);
    COM: begin 
        if(a_tb==b_tb) isequal = (num == 16'd1);
        else if(a_tb>b_tb) isequal = (num == 16'd2);
        else isequal = (num == 16'd3);
    end
    RS_B: isequal = (num == a_tb>>b_tb);
    LS_B: isequal = (num == a_tb<<b_tb);
    NOT: isequal = (num == ~a_tb);
    OR: isequal = (num == (a_tb|b_tb));
    AND: isequal = (num == (a_tb&b_tb));
    XOR: isequal = (num == (a_tb^b_tb));
    XNOR: isequal = (num == (a_tb~^b_tb));
    ARS: isequal = (num == a_tb>>>b_tb);
    CLR: isequal = (num == 16'd0);
    endcase
    //prints message in console only if the input is wrong and prints output correct otherwise
    if(!isequal) $display($time, " at this time, a = %d, b = %d, status = %b, output = %d, while the operation was %b is wrong",a_tb, b_tb, status, num, opcode_tb);
    else $display("output correct");
    end
    end
    $finish;
end
endmodule