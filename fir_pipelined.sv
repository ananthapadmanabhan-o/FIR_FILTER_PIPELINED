module fir_pipelined #(
	parameter int INPUT_WIDTH = 8,
	parameter int NUM_TAPS = 8,
	parameter int COEFF_WIDTH = 8,
	parameter int OUTPUT_WIDTH = INPUT_WIDTH + COEFF_WIDTH + $clog2(NUM_TAPS),
	parameter logic signed 
	[COEFF_WIDTH-1:0] COEFF_ARRAY [0:NUM_TAPS-1] = '{1,1,1,1,1,1,1,1}
)(
	input logic clk,
	input logic signed [INPUT_WIDTH-1:0] i_data,
	output logic signed [OUTPUT_WIDTH-1:0] o_data
);

/////////////////////////////////////////////////////////////////
// Sampling Stage
/////////////////////////////////////////////////////////////////

logic signed [INPUT_WIDTH-1:0] sample_reg [0:NUM_TAPS-1];

always_ff @(posedge clk) begin
	for(int i=NUM_TAPS-1;
		i>0;
		i--
	) begin
		sample_reg[i] <= sample_reg[i-1];
	end
	sample_reg[0] <= i_data;
end

/////////////////////////////////////////////////////////////////
// Multiply Stage
/////////////////////////////////////////////////////////////////

localparam int PRODUCT_WIDTH = INPUT_WIDTH + COEFF_WIDTH;

logic signed [PRODUCT_WIDTH-1:0] product_reg [0:NUM_TAPS-1];

always_ff @(posedge clk) begin
	for(int i=0;
		i<NUM_TAPS;
		i++
	) begin
		product_reg[i] <= sample_reg [i] * COEFF_ARRAY[i];
	end
end

/////////////////////////////////////////////////////////////////
// adder Stage 1
/////////////////////////////////////////////////////////////////

localparam int SUM_WIDTH_1 = PRODUCT_WIDTH + 1;
localparam int SUM_WIDTH_2 = SUM_WIDTH_1 + 1;
localparam int SUM_WIDTH_3 = SUM_WIDTH_2 + 1;

localparam int SUM_STAGE_1_SIZE = NUM_TAPS / 2;
localparam int SUM_STAGE_2_SIZE = SUM_STAGE_1_SIZE / 2;



/////////////////////////////////////////////////////////////////
// adder Stage 1
/////////////////////////////////////////////////////////////////

logic signed [SUM_WIDTH_1-1:0] sum_reg_1 [0:SUM_STAGE_1_SIZE-1];

always_ff @(posedge clk) begin
	sum_reg_1[0] <= product_reg[0] + product_reg[1];
	sum_reg_1[1] <= product_reg[2] + product_reg[3];
	sum_reg_1[2] <= product_reg[4] + product_reg[5];
	sum_reg_1[3] <= product_reg[6] + product_reg[7];
end

/////////////////////////////////////////////////////////////////
// adder Stage 2
/////////////////////////////////////////////////////////////////

logic signed [SUM_WIDTH_2-1:0] sum_reg_2 [0:SUM_STAGE_2_SIZE-1];

always_ff @(posedge clk) begin
	sum_reg_2[0] <= sum_reg_1[0] + sum_reg_1[1];
	sum_reg_2[1] <= sum_reg_1[2] + sum_reg_1[3];
end

/////////////////////////////////////////////////////////////////
// adder Stage 3
/////////////////////////////////////////////////////////////////

logic signed [SUM_WIDTH_3-1:0] sum_final_reg;

always_ff @(posedge clk) begin
	sum_final_reg <= sum_reg_2[0] + sum_reg_2[1];
end

assign o_data = sum_final_reg;



endmodule
