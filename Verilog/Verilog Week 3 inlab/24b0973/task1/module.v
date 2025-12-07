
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

