# UVM Verification Learning Module: APB Protocol

This project is created as part of learning for UVM verifcation (coursework from Udemy)

## 🎯 Exercise Objective

The primary goal of this exercise is to understand the structure and interaction of core UVM components in a practical testbench. You will explore how transactions are generated, driven, monitored, and checked.

## 🛠️ Verification Environment Overview

The testbench is composed of the following UVM components:

-   **`apb_transaction`**: Defines the data packet (sequence item) for APB read/write operations, including address, data, and direction.
-   **`apb_sequencer`**: Manages the flow of `apb_transaction` items from sequences to the driver.
-   **`apb_sequence`**: Generates a stream of randomized `apb_transaction` items to create stimulus.
-   **`apb_driver`**: Receives transactions from the sequencer and drives the physical signals on the APB interface according to the protocol.
-   **`apb_monitor`**: Passively observes the APB interface, captures signal activity, and converts it back into `apb_transaction` objects.
-   **`apb_agent`**: A container component that encapsulates the sequencer, driver, and monitor.
-   **`apb_scoreboard`**: Receives transactions from the monitor and verifies their correctness using a predictive model of the DUT.
-   **`apb_subscriber`**: A coverage component that also receives transactions from the monitor and collects functional coverage on address and data values.
-   **`apb_env`**: The top-level environment that instantiates the agent, scoreboard, and subscriber, and manages their connections.
-   **`apb_base_test`**: The test class that builds the environment and starts the test sequence.

### Design Under Test (DUT)

-   **`apb_slave`**: A simple APB slave with a small memory block. It responds to read and write requests from the master.

## 🚀 Your Tasks



1.  **Simulation and Analysis**:
    -   Compile and run the `apb_base_test`.
    -   Analyze the simulation log. Identify the `UVM_INFO` messages from the driver, monitor, and scoreboard.
    -   Observe how the scoreboard reports "READ MATCH" and how it updates its internal memory on a "WRITE".

2.  **Extend the Test (Bonus)**:
    -   Create a new sequence, `apb_write_read_sequence`, that performs a write to a random address, followed immediately by a read from the same address to verify the data.
    -   Create a new test, `apb_write_read_test`, that runs your new sequence.
    -   Introduce an error in the `design.sv` (e.g., corrupt data on a read) and run your test again. Does the scoreboard report a `UVM_ERROR`?

3.  **Enhance Coverage (Advanced)**:
    -   In `apb_subscriber.sv`, add a cross-coverage point between `addr` and `data`.
    -   Think about what other interesting scenarios you could add coverage for.

## ⚙️ How to Run

This project can be run using any standard SystemVerilog simulator (like Synopsys VCS, Cadence Xcelium, or Mentor Questa). You will need a run script (e.g., a Makefile or shell script) to compile all the SystemVerilog files and specify the top-level test to run.

Example command using VCS:

```bash
# Compile the code
vcs -full64 -sverilog +v2k +incdir+<UVM_HOME>/src <UVM_HOME>/src/uvm_pkg.sv <UVM_HOME>/src/dpi/uvm_dpi.cc -L-LDFLAGS -Wl,--no-as-needed *.sv -o simv

# Run the simulation
./simv +UVM_TESTNAME=apb_base_test
```