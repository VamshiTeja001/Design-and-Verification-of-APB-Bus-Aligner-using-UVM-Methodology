class apb_scoreboard extends uvm_scoreboard;
  
  `uvm_component_utils(apb_scoreboard) // Factory registration
  
  uvm_analysis_imp#(apb_transaction, apb_scoreboard) mon_export;
  
  apb_transaction exp_queue[$];
  
  bit [31:0] sc_mem [0:256];
  
  function new(string name, uvm_component parent);
    super.new(name,parent);
    mon_export = new("mon_export", this);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    foreach(sc_mem[i]) sc_mem[i] = i;
  endfunction
  
  // write: Implementation of the analysis import. It receives transactions from the monitor.
  function void write(apb_transaction tr);
    `uvm_info("APB_SCOREBOARD", $sformatf("Received transaction via analysis port."), UVM_DEBUG)
    exp_queue.push_back(tr);
  endfunction 
  
  // run_phase: Main checking logic.
  virtual task run_phase(uvm_phase phase);
    apb_transaction received_tr;
    
    forever begin
      wait(exp_queue.size() > 0);
      received_tr = exp_queue.pop_front();
      
      if(received_tr.pwrite == apb_transaction::WRITE) begin
        `uvm_info("APB_SCOREBOARD", $sformatf("Updating model on WRITE: Addr=0x%h, Data=0x%h", received_tr.addr, received_tr.data), UVM_MEDIUM)
        sc_mem[received_tr.addr] = received_tr.data;
      end
      else if(received_tr.pwrite == apb_transaction::READ) begin
        logic [31:0] expected_data;
        expected_data = sc_mem[received_tr.addr];

        if(expected_data == received_tr.data) begin
          `uvm_info("APB_SCOREBOARD", 
                    $sformatf("READ MATCH: Addr=0x%h, Expected=0x%h, Actual=0x%h", received_tr.addr, expected_data, received_tr.data), 
                    UVM_MEDIUM)
        end
        else begin
          `uvm_error("APB_SCOREBOARD", 
                     $sformatf("READ MISMATCH: Addr=0x%h, Expected=0x%h, Actual=0x%h", received_tr.addr, expected_data, received_tr.data))
        end
      end
    end
  endtask 
  
endclass