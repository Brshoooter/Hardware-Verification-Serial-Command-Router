`ifndef SVBT_RESPONSE
`define SVBT_RESPONSE

class svbt_response;

   int       id;
   bit       ready;
   bit       err;
   bit [7:0] rdata;

   function void display(input string prefix);
      $display("[%0t] %s : rsp ID: %0d ready: %b err: %b rdata: h'%0h",
               $time, prefix, id, ready, err, rdata);
   endfunction: display

endclass: svbt_response

typedef mailbox #(svbt_response) svbt_response_channel;

`endif
