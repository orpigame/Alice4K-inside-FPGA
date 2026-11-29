----------------------------------------------------------------------------------
-- Author: D Laurens 
-- 
-- Create Date:    14:20:42 03/23/2015 
-- Design Name: 
-- Module Name:    ExternalDecoder - Behavioral 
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
-- Address decoding for the external peripherals:
-- RAM VIDEO  --> $4000 - $4FFF
-- EXTRAM     --> $5000 - $8FFF
-- EXTROM     --> $9000 - $91FF
-- ROM        --> $FFFF - $E000 
-- VDU        --> $BFFF
-- KEYBOARD   --> $BFFF
-- SOUND      --> $BFFF
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.define.all; 

entity AddressDecoder is
    Port ( RW        : in  STD_LOGIC;
           vma       : in  STD_LOGIC;
           QKeyboard : in  STD_LOGIC_VECTOR(5 downto 0);
           QExtram   : in  STD_LOGIC_VECTOR(7 downto 0);           
           Qram      : in  STD_LOGIC_VECTOR(7 downto 0);
           QExtROM   : in  STD_LOGIC_VECTOR(7 downto 0); 
           Qrom      : in  STD_LOGIC_VECTOR(7 downto 0);
           Address   : in  STD_LOGIC_VECTOR(15 downto 0);            
           VRAM_WR   : out STD_LOGIC;
           VDU_Wr    : out STD_LOGIC;
           RAM_WR    : out STD_LOGIC;
           Key_CS    : out STD_LOGIC;
           Data_Out  : out STD_LOGIC_VECTOR(7 downto 0)
         );
end AddressDecoder;

architecture Behavioral of AddressDecoder is

begin

----------------------------------------------------------------------
--
--                          Memory decoder
--
-- Peripheral addressing is organized as follows:
--
-- $FFFF - $E000 --> 8KB system ROM
-- $BFFF         --> On read, this register is used for the keyboard
--                   management.
--                   On write, it drives the MC6847 (VDU) and the audio on
--                   bit 7.
-- $9000 - $91FF --> 512-byte DBG ROM for DEBUG/TEST
-- $8FFF - $5000 --> 16KB memory extension
-- $4000 - $4FFF --> 4KB dual-port VIDEO RAM
--
----------------------------------------------------------------------
process(Address, vma, RW, Qram, Qrom, QKeyboard, QExtROM, QExtram)   
begin
  -- Address decoder for the peripheral management
  -- ROM addressing ($E000 - $FFFF) --> 8192 addressable bytes
  if (Address(15 downto 13) = "111") then
    Data_Out  <= Qrom;
    VRAM_WR   <= INACTIF;
    VDU_Wr    <= INACTIF;
    RAM_WR    <= INACTIF;
    Key_cs    <= INACTIF;
    
  -- Address $BFFF: video, audio and keyboard management register
  elsif (Address = x"BFFF") then
    VRAM_WR   <= INACTIF;
    RAM_WR    <= INACTIF;
    -- Keyboard data read
    if (RW = ACTIF) then
      Data_Out <= "11"&QKeyboard;
      Key_cs    <= ACTIF;
      VDU_Wr    <= INACTIF;
    else
      VDU_Wr   <= vma and (not RW);
      Key_cs   <= INACTIF;
      Data_Out <= x"FF";
    end if;
       
  -- DEBUG ROM addressing ($91FF - $9000) --> 512 addressable bytes
  elsif (Address(15 downto 12) = "1001") and (Address(15 downto 9) < "1001001")  then 
    Data_Out  <= QExtROM;
    VDU_Wr    <= INACTIF;
    VRAM_WR   <= INACTIF;
    RAM_WR    <= INACTIF;
    Key_cs    <= INACTIF;
    
  -- 16KB RAM memory extension ($5000 - $8FFF) --> 16384 addressable bytes
  elsif (Address(15 downto 12) > "0100") and (Address(15 downto 12) < "1001") then 
    Data_Out  <= QExtram;
    RAM_WR    <= vma and (not RW);
    VRAM_WR   <= INACTIF;
    VDU_Wr    <= INACTIF;
    Key_cs    <= INACTIF;
       
  -- Dual-port VIDEO RAM addressing ($4000 - $4FFF) --> 4096 addressable bytes
  elsif (Address(15 downto 12) = "0100") then 
    Data_Out  <= Qram;
    VRAM_WR   <= vma and (not RW);  
    VDU_Wr    <= INACTIF;
    RAM_WR    <= INACTIF;
    Key_cs    <= INACTIF;
        
  -- Out of range
  else
    Data_Out  <= x"FF";
    VRAM_WR   <= INACTIF;
    VDU_Wr    <= INACTIF;
    RAM_WR    <= INACTIF;
    Key_cs    <= INACTIF;
  end if;
end process;

end Behavioral;

