module testEvent;
// create an event 
event eventA;

initial begin 
    fork
        triggerEvent(eventA);
        #10 ->eventA; // trigger the event after a time unit of 10
    join

    
end
// task to monitor the event
task triggerEvent(event eventA);
    $display("[%0t] Waiting for event",$time);
        @eventA;
    $display("[%0t] Event triggered",$time);
endtask

endmodule:testEvent 

// Testing the semaphore
// module testSemaphore;
// semaphore key;
// initial begin 
//     // initialize the key
//     key = new(1);
//     fork
//         personA();
//         personB();
//         #25 personB();
//     join_none
// end
// //1. Task for getting a key
// task getRoom(bit[1:0] id);
//     $display("[%0t] Trying to get room key by %0d",$time,id);
//     key.get(id);
//     $display("[%0t] Key Retrieved Successfully by [%0d]",$time,id);
// endtask:getRoom
// //2. Task for releasing a key
// task putRoom(bit[1:0] id);
//     $display("[%0t] Leaving room by [%0d]", $time,id);
//     key.put(1);
//     $display("[%0t] Room key released succesfully by [%0d]", $time, id );
// endtask:putRoom
// // task for the person A
// task personA();
//     getRoom(1);
//     #20 putRoom(1);
// endtask

// task personB();
//     #5 getRoom(2);
//     #10 putRoom(2);
// endtask

// endmodule:testSemaphore

// mailbox
// Data packet in this environment
class transaction;
   rand bit [7:0] data;

   function display ();
      $display ("[%0t] Data = 0x%0h", $time, data);
   endfunction
endclass

// Generator class - Generate a transaction object and put into mailbox
class generator;
   mailbox mbx;

   function new (mailbox mbx);
      this.mbx = mbx;
   endfunction

   task genData ();
      transaction trns = new ();
      trns.randomize ();
      trns.display ();
      $display ("[%0t] [Generator] Going to put data packet into mailbox", $time);
      mbx.put (trns);
      $display ("[%0t] [Generator] Data put into mailbox", $time);
   endtask
endclass

// Driver class - Get the transaction object from Generator
class driver;
   mailbox mbx;

   function new (mailbox mbx);
      this.mbx = mbx;
   endfunction

   task drvData ();
      transaction drvTrns = new ();
      $display ("[%0t] [Driver] Waiting for available data", $time);
      mbx.get (drvTrns);
      $display ("[%0t] [Driver] Data received from Mailbox", $time);
      drvTrns.display ();
   endtask
endclass

// Top Level environment that will connect Gen and Drv with a mailbox
module tb_top;
   mailbox   mbx;
   generator Gen;
   driver    Drv;

   initial begin
      mbx = new ();
      Gen = new (mbx);
      Drv = new (mbx);

      fork
         #10 Gen.genData ();
         Drv.drvData ();
      join_none
   end
endmodule