library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity exp_lut is
  generic (
    DATA_WIDTH : integer := 12;       -- bits per input/slope/intercept
    N_ENTRIES  : integer := 49      -- table rows
    
  );
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    din   : in  std_logic_vector(DATA_WIDTH-1 downto 0);
    idx   : in integer;
    dout  : out std_logic_vector(DATA_WIDTH-1 downto 0)
  );
end entity;

architecture rtl of exp_lut is

  -- arrays to hold the breakpoint table
  type slv_array is array (0 to N_ENTRIES-1) of std_logic_vector(DATA_WIDTH-1 downto 0);
  
  /*signal breakpoints : slv_array := ("100000000000",
"100111011011",
"101011110110",
"101011110110",
"101111001010",
"110001101101",
"110011010001",
"110100111010",
"110110110000",
"111000000000",
"111000101000",
"111001100000",
"111001100001",
"111001110011",
"111010000100",
"111010110111",
"111010110111",
"111010110111",
"111011011011",
"111011011011",
"111100000000",
"111100100001",
"111100101111",
"111101000011",
"111101000100",
"111101100100",
"111101111010",
"111110001000",
"111110010111",
"111110010111",
"111110010111",
"111110101011",
"111110101111",
"111110110010",
"111110110111",
"111110110111",
"111110110111",
"111110111000",
"111111000010",
"111111000011",
"111111000110",
"111111010100",
"111111010100",
"111111011101",
"111111011110",
"111111110010",
"111111110010",
"111111111111",
"111111111111"
);*/

  signal slopes      : slv_array := (
  "000000000000",
"000000000001",
"000000000101",
"000000000010",
"000000000101",
"000000001001",
"000000001100",
"000000010100",
"000000011111",
"000000100110",
"000000101100",
"000001000000",
"000000111101",
"000000110001",
"000001000001",
"000001011101",
"000001011100",
"000001001100",
"000001100001",
"000001010111",
"000001100101",
"000001110000",
"000001110011",
"000010001100",
"000010000011",
"000010010011",
"000010011101",
"000010100100",
"000010010101",
"000010010000",
"000010110001",
"000011000001",
"000010110011",
"000011000001",
"000011101111",
"000010101000",
"000010110011",
"000011000101",
"000011011111",
"000011000011",
"000011010010",
"000011101110",
"000011011100",
"000010110000",
"000011101001",
"000100101011",
"000011111010",
"000011110110",
"000011001100"
  );
  signal intercepts  : slv_array := (
  "000000000010",
"000000000111",
"000000011101",
"000000001110",
"000000011010",
"000000100111",
"000000110010",
"000001000111",
"000001100000",
"000001101110",
"000001111001",
"000010011001",
"000010010101",
"000010000010",
"000010011010",
"000010111110",
"000010111101",
"000010101000",
"000011000000",
"000010110101",
"000011000011",
"000011001100",
"000011001111",
"000011100001",
"000011011011",
"000011100100",
"000011101010",
"000011101101",
"000011100111",
"000011100101",
"000011110010",
"000011111000",
"000011110011",
"000011110111",
"000100000101",
"000011110000",
"000011110100",
"000011111001",
"000011111111",
"000011111000",
"000011111100",
"000100000000",
"000011111101",
"000011110111",
"000011111111",
"000100000011",
"000100000000",
"000100000000",
"000100000000"
  );
    
  
  signal x_signed : signed(DATA_WIDTH - 1 downto 0);
  signal sel_slope: signed(DATA_WIDTH - 1 downto 0);
  signal sel_intcpt: signed(DATA_WIDTH - 1 downto 0);
  signal mul_res: signed((DATA_WIDTH*2)-1 downto 0);
  signal add_res: signed((DATA_WIDTH*2)-1 downto 0);
  /*signal idx : integer;
    
    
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
    constant LOOP_MAX : integer := ceil_log2(N_ENTRIES);

    function bin_search_fixed(
      x   : signed(DATA_WIDTH - 1 downto 0);
      rom : slv_array
    ) return integer is
      variable lo  : integer := 0;
      variable hi  : integer := N_ENTRIES - 1;
      variable mid : integer;
    begin
      for i in 0 to LOOP_MAX-1 loop
        mid := (lo + hi + 1) / 2;
        if x < signed(rom(mid)) then
          hi := mid - 1;
        else
          lo := mid;
        end if;
      end loop;
      return lo;
    end function;*/
  
begin
  
  /*selec_idx: process(clk,rst)    
  begin
    if rising_edge(clk) then
      if rst = '1' then
        idx <= -1;
      else
        idx      <= bin_search_fixed(signed(din), breakpoints);
      end if;
    end if;
  end process selec_idx;
  */
  
  xsig: process(clk,rst)
  begin
    if rst = '1' then
    else
        if rising_edge(clk) then
            x_signed <= signed(din);
        end if;
   end if;
  end process xsig;
  
  select_data: process(clk,rst)
  begin 
    if rst = '1' then
        sel_slope <= (others => '0');
        sel_intcpt <= (others => '0');
    else
        if rising_edge(clk) then            
            if idx > -1 then
                sel_slope <= signed(slopes(idx));
                sel_intcpt <= signed(intercepts(idx));
            end if;
        end if;
    end if;
  end process select_data;
  

  -- Lookup & compute: for first bp > din, do slope*din + intercept, resized
  compute_mul: process(clk,rst)
  begin
    if rst = '1' then
        mul_res <= (others => '0');        
    else
        if rising_edge(clk) then
            mul_res <= resize(x_signed * sel_slope,mul_res'length);
        end if;
    end if;
  end process;
  
  add_mul: process(clk,rst)
  begin
    if rst = '1' then
        dout <= (others => '0');
    else
        if rising_edge(clk) then
            dout <= std_logic_vector(resize(mul_res + resize(sel_intcpt,mul_res), DATA_WIDTH));            
        end if;
    end if;
  end process;
  
  

end architecture;
