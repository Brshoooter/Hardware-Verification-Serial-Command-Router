`ifndef SVBT_DATA_IN_MON
`define SVBT_DATA_IN_MON

class svbt_data_in_monitor extends svbt_base_unit;

   svbt_packet curent_packet;

   virtual input_intf.rcv smp;
   virtual reset_intf.rcv smp_reset;
   svbt_packet_channel packet_mbox;
   int pkt_id;
   event ended;

   covergroup packet_cover @(ended);
      cp_cmd: coverpoint curent_packet.cmd {
         bins write_cmd  = { 2'b00 };
         bins read_cmd   = { 2'b01 };
         bins inc_cmd    = { 2'b10 };
         bins spec_cmd   = { 2'b11 };
      }
      cp_addr: coverpoint curent_packet.address {
         bins slave0  = { 2'b00 };
         bins slave1  = { 2'b01 };
         bins slave2  = { 2'b10 };
         bins addr3   = { 2'b11 };
      }
      cp_length: coverpoint curent_packet.length {
         bins small_len  = { 1 };
         bins medium_len = { [2:5] };
         bins large_len  = { [6:15] };
      }
      cp_mid_drop: coverpoint curent_packet.flag_mid_drop {
         bins clean = { 0 };
         bins drop  = { 1 };
      }
      cp_bad_parity: coverpoint curent_packet.flag_mismatched_parity {
         bins ok  = { 0 };
         bins bad = { 1 };
      }
      cmd_x_addr   : cross cp_cmd, cp_addr;
      cmd_x_length : cross cp_cmd, cp_length;
   endgroup

   function new( virtual input_intf.rcv smp,
                 virtual reset_intf.rcv smp_reset,
                 svbt_packet_channel packet_mbox,
                 string name,
                 int id);
      super.new(name, id);
      this.smp = smp;
      this.smp_reset = smp_reset;
      this.packet_mbox = packet_mbox;
      pkt_id = 0;
      packet_cover = new();
   endfunction : new

   task run();
      @(negedge smp_reset.rcv_cb.reset);

      forever begin
         curent_packet = new;

         if (smp.rcv_cb.packet_valid == 1'b1) begin
            curent_packet.cmd     = smp.rcv_cb.data[7:6];
            curent_packet.address = smp.rcv_cb.data[5:4];
            curent_packet.length  = smp.rcv_cb.data[3:0];

            @(smp.rcv_cb);

            // payload
            for (int i = 0; i < curent_packet.length; i++) begin
               if (smp.rcv_cb.packet_valid == 1'b0) begin
                  curent_packet.flag_mid_drop = 1'b1;
                  break;
               end
               curent_packet.data.push_back(smp.rcv_cb.data);
               @(smp.rcv_cb);
            end

            // parity byte
            if (!curent_packet.flag_mid_drop) begin
               curent_packet.parity = smp.rcv_cb.data;
            end

            curent_packet.id = pkt_id;
            curent_packet.display("DATA_IN_MONITOR:");

            packet_mbox.put(curent_packet);
            pkt_id++;
            -> ended;
         end

         @(smp.rcv_cb);
      end
   endtask : run

endclass: svbt_data_in_monitor
`endif
