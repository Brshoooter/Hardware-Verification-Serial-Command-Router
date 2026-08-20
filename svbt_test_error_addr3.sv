`include "svbt_include.sv"

constraint svbt_packet::keep_cmd_fixed     { cmd inside {2'b00, 2'b01, 2'b10}; }
constraint svbt_packet::keep_address_fixed { address == 2'b11; }
constraint svbt_packet::keep_length_fixed  { length inside {[1:3]}; }

program test;
   svbt_environment env;
   initial begin
      env = new(15, "Environment", 25);
      // dezactivam restrictia keep_address
      env.data_in_generator.curent_packet.keep_address.constraint_mode(0);
      env.run();
   end
endprogram
