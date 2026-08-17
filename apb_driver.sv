class apb_driver extends uvm_driver#(apb_transaction);
  
  `uvm_component_utils(apb_driver) // Register with the UVM factory
  
  virtual dut_if vif;
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if(!uvm_config_db#(virtual dut_if)::get(this,"","vif",vif)) begin
      `uvm_fatal("APB_DRIVER","Virtual interface handle not received")
    end
  endfunction
  
  // run_phase: Main operational task for the driver.
  virtual task run_phase(uvm_phase phase);
    // Initialize output signals to a default state.
    vif.master_cb.psel    <= 1'b0;
    vif.master_cb.penable <= 1'b0;

    forever begin
      apb_transaction req; // request transaction
      
      @ (vif.master_cb);
      // Request the next item from the sequencer
      seq_item_port.get_next_item(req);
      
      `uvm_info("APB_DRIVER", $sformatf("Driving transaction: %s", req.convert2string()), UVM_MEDIUM)

      // Execute the corresponding bus transaction
      if (req.pwrite == apb_transaction::WRITE) begin
        drive_write_transfer(req.addr, req.data);
      end else begin
        drive_read_transfer(req.addr, req.data);
      endcase

      // Indicate that the transaction is complete
      seq_item_port.item_done();
    end
  endtask
  
  // drive_read_transfer: Executes an APB read cycle on the bus.
  virtual protected task drive_read_transfer(input bit [31:0] addr, output logic [31:0] data);
    vif.master_cb.paddr   <= addr;
    vif.master_cb.pwrite  <= 1'b0;
    vif.master_cb.psel    <= 1'b1;
    @ (vif.master_cb);
    vif.master_cb.penable <= 1'b1;
    @ (vif.master_cb);
    data = vif.master_cb.prdata;
    vif.master_cb.psel    <= 1'b0;
    vif.master_cb.penable <= 1'b0;
  endtask

  // drive_write_transfer: Executes an APB write cycle on the bus.
  virtual protected task drive_write_transfer(input bit [31:0] addr, input bit [31:0] data);
    @(vif.master_cb);
    vif.master_cb.paddr   <= addr;
    vif.master_cb.pwdata  <= data;
    vif.master_cb.pwrite  <= 1'b1;
    vif.master_cb.psel    <= 1'b1;
    @(vif.master_cb);
    vif.master_cb.penable <= 1'b1;
    @(vif.master_cb);
    vif.master_cb.psel    <= 1'b0;
    vif.master_cb.penable <= 1'b0;
  endtask

endclass