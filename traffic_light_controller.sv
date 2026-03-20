// ============================================
// ELE432 - Advanced Digital Design
// Assignment 1: Traffic Light Controller FSM
// Hacettepe University - 03/2026
// ============================================

module traffic_light_controller (
    input  clk,
    input  reset,
    input  TAORB,       // 1: Street A busy, 0: Street B busy
    output reg [1:0] LA,    // Street A light
    output reg [1:0] LB     // Street B light
);

    // Light codes
    parameter GREEN  = 2'b00;
    parameter YELLOW = 2'b01;
    parameter RED    = 2'b10;

    // State codes
    parameter S0 = 2'b00;  // LA=Green,  LB=Red
    parameter S1 = 2'b01;  // LA=Yellow, LB=Red    (wait 5 clk)
    parameter S2 = 2'b10;  // LA=Red,    LB=Green
    parameter S3 = 2'b11;  // LA=Red,    LB=Yellow (wait 5 clk)

    reg [1:0] current_state;
    reg [1:0] next_state;
    reg [2:0] timer;        // Counter from 0 to 5

    // ==========================================
    // 1) State Register (Updates on clock edge)
    // ==========================================
    always @(posedge clk or posedge reset) begin
        if (reset)
            current_state <= S0;
        else
            current_state <= next_state;
    end

    // ==========================================
    // 2) Timer - Counts during yellow lights
    // ==========================================
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            timer <= 0;
        end
        else begin
            // Reset timer if state changes
            if (current_state != next_state)
                timer <= 0;
            // Increment timer during yellow light states (S1, S3)
            else if (current_state == S1 || current_state == S3)
                timer <= timer + 1;
            // Timer is zero in other states
            else
                timer <= 0;
        end
    end

    // ==========================================
    // 3) Next State Logic (Combinational)
    // ==========================================
    always @(*) begin
        // Default: stay in current state
        next_state = current_state;

        case (current_state)
            S0: begin
                // LA=Green, LB=Red
                // Transition to S1 if TAORB=0
                if (TAORB == 0)
                    next_state = S1;
            end

            S1: begin
                // LA=Yellow, LB=Red
                // Wait for 5 clock cycles, then transition to S2
                if (timer == 4)     // 0,1,2,3,4 = total 5 cycles
                    next_state = S2;
            end

            S2: begin
                // LA=Red, LB=Green
                // Transition to S3 if TAORB=1
                if (TAORB == 1)
                    next_state = S3;
            end

            S3: begin
                // LA=Red, LB=Yellow
                // Wait for 5 clock cycles, then transition to S0
                if (timer == 4)     // 0,1,2,3,4 = total 5 cycles
                    next_state = S0;
            end

            default: next_state = S0;
        endcase
    end

    // ==========================================
    // 4) Output Logic (Combinational)
    // ==========================================
    always @(*) begin
        case (current_state)
            S0: begin
                LA = GREEN;
                LB = RED;
            end
            S1: begin
                LA = YELLOW;
                LB = RED;
            end
            S2: begin
                LA = RED;
                LB = GREEN;
            end
            S3: begin
                LA = RED;
                LB = YELLOW;
            end
            default: begin
                LA = RED;
                LB = RED;
            end
        endcase
    end

endmodule
