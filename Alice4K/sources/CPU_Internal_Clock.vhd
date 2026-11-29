----------------------------------------------------------------------------------
-- Author: D Laurens
-- 
-- Create Date:    10:36:05 03/23/2015 
-- Design Name: 
-- Module Name:    CPU_Internal_Clock - Behavioral 
-- Project Name: 
-- Target Devices: XC7A35T
-- Tool versions: 
-- Description: 
--
-- Dependencies: DEFINE.VHD
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
-- Generation of the operating frequency for the MCU module.
-- The desired frequency is defined by the McuFrequency constant
-- located in the define.vhd file.
-- This frequency corresponds to the MCU E signal.
----------------------------------------------------------------------------------
library IEEE;
use ieee.std_logic_1164.all;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
use work.define.all;

entity CPU_Internal_Clock is
   Port ( Clk  : in  STD_LOGIC;
          E    : out STD_LOGIC
         );
end CPU_Internal_Clock;

architecture Behavioral of CPU_Internal_Clock is

-- Clock Divisor
signal Clock_Divisor : integer range 0 to FrequencyDivisor :=0;
signal Cpu_Clock     : std_logic :=INACTIF;

begin
-- Clock generation
process(Clk)
begin
  if (Rising_Edge(Clk)) then
    if (Clock_Divisor=FrequencyDivisor) then
	    Cpu_Clock     <= not Cpu_Clock;
		  Clock_Divisor <= 0;
	  else
	    Clock_Divisor <= Clock_Divisor + 1;
	  end if;
  end if;
end process;

-- Output E signal clock
E <= Cpu_Clock;

end Behavioral;

