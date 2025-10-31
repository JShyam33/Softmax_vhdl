----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06/10/2025 02:41:21 PM
-- Design Name: 
-- Module Name: softmax_test - Behavioral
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
use IEEE.NUMERIC_STD.ALL;
-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity softmax_test is
    Port ( X : in STD_LOGIC_VECTOR (160 downto 0);
    clk : in std_logic
    
    );
    
end softmax_test;

architecture Behavioral of softmax_test is
    signal done : std_logic := '0';
    
begin
    
    proc_exps : process(clk) is
        variable temp : signed(7 downto -8);
        variable idx : integer range 0 to 10 := 0;
        
    begin
        if rising_edge(clk) then
            temp := signed( X((idx+1)*16 - 1 downto idx*16) );
        end if;
    end process proc_exps;
    


end Behavioral;
