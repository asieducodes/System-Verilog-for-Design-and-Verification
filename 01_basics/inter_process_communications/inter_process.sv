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


// Event
module tb1;
    event event_a;
    initial begin 
        $display("[%0t] Thread1: waiting for event to be triggered", $time);
       //using non blocking to trigger instead of the blocking ->
       //#10 ->event_a;
       #10 ->>event_a;
        $display("[%0t] Event A triggered succesfully", $time);
    end
    // comparing the @event and then wait(event.triggered)
    initial begin 
        $display("[%0t] Thread2: waiting for event A", $time);
      #10 @event_a;
        $display("[%0t] Event A seen succesfully by thread 2", $time);
    end
    initial begin 
        $display("[%0t] Thread3: waiting for event A", $time);
      #10 wait(event_a.triggered);
        $display("[%0t] Event A seen succesfully by thread 3", $time);
    end
endmodule

// Testing the wait order
module tb2;
event a,b,c;

initial begin 
    #10 ->a;
    #10 ->b;
    #10 ->c;
end
initial begin 
    wait_order(a,b,c)
        $display("Events were executed in the right order");
        else $display("Events were not executed in the right order");
end

endmodule

//Practice Exercise
module exx;
event req,gnt;
initial begin 
    #10 ->req;
    #15 ->gnt;
end

// checking the order of execution of these events
initial begin 
    wait_order(gnt,req) 
        $display("Events executed correctly"); 
    
    else 
        $display("Execution is out of order");
end

endmodule

module tb3;
semaphore key;

initial begin 
    key = new(1);
    #10 key.get(1);
    $display("[%0t]Process A got the key",$time); 
    #30 key.put(1);
    
end
initial begin 
    #45 if (key.try_get(1))
        $display("Succeed in getting the key after trying");
        else
            $display("[%0t]Key is still in used", $time);

end
endmodule

// multiple resources

module tb4;
    semaphore pool;
    task automatic use_resource(int id, int worker_id);
    pool.get(id);
    $display("[%0t] Resource attained by Worker: %0d", $time,worker_id);
    #10 pool.put(id);
    $display("[%0t] Resource released by Worker: %0d", $time,id);
    endtask
    initial begin 
        pool = new(2);
        fork
            use_resource(1,1);
            use_resource(2,2);
           #5 use_resource(2,3);
        join
    end
endmodule

// MAILBOXES
module tb5;
mailbox mbx = new(1);
initial begin 
mbx.put(10); 
$display("[%0t] Item placed, current size: %0d", $time,mbx.num());

   
  #25  if (mbx.try_put(20)) 
        $display("[%0t] Succeeded in putting new item in..",$time);
    else
        $display("[%0t] Failed: mailbox is full, try after sometime",$time); end
initial begin 
    int x;
    #10 mbx.get(x);
    $display("Retrieved item is: %0d", x);
end

endmodule

// Parameterized Mailboxes
typedef mailbox #(string) s_mbox;

class Comp1;
    s_mbox names;
    task send();
    for(int i=0; i<3;i++) begin 
        string s = $sformatf("name_%0d",i);
        #1 $display ("[%0t] Comp1: Put %s", $time, s);
			names.put(s);
    end
    endtask
endclass

class Comp2;
    s_mbox list;
    task receive ();
		forever begin
			string s;
			list.get(s);
          	$display ("[%0t]    Comp2: Got %s", $time, s);
		end
	endtask
endclass

module tb6;
    s_mbox mbx = new();
    Comp1 m_comp1 = new();
    Comp2 m_comp2 = new();
    initial begin 
        //assign them to the same mailbox type
        m_comp1 = mbx;
        m_comp2 = mbx;
        fork
            m_comp1.send();
            m_comp2.receive();
        join
    end
endmodule