----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 05/22/2025 05:56:25 PM
-- Design Name: 
-- Module Name: led_blink - rtl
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

entity led_blink is
    Port ( i_clock : in STD_LOGIC;
           i_enable : in STD_LOGIC;
           i_switch_1 : in STD_LOGIC;
           i_switch_2 : in STD_LOGIC;
           o_led_drive : out STD_LOGIC);
end led_blink;

architecture rtl of led_blink is

    constant c_CNT_100Hz : natural := 500000000;
    constant c_CNT_50Hz : natural := 250000000;
    constant c_CNT_10Hz : natural := 50000000;
    constant c_CNT_1Hz : natural := 5000000;
    
    signal r_CNT_100Hz : natural range 0 to c_CNT_100Hz := 0;
    signal r_CNT_50Hz : natural range 0 to c_CNT_50Hz := 0;
    signal r_CNT_10Hz : natural range 0 to c_CNT_10Hz := 0;
    signal r_CNT_1Hz : natural range 0 to c_CNT_1Hz := 0;
    
    signal r_toggle_100Hz : std_logic := '0';
    signal r_toggle_50Hz : std_logic := '0';
    signal r_toggle_10Hz : std_logic := '0';
    signal r_toggle_1Hz : std_logic := '0';
    
    signal w_led_SELECT : std_logic;

begin
    
    p_100_Hz : process (i_clock) is
    begin
        if rising_edge(i_clock) then
            if r_CNT_100Hz = c_CNT_100Hz-1 then
                r_toggle_100Hz <= not r_toggle_100Hz;
                r_CNT_100Hz <= 0;
            else 
                r_CNT_100Hz <= r_CNT_100Hz + 1;
            end if;
        end if;
    end process p_100_Hz;
    
    p_50_Hz : process (i_clock) is
    begin
        if rising_edge(i_clock) then
            if r_CNT_50Hz = c_CNT_50Hz-1 then
                r_toggle_50Hz <= not r_toggle_50Hz;
                r_CNT_50Hz <= 0;
            else 
                r_CNT_50Hz <= r_CNT_50Hz + 1;
            end if;
        end if;
    end process p_50_Hz;
    
    p_10_Hz : process (i_clock) is
    begin
        if rising_edge(i_clock) then
            if r_CNT_10Hz = c_CNT_10Hz-1 then
                r_toggle_10Hz <= not r_toggle_10Hz;
                r_CNT_10Hz <= 0;
            else 
                r_CNT_10Hz <= r_CNT_10Hz + 1;
            end if;
        end if;
    end process p_10_Hz;
    
    p_1_Hz : process (i_clock) is
    begin
        if rising_edge(i_clock) then
            if r_CNT_1Hz = c_CNT_1Hz-1 then
                r_toggle_1Hz <= not r_toggle_1Hz;
                r_CNT_1Hz <= 0;
            else 
                r_CNT_1Hz <= r_CNT_1Hz + 1;
            end if;
        end if;
    end process p_1_Hz;
    
    w_led_SELECT <= r_toggle_100Hz when (i_switch_1 = '0' and i_switch_2 = '0') else
                    r_toggle_50Hz  when (i_switch_1 = '0' and i_switch_2 = '1') else
                    r_toggle_10Hz  when (i_switch_1 = '1' and i_switch_2 = '0') else
                    r_toggle_1Hz;
    
    o_led_drive <= w_led_SELECT and i_enable;
    
end rtl;
