class apb_monitor extends uvm_monitor;

  virtual dut_if vif;

  // Analysis port for broadcasting observed transactions.
  // The monitor sends captured transaction objects through this port.
  uvm_analysis_port#(apb_transaction) ap;

  `uvm_component_utils(apb_monitor)

   function new(string name, uvm_component parent);
     super.new(name, parent);
     ap = new("ap", this);
   endfunction

   // build_phase: Get the virtual interface handle from the config_db.
   function void build_phase(uvm_phase phase);
     super.build_phase(phase);
     if (!uvm_config_db#(virtual dut_if)::get(this, "", "vif", vif)) begin
       `uvm_fatal("APB_MONITOR", "Virtual interface not found for this monitor instance")
       end
   endfunction

   // run_phase: Continuously monitors the bus for APB transactions.
   virtual task run_phase(uvm_phase phase);
     forever begin
       apb_transaction pkt;

       // Wait for a SETUP cycle
       do begin
         @ (vif.monitor_cb);
         end
         while (vif.monitor_cb.psel !== 1'b1 ||
                vif.monitor_cb.penable !== 1'b0);

         // A valid SETUP cycle is detected, create a transaction object.
         pkt = apb_transaction::type_id::create("pkt", this);
        
         // Populate transaction fields from the bus signals.
         pkt.pwrite = (vif.monitor_cb.pwrite) ? apb_transaction::WRITE : apb_transaction::READ;
         pkt.addr = vif.monitor_cb.paddr;

         @ (vif.monitor_cb);
         if (vif.monitor_cb.penable !== 1'b1) begin
            `uvm_error("APB", "APB protocol violation: SETUP cycle not followed by ENABLE cycle");
         end
         
       if (pkt.pwrite == apb_transaction::READ) begin
         pkt.data = vif.monitor_cb.prdata;
       end
       else begin // WRITE
         pkt.data = vif.monitor_cb.pwdata;
       end
       
         `uvm_info("APB_MONITOR", $sformatf("Detected transaction: %s", pkt.convert2string()), UVM_HIGH)
         // Broadcast the captured transaction.
         ap.write(pkt);
      end
   endtask

endclass
