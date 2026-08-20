// reset interface
interface reset_intf(
   input  wire  clock,
   output logic reset
);

   clocking drv_cb @(posedge clock);
      output reset;
   endclocking
   modport drv(clocking drv_cb, input clock);

   clocking rcv_cb @(posedge clock);
      input reset;
   endclocking
   modport rcv(clocking rcv_cb, input clock);

endinterface : reset_intf


// input interface - toate semnalele dintre DUT si TB
interface input_intf(
   input  wire        clock,
   output bit         packet_valid,
   output bit  [7:0]  data,
   input  bit         ready,
   input  bit         err,
   input  bit         busy,
   input  bit         suspend_data_in,
   input  bit  [7:0]  rdata
);

   
   clocking drv_cb @(negedge clock);
      output packet_valid;
      output data;
   endclocking
   modport drv(clocking drv_cb, input clock);

   clocking rcv_cb @(negedge clock);
      input packet_valid;
      input data;
      input ready;
      input err;
      input busy;
      input suspend_data_in;
      input rdata;
   endclocking
   modport rcv(clocking rcv_cb, input clock);

endinterface : input_intf
