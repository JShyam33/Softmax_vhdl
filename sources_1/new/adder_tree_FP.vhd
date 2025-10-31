library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

use work.utils.all;

entity adder_tree_fp is
    
  generic(
    N : integer := 10;          -- number of inputs
    W : integer := 12;           -- bit-width of each input
    STAGES : integer := 4
  );
  
  port(
    clk     : in  std_logic;    -- if you want registers between levels
    data_in : in  vector_array(0 to N-1);
    sum_out : out std_logic_vector(W-1 downto 0)
  );
end entity;

architecture rtl of adder_tree_fp is

  -- helper to compute ceil(log2(N))
  
  subtype U_W        is std_logic_vector(W-1 downto 0);
  subtype U_SUM      is std_logic_vector(W-1  downto 0);

  -- declare a 2-D array of signals: stage s has at most ceil(N/2**s) elements
  type stage_array is array(natural range <>) of U_SUM;
  type stage_n_array is array(0 to STAGES) of stage_array(0 to N-1);
  signal tree : stage_n_array;
  
  component FPAdd_5_7_Freq250_uid2
     port (clk : in std_logic;
          X : in  std_logic_vector(5+7+2 downto 0);
          Y : in  std_logic_vector(5+7+2 downto 0);
          R : out  std_logic_vector(5+7+2 downto 0)   );
  end component;

begin

  -- Stage 0: zero-extend inputs into tree(0)(i)
  init_stage : for i in 0 to N-1 generate
    tree(0)(i) <= data_in(i);
  end generate;

  -- Build the tree: each stage halves the element count
  build_tree : for s in 0 to STAGES-1 generate
    constant CNT_IN  : integer := N / (2**s);
    constant CNT_OUT : integer := N / (2**(s+1));
  begin
    stage_adders : for i in 0 to CNT_OUT-1 generate
      adder_inst : FPAdd_5_7_Freq250_uid2
          -- adder width matches input stage
        port map(
          clk => clk,
          X   => std_logic_vector(tree(s)(2*i)),
          Y   => std_logic_vector(tree(s)(2*i + 1)),
          R => tree(s+1)(i)
        );
    end generate stage_adders;
    -- If odd leftover, just carry it forward un-added
    gen_if : if CNT_IN mod 2 = 1 generate
      tree(s+1)(CNT_OUT) <= tree(s)(2*CNT_OUT);
    end generate gen_if;
  end generate build_tree;

  -- Final output is the sole element in the last stage
  sum_out <= std_logic_vector(tree(STAGES)(0));

end architecture;
