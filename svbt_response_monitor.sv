`ifndef SVBT_RESPONSE_MON
`define SVBT_RESPONSE_MON

class svbt_response_monitor extends svbt_base_unit;

   svbt_response curent_response;

   virtual input_intf.rcv smp;
   virtual reset_intf.rcv smp_reset;
   svbt_response_channel response_mbox;
   int rsp_id;

   function new( virtual input_intf.rcv smp,
                 virtual reset_intf.rcv smp_reset,
                 svbt_response_channel response_mbox,
                 string name,
                 int id);
      super.new(name, id);
      this.smp = smp;
      this.smp_reset = smp_reset;
      this.response_mbox = response_mbox;
      rsp_id = 0;
   endfunction : new

   task run();
      @(negedge smp_reset.rcv_cb.reset);

      forever begin
         @(smp.rcv_cb);
         if (smp.rcv_cb.ready || smp.rcv_cb.err) begin
            curent_response = new;
            curent_response.id    = rsp_id;
            curent_response.ready = smp.rcv_cb.ready;
            curent_response.err   = smp.rcv_cb.err;
            curent_response.rdata = smp.rcv_cb.rdata;
            curent_response.display("RESPONSE_MONITOR:");
            response_mbox.put(curent_response);
            rsp_id++;
         end
      end
   endtask : run

endclass: svbt_response_monitor
`endif
