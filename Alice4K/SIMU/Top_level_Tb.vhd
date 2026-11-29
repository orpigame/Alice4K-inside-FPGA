-- Test bench of the Matra Alice (4 KB) on the Basys 3
--
-- Starts the machine: 100 MHz clock, reset held for 10 us, PS/2 lines and
-- serial line idle. The picture can be followed on VGA_HSYNC_n, VGA_VSYNC_n
-- and on the colour bits rgb(3), rgb(7) and rgb(11).
--
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;
LIBRARY UNISIM;
USE UNISIM.Vcomponents.ALL;

ENTITY Top_Level_tb IS
END Top_Level_tb;
ARCHITECTURE behavioral OF Top_Level_tb IS

   COMPONENT Top_Level is
   PORT(  Clk         : IN    STD_LOGIC;
          Ps2_Clk     : IN    STD_LOGIC;
          Ps2_Data    : IN    STD_LOGIC;
          Reset       : IN    STD_LOGIC;
          TONE        : OUT   STD_LOGIC;
          VGA_HSYNC_n : OUT   STD_LOGIC;
          VGA_VSYNC_n : OUT   STD_LOGIC;
          rgb         : OUT   STD_LOGIC_VECTOR(11 downto 0);
          PORTB       : INOUT STD_LOGIC_VECTOR(4 downto 0)
          );
   END COMPONENT;

   SIGNAL Clk         : STD_LOGIC := '0';
   SIGNAL Ps2_Clk     : STD_LOGIC := '1';   -- PS/2 lines idle (pulled up)
   SIGNAL Ps2_Data    : STD_LOGIC := '1';
   SIGNAL Reset       : STD_LOGIC := '1';
   SIGNAL TONE        : STD_LOGIC;
   SIGNAL VGA_HSYNC_n : STD_LOGIC;
   SIGNAL VGA_VSYNC_n : STD_LOGIC;
   SIGNAL rgb         : STD_LOGIC_VECTOR(11 downto 0);
   -- Port 2 of the MC6803: weak pull-ups, as the inputs of the board.
   -- PORTB(3) is the receive line of the serial interface: idle at 1.
   SIGNAL PORTB       : STD_LOGIC_VECTOR(4 downto 0) := (others => 'H');

   -- Colour bit of each component (the three other bits are held at 1)
   ALIAS VGA_RED   : STD_LOGIC IS rgb(3);
   ALIAS VGA_GREEN : STD_LOGIC IS rgb(7);
   ALIAS VGA_BLUE  : STD_LOGIC IS rgb(11);

   -- 100 MHz oscillator of the Basys 3 (pin W5)
   constant Clock_period : time := 10 ns;

BEGIN

   UUT: Top_Level PORT MAP(
      Clk         => Clk,
      Ps2_Clk     => Ps2_Clk,
      Ps2_Data    => Ps2_Data,
      Reset       => Reset,
      TONE        => TONE,
      VGA_HSYNC_n => VGA_HSYNC_n,
      VGA_VSYNC_n => VGA_VSYNC_n,
      rgb         => rgb,
      PORTB       => PORTB
   );

   PORTB <= (others => 'H');

   Clock_process : process
   begin
     Clk <= '0';
     wait for Clock_period/2;
     Clk <= '1';
     wait for Clock_period/2;
   end process;

-- *** Test Bench - User Defined Section ***
   tb : PROCESS
   BEGIN
      -- Reset (BTNC) acts directly on the MC6803, the keyboard and the
      -- $BFFF latch. It is held until the MMCM is locked (about 5 us).
      Reset <= '1';
      wait for 10 us;
      Reset <= '0';

      WAIT; -- will wait forever
   END PROCESS;
-- *** End Test Bench - User Defined Section ***

END;
