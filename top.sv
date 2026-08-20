module top();

   reg          clock;
   reg          reset;
   reg          packet_valid;
   reg   [7:0]  data;
   wire         ready;
   wire         err;
   wire         busy;
   wire         suspend_data_in;
   wire  [7:0]  rdata;

   router_top dut (
      .clk             (clock),
      .rst             (reset),
      .packet_valid    (packet_valid),
      .data            (data),
      .ready           (ready),
      .err             (err),
      .busy            (busy),
      .suspend_data_in (suspend_data_in),
      .rdata           (rdata)
   );

   reset_intf reset_intf (
      .clock (clock),
      .reset (reset)
   );

   input_intf input_intf (
      .clock           (clock),
      .packet_valid    (packet_valid),
      .data            (data),
      .ready           (ready),
      .err             (err),
      .busy            (busy),
      .suspend_data_in (suspend_data_in),
      .rdata           (rdata)
   );

   initial begin
      clock = 0;
      $display("Begin TOP");
      forever #5 clock = !clock;
   end

   test run_test1();

endmodule
