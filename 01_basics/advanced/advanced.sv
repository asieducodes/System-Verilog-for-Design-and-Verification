// Advanced SV Concepts 
// Declaring a method in the class using extern and giving its body outside it


// Referencing a package
package my_pkg;
    typedef enum bit {TRUE = 1'b1, FALSE=1'b0} e_bool;
endpackage



class ABC;
    int data;
    // a method using the extern keyword
    extern virtual function void display();   
endclass

// Definition of an external function using the :: operator

function void ABC::display();
    $display("[BIN] data= 0x%0b", data);
    $display("[HEX] data= 0x%0h", data);
    $display("[DEC] data= 0x%0d", data);
    $display("[OCT] data= 0x%o", data);
endfunction

 

// Using it to access static methods
class myClass1;
    static int data;

    static function void display();
        $display("[BIN] data= 0x%0b", data);
        $display("[HEX] data= 0x%0h", data);
        $display("[DEC] data= 0x%0d", data);
        $display("[OCT] data= 0x%o", data);
    endfunction

endclass

module tb;
 bit val;
initial begin 
    // ABC abc = new();
    // abc.data = 32'hface_dead;
    // abc.display();

    // Assign to static variable before creating
    myClass1 mc1;
    myClass1::data = 32'hfade_deed;
    myClass1::display();

    mc1 = new();

    // Using the :: for the package referencing
    val = my_pkg::TRUE;
    $display("val: %0b", val);

 
end


endmodule

