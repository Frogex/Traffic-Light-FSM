// ELE432 - Advanced Digital Design
`timescale 1ns/1ps

module traffic_light_tb();
    logic clk;
    logic reset;
    logic TAORB;
    logic [1:0] LA;
    logic [1:0] LB;

    // Instantiate the traffic light controller module
    traffic_light_controller uut (
        .clk(clk),
        .reset(reset),
        .TAORB(TAORB),
        .LA(LA),
        .LB(LB)
    );

    // Generate 10ns clock signal
    always #5 clk = ~clk;

    // Main simulation block
    initial begin
        clk = 0;
        reset = 1;
        TAORB = 1; // Start with traffic on Street A
        
        #20 reset = 0;
        
        // Scenario 1: Hold in initial state (S0)
        // A is Green (00) and B is Red (10) while TAORB remains 1
        #50; // Wait a few clock cycles to verify it doesn't change
        
        // Scenario 2: Transition from S0 -> S1 -> S2
        // A car arrives at Street B, so TAORB becomes 0
        TAORB = 0; 
        
        // FSM should move to S1 (Yellow for A, Red for B) on the next clock edge
        wait(LA == 2'b01 && LB == 2'b10); 
        
        // The FSM will wait exactly 5 time units here because of the internal timer.
        // After 5 cycles, it should jump to S2 (Red for A, Green for B)
        wait(LA == 2'b10 && LB == 2'b00);

        // Keep the green light on Street B for a while to ensure it holds the state
        #100; 
    
        // A car arrives at Street A again
        TAORB = 1;
        
        // FSM moves to S3 (Red for A, Yellow for B)
        wait(LA == 2'b10 && LB == 2'b01); 

        // Finally, wait until the cycle is complete and it returns to S0
        wait(LA == 2'b00 && LB == 2'b10);

        #50;
        $finish;
    end
endmodule
