----------------------------------------------------------------------------------
-- Author: D Laurens 
-- 
-- Create Date: 03.11.2016 12:45:50
-- Design Name: 
-- Module Name: Top_Level - Behavioral
-- Project Name: 
-- Target Devices: XC7A35T
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- Emulation of an ALICE computer in its basic 4KB version.
-- MC6801 custom author John Kent,
-- MC6847 custom,
-- 8KB system ROM,
-- 16KB user RAM,
-- 4KB VDP RAM
-- 512-byte debug monitor ROM
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.define.all;

entity Top_Level is
   port ( Clk         : in    std_logic; 
          Ps2_Clk     : in    std_logic; 
          Ps2_Data    : in    std_logic; 
          Reset       : in    std_logic; 
          TONE        : out   std_logic; 
          VGA_HSYNC_n : out   std_logic; 
          VGA_VSYNC_n : out   std_logic;
          rgb         : out   std_logic_vector(11 downto 0); 
          PORTB       : inout std_logic_vector(4 downto 0)
        );
end Top_Level;

architecture BEHAVIORAL of Top_Level is
   -- clock signal
   signal CLK50Mhz     : std_logic;

   signal an_g         : std_logic;
   signal Css          : std_logic;
   signal RAM_WR       : std_logic;
   signal gm0          : std_logic;
   signal gm1          : std_logic;
   signal Intn_ext     : std_logic;
   signal VRAM_WR      : std_logic;   
   signal RW           : std_logic;
   signal VDU_WR       : std_logic;
   signal vma          : std_logic;
   signal Key_CS       : std_logic;
   signal Mode         : std_logic;

   signal KeyData      : std_logic_vector(5 downto 0);   
   signal Cpu_Data_In  : std_logic_vector(7 downto 0);
   signal Cpu_Data_Out : std_logic_vector(7 downto 0);
   signal PORTA        : std_logic_vector(7 downto 0);
   signal QExtRam      : std_logic_vector(7 downto 0);
   signal QExtROM      : std_logic_vector(7 downto 0);
   signal Ram_Data_Out : std_logic_vector(7 downto 0);
   signal Rom_Data_Out : std_logic_vector(7 downto 0);
   signal VDU_Qout     : std_logic_vector(7 downto 0);
   signal VDU_Addr     : std_logic_vector(12 downto 0);
   signal Cpu_Addr     : std_logic_vector(15 downto 0);

   -- alias
   alias RED           : std_logic is RGB(3);
   alias GREEN         : std_logic is RGB(7);
   alias BLUE          : std_logic is RGB(11);
   
