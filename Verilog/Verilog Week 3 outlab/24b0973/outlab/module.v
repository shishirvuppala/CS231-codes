module Encrypt(
    input [63:0]  plaintext  ,
    input [63:0]  secretKey  ,
    output [63:0] ciphertext 
);

    wire[63:0] states [0:10];
    wire[63:0] keys [0:10];

    AddRoundKey adr2(plaintext,keys[0],states[0]);

    assign keys[0] = secretKey;

    genvar i;
    generate
        for(i = 0; i < 10 ;i=i+1) begin
            NextKey nk(keys[i],keys[i+1]);
            Round r(states[i],keys[i+1],states[i+1]);
        end
    endgenerate

    assign ciphertext = states[10];
endmodule

module Round(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    wire[63:0] a;
    
    genvar i;
    generate
        for(i=0;i<16;i=i+1) begin
            SBox s(currentState[4*i+3:4*i],a[4*i+3:4*i]);
        end
    endgenerate

    wire[63:0] b;

    ShiftRows sr(a,b);

    AddRoundKey ard(b,roundKey,nextState);

endmodule

module SBox(
    input [3:0]in ,
    output [3:0]out
);
    wire x,y,z,w;
    assign x = in[3];
    assign y = in[2];
    assign z = in[1];
    assign w = in[0];
// Fill SBox logic here
    assign out[3] = (~z)&(x^y^w) | (x&z&w) | (~x&y&z);
    assign out[2] = (~x)&(~z)&(~w) | x&(y^z) | (~x)&z&(y^w);
    assign out[1] = (~z)&w | (~y)&(~z)&(~w) | (z)&(~w)&(x^y);
    assign out[0] = y&(~w) | (~x)&(~z)&w | x&y&z&w | x&(~y)&z&(~w);
endmodule



module NextKey(
    input  [63:0] currentKey,
    output [63:0] nextKey
);
    assign nextKey = {currentKey[59:0], currentKey[63:60]};

endmodule

module ShiftRows(
    input  [63:0] currentState ,
    output [63:0] nextState    
);
    // Fill shift row logic here
    //assign nextState[63:60] = currentState[63:60];
    //assign nextState[59:56] = currentState[59:56];
    //assign nextState[55:52] = currentState[55:52];
    //assign nextState[51:48] = currentState[51:48];

    //assign nextState[47:44] = currentState[35:32];
    //assign nextState[43:40] = currentState[47:44];
    //assign nextState[39:36] = currentState[43:40];
    //assign nextState[35:32] = currentState[39:36];

    //assign nextState[31:28] = currentState[23:20];
    //assign nextState[27:24] = currentState[19:16];
    //assign nextState[23:20] = currentState[31:28];
    //assign nextState[19:16] = currentState[27:24];

    //assign nextState[15:12] = currentState[11:8];
    //assign nextState[11:8] = currentState[7:4];
    //assign nextState[7:4] = currentState[3:0];
    //assign nextState[3:0] = currentState[15:12];

    
    assign nextState[59:48] = currentState[63:52];
    assign nextState[63:60] = currentState[51:48];

    assign nextState[47:40] = currentState[39:32];
    assign nextState[39:32] = currentState[47:40];
    
    assign nextState[19:16] = currentState[31:28];
    assign nextState[31:20] = currentState[27:16];

    assign nextState[15:0] = currentState[15:0]; 

endmodule

module AddRoundKey(
    input  [63:0] currentState ,
    input  [63:0] roundKey     ,
    output [63:0] nextState    
);
    assign nextState = currentState ^ roundKey;
endmodule
