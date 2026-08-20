`include "svbt_include.sv"

constraint svbt_packet::keep_cmd_fixed    { cmd == 2'b00; }
constraint svbt_packet::keep_length_fixed { length inside {[1:8]}; }

program test;
   svbt_environment env;
   initial begin
      env = new(15, "Environment", 25);
      env.run();
   end
endprogram
