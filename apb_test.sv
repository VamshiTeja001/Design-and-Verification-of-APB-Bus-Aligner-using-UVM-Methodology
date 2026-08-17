
class apb_base_test extends uvm_test;

  `uvm_component_utils(apb_base_test) // Register test with the UVM factory
  
  apb_env  env;
  virtual dut_if vif;
  
  function new(string name = "apb_base_test", uvm_component parent);
    super.new(name, parent);
  endfunction

  // build_phase: Construct the verification environment and pass the virtual interface.
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual dut_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal("APB_TEST", "Virtual interface not found for this test instance")
    end 

    env = apb_env::type_id::create("env", this);
    uvm_config_db#(virtual dut_if)::set( this, "env", "vif", vif);
  endfunction

  // run_phase: The main stimulus generation phase of the test.
  task run_phase( uvm_phase phase );
    apb_sequence apb_seq;

    phase.raise_objection( this, "Starting main test sequence" );
    apb_seq = apb_sequence::type_id::create("apb_seq");
    `uvm_info("RUN_PHASE", "Starting apb_sequence on the sequencer", UVM_MEDIUM)
    apb_seq.start(env.agt.sqr);
    #100ns;
    phase.drop_objection( this , "Finished main test sequence" );
  endtask
  
  
endclass
