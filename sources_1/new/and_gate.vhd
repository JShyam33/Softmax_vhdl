----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/22/2025 03:44:28 PM
-- Design Name: 
-- Module Name: exmaple_and - rtl
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity exmaple_and is
    Port ( input_1 : in STD_LOGIC;
           input_2 : in STD_LOGIC;
           and_res : out STD_LOGIC);
end exmaple_and;

architecture rtl of exmaple_and is
    signal and_gate : std_logic;
begin
    and_gate <= input_1 and input_2;
    and_res <= and_gate;
end rtl;
