`include "svbt_response.sv"
`include "svbt_data_in_generator.sv"
`include "svbt_data_in_bfm.sv"
`include "svbt_reset_bfm.sv"
`include "svbt_data_in_monitor.sv"
`include "svbt_response_monitor.sv"
`include "svbt_scoreboard.sv"
`include "svbt_base_unit.sv"


class svbt_environment extends svbt_base_unit;

   int number_of_packets;

   svbt_base_unit units[$];

   svbt_packet_channel   packet_mbox;    // generator -> data-in bfm
   svbt_packet_channel   data_in_mbox;   // data-in monitor -> scoreboard
   svbt_response_channel response_mbox;  // response monitor -> scoreboard

   svbt_reset_bfm           reset_bfm;
   svbt_data_in_generator   data_in_generator;
   svbt_data_in_bfm         data_in_bfm;
   svbt_data_in_monitor     data_in_monitor;
   svbt_response_monitor    response_monitor;
   svbt_scoreboard          scbd;

   int counter   = 0;
   int watchdog  = 2000000;

   function new (int unsigned number_of_packets,
                 string name,
                 int id);
      super.new(name, id);
      this.number_of_packets = number_of_packets;

      // reset BFM
      reset_bfm = new(top.reset_intf.drv, "RESET_BFM", 0);
      units.push_back(reset_bfm);

      //data-in generator
      packet_mbox = new();
      data_in_generator = new(packet_mbox,
                              number_of_packets,
                              "DATA_IN_GENERATOR",
                              1);
      units.push_back(data_in_generator);

      //data-in BFM
      data_in_bfm = new(packet_mbox,
                        top.input_intf.drv,
                        top.input_intf.rcv,
                        top.reset_intf.rcv,
                        "DATA_IN_BFM", 2);
      units.push_back(data_in_bfm);

      //data-in monitor
      data_in_mbox = new();
      data_in_monitor = new(top.input_intf.rcv,
                            top.reset_intf.rcv,
                            data_in_mbox,
                            "DATA_IN_MONITOR",
                            3);
      units.push_back(data_in_monitor);

      //response monitor
      response_mbox = new();
      response_monitor = new(top.input_intf.rcv,
                             top.reset_intf.rcv,
                             response_mbox,
                             "RESPONSE_MONITOR",
                             4);
      units.push_back(response_monitor);

      //scoreboard
      scbd = new("SCOREBOARD",
                 5,
                 data_in_mbox,
                 response_mbox,
                 top.input_intf.rcv);
      units.push_back(scbd);
   endfunction: new
   
   task print_coverage();
      $display("\n=============== FUNCTIONAL COVERAGE ===============");
      $display("packet_cover total : %0.2f %%",
               data_in_monitor.packet_cover.get_inst_coverage());
      $display("===================================================\n");
   endtask: print_coverage

   //watchdog + verificare trecut/picat
   task testend();
      while (1) begin
         if (scbd.total_packets == number_of_packets) begin
            scbd.check_empty();
            this.print_coverage();
            if (scbd.errors) begin
               $display("\n\n\n.............FAILED...............\n\n\n");
               $display("TOTAL NUMBER OF ERRORS: %0d", scbd.errors);
            end
            else
               $display("\n\n\n.............PASSED...............\n\n\n");
            $finish(1);
         end
         else if (counter == watchdog) begin
            scbd.check_empty();
            this.print_coverage();
            $display("Error! Test ended due to watchdog.\n");
            $display("Total number of errors: %0d", scbd.errors);
            $finish(1);
         end
         else begin
            @(posedge top.clock); counter++;
         end
      end
   endtask: testend

   task run();
      // reset prima data
      units[0].run;

      // restul componentelor pornesc in paralel
      for (int i = 1; i < units.size(); i++) begin
         fork
            automatic int k = i;
            begin
               units[k].run();
            end
         join_none
      end

      this.testend();
   endtask: run

endclass: svbt_environment
