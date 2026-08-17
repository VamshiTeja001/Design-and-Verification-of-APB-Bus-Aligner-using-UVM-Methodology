// The APB sequencer is responsible for managing the flow of sequence items (transactions) to the driver.
class apb_sequencer extends uvm_sequencer#(apb_transaction);
  
  `uvm_component_utils(apb_sequencer) // Register with the UVM factory
  
  function new ( string name, uvm_component parent);
    super.new(name,parent);
  endfunction
  
  // build_phase is empty as there are no sub-components to build.
endclass