begin

   -- Clock generator
   -- Clk_Out1 => 50Mhz
   SysClock : entity work.ClockGen
      port map (ClkIn    => Clk,
                Clk50Mhz => CLK50Mhz,
                Reset    => INACTIF,
                LOCKED   => open
               );
   
   -- MC6847
   VDU : entity work.MC6847
      port map (an_g        => an_g,
                an_s        => VDU_Qout(7),
                CLK         => CLK50Mhz,
                css         => Css,
                gm0         => gm0,
                gm1         => gm1,
                gm2         => Intn_ext,
                intn_ext    => Intn_ext,
                inv_Char    => VDU_Qout(6),
                RAMData     => VDU_Qout,
                RAMAddr     => VDU_Addr,
                VGA_BLUE    => BLUE,
                VGA_GREEN   => GREEN,
                VGA_HSYNC_n => VGA_HSYNC_n,
                VGA_RED     => RED,
                VGA_VSYNC_n => VGA_VSYNC_n
               );
   
   -- Keyboard
   PS2_Controler : entity work.Keyboard
      port map (Clk      => CLK50Mhz,
                PORTA    => PORTA,
                Ps2_clk  => Ps2_Clk,
                Ps2_data => Ps2_Data,
                Reset    => Reset,
                Rw       => RW,
                Key_cs   => Key_cs,
                Mode     => Mode,
                KeyData  => KeyData,
                SHIFT    => PORTB(1)
               );
               
   -- MC6801/03 
   CPU : entity work.CustomMCU6801
      port map (Clk       => CLK50Mhz,
                Data_In   => Cpu_Data_In,
                NMI       => '0',
                Irq       => '0',
                Rst       => Reset, 
                Address   => Cpu_Addr,
                Data_Out  => Cpu_Data_Out,
                E         => OPEN,
                rw        => RW,
                vma       => vma,
                PORTA     => PORTA, 
                PORTB     => PORTB
               );
   
   -- Address decoder
   Decoder : entity work.AddressDecoder
      port map (Address   => Cpu_Addr,
                QExtram   => QExtRam,
                QExtROM   => QExtROM,
                QKeyboard => KeyData,
                Qram      => Ram_Data_Out,
                Qrom      => Rom_Data_Out,
                RW        => RW,
                vma       => vma,
                Key_CS    => Key_CS,
                Data_Out  => Cpu_Data_In,
                RAM_WR    => RAM_WR,
                VRAM_WR   => VRAM_WR,
                VDU_WR    => VDU_WR
               );
               
   -- RAMDP : 0x4000h..0x4FFFh
   -- Used to share data between the CPU and the VDU
   Shared_RAMDP : entity work.SHARED_DPRAM
      port map (DOA    => VDU_Qout,
                DOB    => Ram_Data_Out,
                ADDRA  => VDU_Addr(11 downto 0),
                ADDRB  => Cpu_Addr(11 downto 0),
                CLKA   => CLK50Mhz,
                CLKB   => CLK50Mhz,
                DIA    => x"00",
                DIB    => Cpu_Data_Out,
                WEA    => "0",
                WEB(0) => VRAM_WR 
              );  

   -- RAM : 0x5000h..0x8FFFh
   System_ram : entity work.ram
      port map (ADDR  => Cpu_Addr(13 downto 0),
                CLK   => CLK50Mhz,
                DI    => Cpu_Data_Out,
                WE(0) => RAM_WR,
                DO    => QExtRam
               );
  
   -- Monitor ROM for DEBUG : 0x9000h..0x91FFh
   Monitor : entity work.ROM_MONITOR
      port map (ADDR  => Cpu_Addr(8 downto 0),
                CLK   => CLK50Mhz,
                DATA  => QExtROM
               );
   
   -- ROM : 0xE000h..0xFFFFh
   System_rom : entity work.ROM
      port map (ADDR => Cpu_Addr(12 downto 0),
                CLK  => CLK50Mhz,
                DO   => Rom_Data_Out
               );
 
-- Mode is ACTIVE when address 0xF8FA of the
-- ROM is selected.
-- This address points to the ldaa $BFFF instruction,
-- which is a keyboard read request.
Mode <= ACTIF when(Cpu_Addr=x"F8FA") else 
        INACTIF;   

------------------------------------------
-- VDU and sound signal management      --
------------------------------------------
process(Reset, CLK50Mhz, VDU_Wr)
begin
  if (Reset=ACTIF) then
    Tone     <= INACTIF;
    Css      <= INACTIF;
    Intn_ext <= INACTIF;
    gm0      <= INACTIF;       
    gm1      <= INACTIF;        
    an_g     <= INACTIF;
  --       
  elsif rising_edge(CLK50Mhz) then
    -- Data latching
    if (VDU_WR=ACTIF) then
      Tone     <= Cpu_Data_Out(7); -- Sound
      Css      <= Cpu_Data_Out(6);
      an_g     <= Cpu_Data_Out(5);
      gm0      <= Cpu_Data_Out(4);        
      gm1      <= Cpu_Data_Out(3);         
      Intn_ext <= Cpu_Data_Out(2);
    end if;      
  end if;
end process; 

RGB(2 downto 0)  <= "111";
RGB(6 downto 4)  <= "111";
RGB(10 downto 8) <= "111";
   
end BEHAVIORAL;
