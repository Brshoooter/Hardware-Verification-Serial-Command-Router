`include "svbt_include.sv"

constraint svbt_packet::keep_flag_mid_drop_1 { flag_mid_drop == 1; }
constraint svbt_packet::keep_length_fixed    { length inside {[2:8]}; }

program test;
   svbt_environment env;
   initial begin
      env = new(15, "Environment", 25);
      // dezactivam constraint-ul default
      env.data_in_generator.curent_packet.keep_flag_mid_drop_0.constraint_mode(0);
      env.run();
   end
endprogram
