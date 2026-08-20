`include "svbt_include.sv"

//constraint svbt_packet::avoid_known_bug { (cmd == 2'b11 && address == 2'b11) -> (data[0][1:0] != 2'b11); }


program test;
   svbt_environment env;
   initial begin
      env = new(100, "Environment", 7);
      env.run();
   end
endprogram
