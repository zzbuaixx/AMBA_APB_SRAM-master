class apb_simple_wr_rd_test extends apb_base_test;
	`uvm_component_utils(apb_simple_wr_rd_test);
	 
	function new (string name = "apb_simple_wr_rd_test",uvm_component parent = null);
			super.new(name,parent);
	endfunction:new;

	extern virtual task run_phase(uvm_phase phase);
	extern virtual task continuous_write();
	extern virtual task continuous_read();
	

endclass


 task apb_simple_wr_rd_test::run_phase(uvm_phase phase);
		phase.raise_objection(this);
	  #100ns;
		reset_dut();
		`uvm_info("SIMPLE_TEST","Starting write transcation",UVM_MEDIUM)
			continuous_write();
	  	#500ns;
	 	`uvm_info("SIMPLE_TEST","Starting Read Transaction",UVM_MEDIUM)
	  		continuous_read();
		#500ns;
		`uvm_info("SIMPLE_TEST","TEST complete -check scoreboard for Result",UVM_MEDIUM)


//	`uvm_info("SIMPLE_TEST","Starting write transcation: addr=0x00,data=0xDEADBEEF",UVM_MEDIUM)
//	wr_data_2_mem(.addr(32'h00),.data(32'hDEADBEEF),.rand_addr(0),.rand_data(0));
//  #500ns;
// `uvm_info("SIMPLE_TEST","Starting Read Transaction: addr=0x00,Expected Data=0xDEADBEEF",UVM_MEDIUM)
//  rd_nd_compare_mem(.addr(32'h0000),.exp_data(32'hDEADBEEF));
//	#500ns;
//	`uvm_info("SIMPLE_TEST","TEST complete -check scoreboard for Result",UVM_MEDIUM)
		phase.drop_objection(this);
		super.run_phase(phase);
endtask: run_phase;


task apb_simple_wr_rd_test::continuous_write( )
	int i;
	for( i= 0;i<64 ;i = i+1)
	begin
		wr_data_2_mem(.addr(i),.data(32'h1000_0000+i),.rand_addr(0),.rand_data(0));
	end
endtask:continuous_write

task apb_simple_wr_rd_test::continuous_read( )
	int i;
	for( i= 0;i<64 ;i = i+1)
	begin
		rd_data_4m_mem(.addr(i),.rand_addr(0));
	end
endtask:continuous_read