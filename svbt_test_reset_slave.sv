`include "svbt_include.sv"

constraint svbt_packet::keep_cmd_fixed     { cmd == 2'b11; }
constraint svbt_packet::keep_address_fixed { address inside {2'b00, 2'b01, 2'b10}; }
constraint svbt_packet::keep_length_fixed  { length == 1; }

program test;
   svbt_environment env;
   initial begin
      env = new(15, "Environment", 25);
      env.run();
   end
endprogram
