class apb_sequence extends uvm_sequence#(apb_transaction);
  
  `uvm_object_utils(apb_sequence)
  
  function new (string name = "");
    super.new(name);
  endfunction
  
  task body();
    // Generate a series of random APB read/write transactions.
    repeat (80) begin
      apb_transaction trans;
      trans = apb_transaction::type_id::create("trans");
      
      // Start the item, randomize it, and then finish it to send to the driver.
      start_item(trans);
      if (!trans.randomize())
        `uvm_error("apb_sequence", "Randomization failed")
      finish_item(trans);
    end
  endtask
endclass