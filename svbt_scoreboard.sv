`ifndef SVBT_SCOREBOARD
`define SVBT_SCOREBOARD

class svbt_scoreboard extends svbt_base_unit;

   // mailbox-urile de la cele 2 monitoare
   svbt_packet_channel   drv2scbd;
   svbt_response_channel rcv2scbd;

   //starea interna a celor 3 sclavi
   bit [7:0] reg_model  [3];
   bit       lock_model [3];

   int total_packets, errors;

   virtual input_intf.rcv smp_rcv;

   function new(string name, int id,
                svbt_packet_channel   drv2scbd,
                svbt_response_channel rcv2scbd,
                virtual input_intf.rcv smp_rcv);
      super.new(name, id);
      this.drv2scbd = drv2scbd;
      this.rcv2scbd = rcv2scbd;
      this.smp_rcv  = smp_rcv;
      foreach (reg_model[i])  reg_model[i]  = 8'h00;
      foreach (lock_model[i]) lock_model[i] = 1'b0;
   endfunction

   task run();
      forever check_packets();
   endtask : run

   task check_packets();
      svbt_packet drv_packet;
      svbt_response rsp;
      bit exp_ready, exp_err;
      bit [7:0] exp_rdata;

      if (drv2scbd.try_get(drv_packet)) begin
         compute_expected(drv_packet, exp_ready, exp_err, exp_rdata);

         //asteptam raspunsul corespunzator
         rcv2scbd.get(rsp);

         $display("[%0t] %s: Comparing packet ID %0d vs response ID %0d",
                  $time, super.name, drv_packet.id, rsp.id);

         if (rsp.ready !== exp_ready) begin
            $display("[%0t] %s: **ERROR** READY mismatch: exp=%b got=%b (pkt id %0d)",
                     $time, super.name, exp_ready, rsp.ready, drv_packet.id);
            errors++;
         end

         if (rsp.err !== exp_err) begin
            $display("[%0t] %s: **ERROR** ERR mismatch: exp=%b got=%b (pkt id %0d)",
                     $time, super.name, exp_err, rsp.err, drv_packet.id);
            errors++;
         end

         //verificare daca avem comanda read
         if (exp_ready && (drv_packet.cmd == 2'b01)) begin
            if (rsp.rdata !== exp_rdata) begin
               $display("[%0t] %s: **ERROR** RDATA mismatch: exp=h'%0h got=h'%0h (pkt id %0d)",
                        $time, super.name, exp_rdata, rsp.rdata, drv_packet.id);
               errors++;
            end
         end

         total_packets++;
      end
      @(smp_rcv.rcv_cb);
   endtask : check_packets

   task compute_expected(svbt_packet p,
                         output bit exp_ready,
                         output bit exp_err,
                         output bit [7:0] exp_rdata);
      bit [7:0]  correct_parity;
      bit        parity_bad;
      bit        addr3_illegal;
      bit        mid_drop;

      exp_ready = 1'b0;
      exp_err   = 1'b0;
      exp_rdata = 8'h00;

      correct_parity = p.compute_parity();
      parity_bad     = (correct_parity !== p.parity);
      addr3_illegal  = (p.cmd !== 2'b11) && (p.address === 2'b11);
      mid_drop       = p.flag_mid_drop;

      if (mid_drop || parity_bad || addr3_illegal) begin
         exp_err   = 1'b1;
         exp_ready = 1'b0;
         return;
      end

      exp_ready = 1'b1;

      case (p.cmd)
         2'b00: begin // write
            if (!lock_model[p.address]) begin
               bit [7:0] x = 8'h00;
               foreach (p.data[i]) x ^= p.data[i];
               reg_model[p.address] = x;
            end
         end

         2'b01: begin // read
            exp_rdata = reg_model[p.address];
         end

         2'b10: begin // increment
            if (!lock_model[p.address]) begin
               reg_model[p.address] = reg_model[p.address] + p.data[p.data.size()-1];
            end
         end

         2'b11: begin // special
            if (p.address === 2'b11) begin
               bit [1:0] target = p.data[0][1:0];
               if (target !== 2'b11) begin // slave 0,1,2
                  if (p.data[0][7:6] === 2'b00)      lock_model[target] = 1'b1; // lock
                  else if (p.data[0][7:6] === 2'b01) lock_model[target] = 1'b0; // unlock
               end
            end
            else begin
               // reset_slave
               reg_model[p.address]  = 8'h00;
               lock_model[p.address] = 1'b0;
            end
         end
      endcase
   endtask : compute_expected

   task check_empty();
      if (drv2scbd.num()) begin
         $display("[%0t] %s: **ERROR** Input mailbox not empty at test end.", $time, super.name);
         errors++;
      end
      if (rcv2scbd.num()) begin
         $display("[%0t] %s: **ERROR** Response mailbox not empty at test end.", $time, super.name);
         errors++;
      end
   endtask : check_empty

endclass : svbt_scoreboard
`endif
