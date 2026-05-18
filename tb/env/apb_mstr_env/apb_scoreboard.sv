///////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// File Name: apb_scoreboard.sv (Modified for Write/Read separation)
// Author: Farshad / Enhanced
// Revision: 0.2
// Description: Scoreboard file for separating write and read register values
///////////////////////////sc/////////////////////////////////////////////////////////////////////////////////////////
`uvm_analysis_imp_decl(_drv2scb)
`uvm_analysis_imp_decl(_mntr2scb)
class apb_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(apb_scoreboard)

    apb_seq_item exp_seq_item;
    apb_seq_item exp_seq_item_q[$];
    apb_seq_item rcvd_seq_item_q[$];

    // NEW: Associative arrays to store write and read register values
    logic [`DATA_WIDTH-1:0] written_regs[logic [`ADDR_WIDTH-1:0]];  // Address -> Written Data
    logic [`DATA_WIDTH-1:0] read_regs[logic [`ADDR_WIDTH-1:0]];  // Address -> Read Data

    int write_count = 0;  // Counter for write operations
    int read_count = 0;  // Counter for read operations
    int match_count = 0;  // Counter for matching write/read pairs
    int mismatch_count = 0;  // Counter for mismatching write/read pairs

    // analysis port declaration
    uvm_analysis_imp_drv2scb #(apb_seq_item, apb_scoreboard) ap_drv2scb;
    uvm_analysis_imp_mntr2scb #(apb_seq_item, apb_scoreboard) ap_mntr2scb;

    // constructor function
    function new(string name = "apb_scoreboard", uvm_component parent);
        super.new(name, parent);
        ap_drv2scb  = new("ap_drv2scb", this);
        ap_mntr2scb = new("ap_mntr2scb", this);
    endfunction : new

    // build_phase
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
    endfunction : build_phase

    // connect_phase
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
    endfunction : connect_phase

    // run_phase
    virtual task run_phase(uvm_phase phase);
        super.run_phase(phase);

        // Optional: Periodically print statistics
        fork
            forever begin
                #1us;
                print_statistics();
            end
        join_none
    endtask : run_phase

    // driver to scoreboard write function
    function void write_drv2scb(apb_seq_item item);
        `uvm_info("SCB_DRV", $sformatf("Seq_item written from driver: \n"), UVM_MEDIUM)
        item.print();
        if(item.op_type == WRITE)
        begin
            written_regs[item.ADDR] = item.ADDR;
            write_count++;
            `uvm_info("SCB_WR_EXP", $sformatf("EXP WRITE :ADDR= 0x%h Data=0x%h \n",item.ADDR,item.DATA), UVM_MEDIUM)
        end
        // Push the expected seq_item in queue
        exp_seq_item_q.push_back(item);
    endfunction : write_drv2scb

    // monitor to scoreboard write function
    function void write_mntr2scb(apb_seq_item item);
        `uvm_info("SCB_MNTR", $sformatf("Seq_item written from monitor: \n"), UVM_MEDIUM)
        item.print();
        if(item.op_type == READ)
        begin
            read_regs[item.ADDR] = item.ADDR;
            read_count++;
            if(written_regs.exists(item.ADDR))
            begin
                match_count++;
                 `uvm_info("SCB_RD_MATCH", 
                 $sformatf("READ MATCH: Addr=0x%h Exp=0x%h Got=0x%h \n",
                 item.ADDR,written_regs[item.ADDR],item.DATA), UVM_MEDIUM)
            end
            else
            begin
                 mismatch_count++;
                `uvm_error("SCB_RD_MISMATCH", 
                 $sformatf("READ MISMATCH: Addr=0x%h Exp=0x%h Got=0x%h \n",
                 item.ADDR,written_regs[item.ADDR],item.DATA))
            end
        end
        else
             `uvm_warning("SCB_RD_UNINIT",
                         $sformatf("READ UNINIT ADDR: Addr=0x%h Got=0x%h",
                                   item.ADDR, item.DATA))

        // Push captured seq_item into queue
        rcvd_seq_item_q.push_back(item);

        // NEW: Separate write and read operations
       // compare_and_track_register(item);
    endfunction : write_mntr2scb

    // NEW: Track register values for writes and reads
    function void compare_and_track_register(input apb_seq_item item);
        if (item.op_type == 1) begin  // WRITE operation (op_type = 1)
            written_regs[item.ADDR] = item.DATA;
            write_count++;
            `uvm_info("SCB_WR", $sformatf("WRITE: Addr=0x%h, Data=0x%h (Total Writes=%0d)",
                                          item.ADDR, item.DATA, write_count), UVM_MEDIUM)
        end
        else begin  // READ operation (op_type = 0)
            read_regs[item.ADDR] = item.DATA;
            read_count++;

            
            if (written_regs.exists(item.ADDR)) begin
                if (read_regs[item.ADDR] == written_regs[item.ADDR]) begin
                    match_count++;
                    `uvm_info(
                        "SCB_RD",
                        $sformatf(
                            "READ MATCH: Addr=0x%h, Expected=0x%h, Got=0x%h (Total Matches=%0d)",
                            item.ADDR, written_regs[item.ADDR], read_regs[item.ADDR], match_count),
                        UVM_MEDIUM)
                end
                else begin
                    mismatch_count++;
                    `uvm_error("SCB_RD", $sformatf(
                               "READ MISMATCH: Addr=0x%h, Expected=0x%h, Got=0x%h (Total Mismatches=%0d)",
                               item.ADDR,
                               written_regs[item.ADDR],
                               read_regs[item.ADDR],
                               mismatch_count
                               ))
                end
            end
            else begin
                `uvm_warning("SCB_RD", $sformatf(
                             "READ from uninitialized address: Addr=0x%h, Data=0x%h",
                             item.ADDR,
                             read_regs[item.ADDR]
                             ))
            end
        end
    endfunction : compare_and_track_register

    // Print current statistics
    function void print_statistics();
        `uvm_info("SCB_STAT", $sformatf(
                  "=== Scoreboard Statistics ===\nTotal Writes: %0d\nTotal Reads: %0d\nMatching Pairs: %0d\nMismatching Pairs: %0d",
                  write_count,
                  read_count,
                  match_count,
                  mismatch_count
                  ), UVM_LOW)
    endfunction : print_statistics

    // Final report at end of test
    virtual function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCB_FINAL", $sformatf(
                  "=== Final Scoreboard Report ===\nTotal Writes: %0d\nTotal Reads: %0d\nMatching Pairs: %0d\nMismatching Pairs: %0d",
                  write_count,
                  read_count,
                  match_count,
                  mismatch_count
                  ), UVM_HIGH)

        if (mismatch_count == 0 && write_count > 0 && read_count > 0) begin
            `uvm_info("SCB_RESULT", "TEST PASSED - All write/read pairs matched!", UVM_HIGH)
        end
        else if (mismatch_count > 0) begin
            `uvm_error("SCB_RESULT", "TEST FAILED - Mismatches detected!")
        end
    endfunction : report_phase

    // Compare packets (kept for backward compatibility)
    function void compare_pkt(input apb_seq_item exp_pkt, apb_seq_item rcvd_pkt);
        if (exp_pkt.ADDR == rcvd_pkt.ADDR) begin
            if (exp_pkt.DATA != rcvd_pkt.DATA) begin
                `uvm_error("DATA MISMATCH ERROR",
                           $sformatf(
                               "SCB:: For ADDR: %0h Expecting DATA:%0h but Received DATA: %0h",
                               exp_pkt.ADDR, exp_pkt.DATA, rcvd_pkt.DATA))
            end
        end
        else begin
            `uvm_error("ADDR MISMATCH ERROR", $sformatf(
                       "SCB:: Expected ADDR:%0h But received ADDR: %0h", exp_pkt.ADDR, rcvd_pkt.ADDR
                       ))
        end
    endfunction : compare_pkt

    // Construct expected data pkt
    function void construct_nd_push_exp_pkt(input reg [`ADDR_WIDTH-1:0] ADDR,
                                            input reg [`DATA_WIDTH-1:0] DATA);
        exp_seq_item = apb_seq_item::type_id::create("exp_seq_item");
        exp_seq_item.ADDR = ADDR;
        exp_seq_item.DATA = DATA;
        exp_seq_item_q.push_back(exp_seq_item);
    endfunction : construct_nd_push_exp_pkt
endclass : apb_scoreboard
