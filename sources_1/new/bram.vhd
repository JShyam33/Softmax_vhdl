library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.utils.all; 

entity bram_cell is
  generic(
    DATA_WIDTH : integer  := 12;
    N_ENTRIES : integer := 10    
  );
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    
    input_data : in std_logic_vector(DATA_WIDTH - 1 downto 0);
    
    o_data : out vector_array(0 to N_ENTRIES-1)(DATA_WIDTH-1 downto 0);
    ready : out std_logic
    -- output BRAM visible via simulation or further logic
  );
end entity;

architecture rtl of bram_cell is

  subtype word_t is std_logic_vector(DATA_WIDTH -1 downto 0);
  

  -- input BRAM
  type ram_t is array(0 to N_ENTRIES-1) of word_t;
  
  signal prev_input : std_logic_vector(DATA_WIDTH - 1 downto 0);
begin

  
  read_inputs : process(clk)
    variable idx : integer := 0;
  begin
    if rising_edge(clk) then
        if idx < N_ENTRIES -1 then
              if input_data /= prev_input then
                 o_data(idx) <= input_data;
                 idx := idx + 1;
              end if;
        else
            ready <= '1';
        end if;
    end if;
  end process read_inputs;
  

  

end architecture;
                                  
