`include "svbt_include.sv"

constraint svbt_packet::keep_cmd_fixed    { cmd == 2'b10; }
constraint svbt_packet::keep_length_fixed { length inside {[1:5]}; }

program test;
   svbt_environment env;
   initial begin
      env = new(20, "Environment", 25);
      env.run();
   end
endprogram
