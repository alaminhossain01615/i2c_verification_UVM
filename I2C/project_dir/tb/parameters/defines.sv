`ifndef FREQ
	`define FREQ 48e6
`endif
`ifndef REPEAT_NO
	`define REPEAT_NO 1
`endif

parameter SLV_ADDR = 7'h3c;
//timing contraints

parameter T_HD_STA = 600; 				//hold time for start condition
parameter SCL_LOW_PERIOD = 1300; 		//LOW period of SCL clock
parameter SCL_HIGH_PERIOD = 800; 		//HIGH period of SCL clock
parameter T_SU_STA = 600; 				//Set-up time for a repeated start condition
parameter T_HD_DAT = 600;				//Hold time for data
parameter T_SU_DAT = 100;				//Data Set-up Time
parameter T_SU_STO = 600; 				//Setup time for stop condition 
parameter T_BUFF = 1300;				//Buffer time between a stop and start condition

parameter WRITE = 0;					//Write direction
parameter READ = 1;						//Read direction

parameter ACK = 0;						//Acknowledge
parameter NACK =1;						//Not acknowledge

typedef enum {START, R_START, STOP, DEVICE_ADDR, REG_ADDR, DATA} drive_state_e;