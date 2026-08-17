class apb_transaction extends uvm_sequence_item;
  
  `uvm_object_utils(apb_transaction) // Register with the UVM factory
  
  // Defines the type of APB transfer
  typedef enum {READ, WRITE} kind_e;

  // Transaction properties
  rand bit [31:0] addr;   // Transfer address
  rand bit [31:0] data;   // Write data or captured read data
  rand kind_e  pwrite;   // Transfer direction (READ or WRITE)
  
  // Constraints for randomization
  constraint addr_range { addr inside {[0:255]}; }
  constraint data_range { data inside {[0:255]}; }
  
  function new (string name = "apb_transaction");
    super.new(name);
  endfunction
  
  function string convert2string();
    return $sformatf("Type: %s, Addr: 0x%0h, Data: 0x%0h", pwrite.name(), addr, data);
  endfunction
  
endclass