`timescale 1ns/1ps
`default_nettype none
/* verilator lint_off DECLFILENAME */
module arithmetic_logic_unit #(parameter WIDTH = 16)(
    input wire [WIDTH-1:0] a, b,
    input wire [3:0] opcode,
    output reg [WIDTH-1:0] out_num,
    output reg [3:0] status//{overflow, carryout, sign, dividebyzero}
);
//declaring all the opcodes for the alu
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
//case block for the interconnects
//32 bit register in order to store the temporary result of multiplication
reg [2*WIDTH-1:0] mul_temp;
always@(*)begin 
    //making default cases to avoid latch inferrence
    status = 4'b0000;
    mul_temp = 32'h0;
    case(opcode)
    //a and b here are simple 16 bit unsigned integers
    PASS: out_num = a;
    ADD: {status[2], out_num} = a+b;
    SUB: begin
        out_num = a-b;
        status[1] = out_num[WIDTH-1];
    end
    DIV: begin 
        if(b==0) begin
            status[0] = 1'b1;
            out_num = 16'hffff;
        end
        else out_num = a/b;
    end
    MUL: begin 
        mul_temp = a*b;
        out_num = mul_temp[WIDTH-1:0];
        status[3] = |mul_temp[2*WIDTH-1:WIDTH];
    end
    REM: out_num = a%b;
    COM: begin 
        if(a==b) out_num = 16'd1;
        else if(a>b) out_num = 16'd2;
        else out_num = 16'd3;
    end
    RS_B: out_num = a>>b;
    LS_B: out_num = a<<b;
    NOT: out_num = ~a;
    OR: out_num = a|b;
    AND: out_num = a&b;
    XOR: out_num = a^b;
    XNOR: out_num = a~^b;
    ARS: out_num = a>>>b;
    CLR: out_num = a&~a;
    endcase
end
endmodule
