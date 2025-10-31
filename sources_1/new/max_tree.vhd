library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.utils.all;

-- A recursive max-tree: finds the maximum of an arbitrary number of vectors
entity max_tree is
  generic (
    WIDTH : positive := 12;   -- bit-width of each element
    N     : positive := 10    -- number of elements (can be any >0)
  );
  port (
    clk : std_logic;
    rst : std_logic;
    data_in : vector_array(0 to N-1)(WIDTH-1 downto 0);
    max_out : out std_logic_vector(WIDTH-1 downto 0);
    o_valid : out std_logic
  );
end entity max_tree;

architecture structural of max_tree is
  -- subtype and array type for convenience
  /*subtype slv_t is std_logic_vector(WIDTH-1 downto 0);
  type slv_array_t is array (natural range <>) of slv_t;

  -- number of pairwise comparisons
  constant PAIRS    : natural := N / 2;
  -- 1 if N is odd, else 0
  constant remainder      : natural := N mod 2;
  -- size of intermediate array: pairs + possible lone element
  constant NEXT_N   : natural := PAIRS + remainder;

  signal tmp : vector_array(0 to NEXT_N-1)(WIDTH-1 downto 0);*/
    signal idx : integer := -1;
    signal curr_max : signed(WIDTH -1 downto 0):= (others => '0');
    signal curr_data : signed(WIDTH - 1 downto 0):= (others => '0');
    signal o_max_done : std_logic := '0';
begin
  
  
  data_input: process(clk,rst)
  begin
    if rst = '1' then
        curr_data <= (others => '0');
    else
        if rising_edge(clk) then
            if idx > -1 and idx <= N-1 then
                curr_data <= signed(data_in(idx));               
            end if;
        end if;
    end if;
  end process data_input;   
     
  max_idx: process(clk,rst)
  begin
    if rst = '1' then
        curr_max <= (others => '0');
        o_max_done <= '0';
    else
        if rising_edge(clk) then
            if curr_data > curr_max then
                curr_max <= curr_data; 
            end if;
            if idx = N-1 then
                o_max_done <= '1';
            end if;
        end if;
    end if;
  end process max_idx;  
 
  get_max: process(clk, rst)
  begin
    if rst = '1' then
        idx <= -1;
    else
        if rising_edge(clk) then
            if idx < N - 1 then
                idx <= idx + 1;
                if idx > N-1 then
                    idx <= N - 1;
                end if;    
            end if; 
        end if;
    end if;
  end process get_max;
  
  out_max: process(clk,rst)
  begin
    if rst = '1' then
        o_valid <= '0';
    else
        if rising_edge(clk) then
            if o_max_done = '1' then
                max_out <= std_logic_vector(curr_max);
                o_valid <= '1';
            end if;
        end if;
    end if;
  end process out_max; 
  

  /*-- Base case: only one element
  base_case: if N = 1 generate
    max_out <= data_in(0);
  end generate base_case;

  -- Recursive case: more than one element
  recursive_case: if N > 1 generate
    -- Compare each pair and select the larger
    gen_cmp: for i in 0 to PAIRS-1 generate
      cmp_proc: process(clk, rst)
      begin
        if rst = '1' then
        else
            if rising_edge(clk) then
                if data_in(2*i) >= data_in(2*i+1) then
                  tmp(i) <= data_in(2*i);
                else
                  tmp(i) <= data_in(2*i+1);
                end if;
            end if;
        end if;
      end process cmp_proc;
    end generate gen_cmp;

    -- If odd number, pass the last element unpaired
    odd_party: if remainder = 1 generate
      tmp(NEXT_N-1) <= data_in(N-1);
    end generate odd_party;

    -- Recurse on the reduced array
    u_max: entity work.max_tree
      generic map (
        WIDTH => WIDTH,
        N     => NEXT_N
      )
      port map (
        clk => clk,
        rst => rst,
        data_in => tmp,
        max_out => max_out
      );
  end generate recursive_case;*/

end architecture structural;
