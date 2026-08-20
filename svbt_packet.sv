typedef enum { SMALL, MEDIUM, LARGE } packet_length;

class svbt_packet;

   int id;

   rand bit[1:0] cmd;
   constraint keep_cmd_fixed;

   rand bit[1:0] address;
   // daca cmd ia o valoare diferita de 3 address este obligat sa aiba valoarea diferita de 3
   constraint keep_address { (cmd != 2'b11) -> (address != 2'b11); }
   constraint keep_address_fixed;

   rand bit[3:0] length;
   constraint keep_length { length inside {[1:15]}; }
   constraint keep_length_fixed;

   rand bit[7:0] data [$];
   constraint order { solve length before data; }
   constraint keep_data_size { data.size() == length; }

   bit[7:0] parity;

   //add a rand bit 'flag_mismatched_parity' to control the good/bad parity generation
   //add constraints for this field
   rand bit flag_mismatched_parity;
   constraint keep_flag_mismatched_parity_0 { flag_mismatched_parity == 0; }
   constraint keep_flag_mismatched_parity_1;

   // flag nou similar cu 'flag_mismatched_parity' pentru mid-packet drop al lui packet_valid
   rand bit flag_mid_drop;
   constraint keep_flag_mid_drop_0 { flag_mid_drop == 0; }
   constraint keep_flag_mid_drop_1;

   rand int delay;
   constraint keep_delay { delay inside {[1:10]}; }
   constraint keep_delay_fixed;
   
   //constrangere pentru bug gasit
   constraint avoid_known_bug;

   rand packet_length pkt_length;
   constraint keep_pkt_length;
   constraint packet_length_c {
      (length == 1) -> pkt_length == SMALL;
      (length inside {[2:5]}) -> pkt_length == MEDIUM;
      (length > 5) -> pkt_length == LARGE;
   }


   function void post_randomize();
      //take 'flag_mismatched_parity' when computing the parity
      //parity = compute_parity();
      parity = compute_parity() + flag_mismatched_parity;
   endfunction : post_randomize

   function svbt_packet copy();
      copy = new();
      copy.id = this.id;
      copy.cmd = this.cmd;
      copy.address = this.address;
      copy.length = this.length;
      foreach (this.data[i])
         copy.data.push_back(this.data[i]);
      copy.parity = this.parity;
      copy.flag_mismatched_parity = this.flag_mismatched_parity;
      copy.flag_mid_drop = this.flag_mid_drop;
      copy.delay = this.delay;
      copy.pkt_length = this.pkt_length;
   endfunction : copy

   function void display(input string prefix);
      string str, ddata = "";
      foreach(this.data[i]) begin
         str.hextoa(data[i]);
         ddata = { ddata, " h'", str };
      end
      $display("[%0t] %s : packet ID: %0d cmd: %b address: %b length: %0d payload: %s\
      parity: %0h delay: %0d", $time, prefix, id, cmd, address, length, ddata,
      parity, delay);
   endfunction : display

   function bit[7:0] compute_parity();
      //concateneaza bitii
      compute_parity = {cmd, address, length};
      foreach(data[i])
         compute_parity ^= data[i];
   endfunction : compute_parity

endclass : svbt_packet

typedef mailbox #(svbt_packet) svbt_packet_channel;
