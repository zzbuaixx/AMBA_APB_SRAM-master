///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// File Name: apb_monitor.sv
// Author: Farshad
// Email: farshad112@gmail.com
// Revision: 0.1
// Description: APB Monitor
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
class apb_monitor extends uvm_monitor;
    `uvm_component_utils(apb_monitor)
    
    // agent config instance
    apb_mstr_agent_config   apb_mstr_agnt_cfg;
    
    // virtual interface instance
    virtual apb_interface apb_intf;
    
    // analysis port instance
    uvm_analysis_port#(apb_seq_item)    ap;         // analysis port to be connected with scoreboard
    uvm_analysis_port#(apb_seq_item)    mntr2cov;   // analysis port to be connected with coverage monitor      
    
    // constructor function
    function new(string name="apb_monitor", uvm_component parent);
        super.new(name, parent);
        
        // create analysis port
        ap = new("ap", this);
        mntr2cov = new("mntr2cov", this);
    endfunction: new 
         
    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction: build_phase
    
    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction: connect_phase
    
    // run_phase
    virtual task run_phase(uvm_phase phase);
        apb_seq_item item;
        super.run_phase(phase);
        
        forever begin
            @(apb_intf.cb);

            // Sample once per completed APB access phase handshake.
            if(apb_intf.PSEL && apb_intf.PENABLE && apb_intf.PREADY) begin
                // create seq_item
                item = apb_seq_item::type_id::create("item");

                if(apb_intf.PWRITE == 1) begin
                    if(apb_intf.PSLVERR) begin
                        if(apb_mstr_agnt_cfg.exp_err) begin
                            `uvm_info("DUT_ERROR_TEST", $sformatf("DUT has successfully detected ADDRESS OUT OF BOUND Error and Error response is triggered"), UVM_NONE)
                        end
                        else begin
                            `uvm_error("DUT_OP_ERROR", $sformatf("DUT has report an error during write operation using PSLVERR signal."))
                        end
                    end
                    else begin
                        item.op_type = WRITE;
                        item.ADDR = apb_intf.PADDR;
                        item.DATA = apb_intf.PWDATA;
                        // write to analysis port for sampling coverage
                        mntr2cov.write(item);
                    end
                end
                else begin
                    if(apb_intf.PSLVERR) begin
                        if(apb_mstr_agnt_cfg.exp_err) begin
                            `uvm_info("DUT_ERROR_TEST", $sformatf("DUT has successfully detected ADDRESS OUT OF BOUND Error and Error response is triggered"), UVM_NONE)
                        end
                        else begin
                            `uvm_error("DUT_OP_ERROR", $sformatf("DUT has report an error during read operation using PSLVERR signal."))
                        end
                    end
                    else begin
                        item.op_type = READ;
                        item.ADDR = apb_intf.PADDR;
                        item.DATA = apb_intf.PRDATA;
                        // send the item to scoreboard for checking
                        ap.write(item);
                        // write to analysis port for sampling coverage
                        mntr2cov.write(item);
                    end
                end

                // Wait transfer end so same access is not sampled more than once.
                while(apb_intf.PENABLE) begin
                    @(apb_intf.cb);
                end
            end
        end
 
    endtask: run_phase
endclass: apb_monitor
