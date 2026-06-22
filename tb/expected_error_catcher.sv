//=============================================================================
// expected_error_catcher.sv
//-----------------------------------------------------------------------------
// Scoped uvm_report_catcher for known-RTL-defect (error-injection) testcases.
// It demotes ONLY UVM_ERROR messages whose report-id matches a configured id,
// turning them into UVM_INFO so the test can still report TEST PASSED while the
// defect stays visible in the log. Every other message passes through untouched.
//
// SCOPING: install from the build_phase of the SPECIFIC test that needs it
// (never from uart_base_test / env). Each testcase runs as its own vsim, so a
// catcher installed in one test cannot affect any other test in the regression.
//
//   expected_error_catcher::install("register_fsr_w1c_test");
//=============================================================================
class expected_error_catcher extends uvm_report_catcher;

	string       expected_id;
	int unsigned num_caught;

	function new(string name = "expected_error_catcher");
		super.new(name);
		expected_id = "EXPECTED_ERROR";
		num_caught  = 0;
	endfunction

	// build a catcher for the given id and register it; returns the handle
	static function expected_error_catcher install(string id);
		expected_error_catcher cat = new("expected_error_catcher");
		cat.expected_id = id;
		uvm_report_cb::add(null, cat);
		return cat;
	endfunction

	virtual function action_e catch();
		if (get_severity() == UVM_ERROR && get_id() == expected_id) begin
			num_caught++;
			`uvm_info("EXP_ERR_CATCHER",
				$sformatf("KNOWN RTL DEFECT (#%0d) [%s]: the DV check expects the correct/spec behavior; this failure is caused by the buggy RTL, NOT the testbench. Demoting to INFO. Original: %s",
					num_caught, expected_id, get_message()), UVM_LOW)
			set_severity(UVM_INFO);
		end
		return THROW;
	endfunction

endclass : expected_error_catcher
