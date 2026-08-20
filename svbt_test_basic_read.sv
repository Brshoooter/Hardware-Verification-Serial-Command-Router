`include "svbt_include.sv"

constraint svbt_packet::keep_cmd_fixed    { cmd inside {2'b00, 2'b01}; }
constraint svbt_packet::keep_length_fixed { length inside {[1:4]}; }

program test;
   svbt_environment env;
   initial begin
      env = new(30, "Environment", 25);
      env.run();
   end
endprogram
