----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06/11/2025 11:15:37 AM
-- Design Name: 
-- Module Name: softmax_baseline - Behavioral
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

use work.utils.all;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity softmax_baseline is
    generic(
        N : integer := 10;
        Win : integer := 12;
        Wout : integer := 12
    );

    Port ( X : in vector_array(0 to N-1)(Win-1 downto 0);
           clk : in STD_LOGIC; 
           rst: in STD_LOGIC;
           Y : out vector_array(0 to N-1)(Wout-1 downto 0)
           );
           
end softmax_baseline;

architecture Behavioral of softmax_baseline is
   
    
    signal exp_res: vector_array(0 to N-1)(Win+2 downto 0);
    signal reshape_arr : vector_array(0 to N-1)(Win+2 downto 0);
    signal reshape_arr_1 : vector_array(0 to N-1)(Win+5 downto 0);
    signal reshape_out: vector_array(0 to N-1)(Win+5 downto 0);
    signal reshape_arr_2 : vector_array(0 to N-1)(Win-1 downto 0);
    signal reshape_arr_sum : std_logic_vector(Win+6-1 downto 0);
    
    component FPExp_5_7_Freq200_uid2 
    port (clk : in std_logic;
          X : in  std_logic_vector(5+7+2 downto 0);
          R : out  std_logic_vector(5+7+2 downto 0)   );
    end component;   
    
    
    
    component adder_tree_fp
          generic(
            N : integer := 8;          -- number of inputs
            W : integer := 13;           -- bit-width of each input
            STAGES : integer := 3
          );
          port(
            clk     : in  std_logic;    -- if you want registers between levels
            data_in : in  vector_array(0 to N-1);
            sum_out : out std_logic_vector(W - 1 downto 0)
          );
      end component;
     
     function ceil_log2(x: integer) return integer is
        variable v : integer := x-1;
        variable cnt : integer := 0;
      begin
        while v > 0 loop
          v   := v / 2;
          cnt := cnt + 1;
        end loop;
        return cnt;
      end function;
     
     constant STAGES    : integer := ceil_log2(N);
     signal sum_res: std_logic_vector(Win +3 - 1 downto 0);
     
     
     
     signal out_res: vector_array(0 to N-1)(Win+5 downto 0);
     
     component FxPReshape 
         generic 
           (
                XI_MSB   	: integer := 8;
                XI_LSB   	: integer := 8;
                
                YO_MSB   	: integer := 8;
                YO_LSB   	: integer := 8
            );
        port
            (
              xi : in std_logic_vector((XI_MSB - XI_LSB-1) downto 0);
              yo : out std_logic_vector((YO_MSB - YO_LSB-1) downto 0)
            );
    end component;
    
    component FPDiv_7_8_Freq200_uid2
   port (clk : in std_logic;
          X : in  std_logic_vector(7+8+2 downto 0);
          Y : in  std_logic_vector(7+8+2 downto 0);
          R : out  std_logic_vector(7+8+2 downto 0)   );
    end component;
    
begin

    reshape_comps : for i in 0 to N-1 generate 
        reshape_comp : FxPReshape
        GENERIC MAP(
            XI_MSB=>5,
            XI_LSB=>-7,
            YO_MSB=>5,
            YO_LSB=>-10
        )  
        PORT MAP
        (
            xi => X(i),
            yo => reshape_arr(i)
        );
    end generate; 
    
    gen_comps : for i in 0 to N-1 generate 
        exp_comp : FPExp_5_7_Freq200_uid2 PORT MAP
        (
            clk=> clk,
            X => reshape_arr(i),
            R => exp_res(i)
        );
    end generate;
    
    
    
    reshape_comps_1 : for i in 0 to N-1 generate 
        reshape_comp_1 : FxPReshape
        GENERIC MAP(
            XI_MSB=>8,
            XI_LSB=>-7,
            YO_MSB=>8,
            YO_LSB=>-10
        )  
        PORT MAP
        (
            xi => exp_res(i),
            yo => reshape_out(i)
        );
    end generate;
    
    exp_reg: process(clk,rst)
    begin
        if rst = '1' then
            reshape_out <= (others => (others => '0'));
        else
            if rising_edge(clk) then
                reshape_out <= reshape_arr_1 ;
            end if;
        end if;
    end process exp_reg;
    
    
    add_tree : adder_tree_fp
    generic map (
        N=>N,
        W=>wIn+3,
        STAGES=>STAGES
    )
    port map(
        clk => clk,
        data_in => exp_res,
        sum_out=>sum_res
    );
    
        reshape_comp_sum : FxPReshape
        GENERIC MAP(
            XI_MSB=>5,
            XI_LSB=>-10,
            YO_MSB=>5,
            YO_LSB=>-13
        )  
        PORT MAP
        (
            xi => sum_res,
            yo => reshape_arr_sum
        );
    
    div_comps : for i in 0 to N-1 generate
        div_comp : FPDiv_7_8_Freq200_uid2 PORT MAP
        (
            clk=> clk,
            X=> reshape_out(i),
            Y=> reshape_arr_sum,
            R=> out_res(i)
        );
    end generate div_comps;
    
    reshape_comps_2 : for i in 0 to N-1 generate 
        reshape_comp_2 : FxPReshape
        GENERIC MAP(
            XI_MSB=>10,
            XI_LSB=>-8,
            YO_MSB=>10,
            YO_LSB=>-2
        )  
        PORT MAP
        (
            xi => out_res(i),
            yo => Y(i)
        );
    end generate;


end Behavioral;
