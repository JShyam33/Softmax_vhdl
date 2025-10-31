----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06/23/2025 09:33:10 AM
-- Design Name: 
-- Module Name: softmax_nnlut - Behavioral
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

use work.utils.all;

entity softmax_nnlut is
    generic(
        DATA_WIDTH : integer  := 12;
        N: integer := 10
    );

    port (
      clk : in std_logic;
      rst : in std_logic;
      input : in std_logic_vector(DATA_WIDTH -1 downto 0);
      valid_in : in std_logic;
      output : out std_logic_vector(DATA_WIDTH -1 downto 0);
      valid_out : out std_logic;
      done : out std_logic := '0'      
    );
end softmax_nnlut;

architecture Behavioral of softmax_nnlut is 
    
    type vector_array_sm is array (0 to N-1) of std_logic_vector(DATA_WIDTH-1 downto 0);
    signal temp_data : vector_array_sm;
    component search_idx 
        port (
        clk   : in  std_logic;
        rst   : in  std_logic;
        din   : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        idx  : out integer
      );
      end component;
    
    component exp_lut
        port (
        clk   : in  std_logic;
        rst   : in  std_logic;
        din   : in  std_logic_vector(DATA_WIDTH-1 downto 0);
        idx   : in  integer;
        dout  : out std_logic_vector(DATA_WIDTH-1 downto 0)
      );
    end component;
    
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
      
      component max_tree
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
      end component;
      
      component sum_array
      generic (
        N      : positive;  -- number of elements to add
        W      : positive;   -- width of each input vector
        STAGES : positive
      );
      port (
        A       : in  vector_array(0 to N-1);
        SUM_OUT : out std_logic_vector( W+STAGES-1 downto 0 )
      );
      end component;
      
     
      component IntAddSub_w12_XsY_Freq200_uid2
       port (X : in  std_logic_vector(11 downto 0);
          Y : in  std_logic_vector(11 downto 0);
          R : out  std_logic_vector(12 downto 0)   );
      end component;
      
      component FPDiv_4_8_Freq200_uid2
        port (clk : in std_logic;
          X : in  std_logic_vector(4+8+2 downto 0);
          Y : in  std_logic_vector(4+8+2 downto 0);
          R : out  std_logic_vector(4+8+2 downto 0)   );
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
      
    type int_array is array (0 to N-1) of integer;
    
    signal data : vector_array(0 to N-1)(DATA_WIDTH-1 downto 0);
    
    signal max_val : std_logic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
    signal max_out : std_logic_vector(DATA_WIDTH - 1 downto 0) := (others => '0');
    signal idxs_out : int_array;
    signal selected_idxs : int_array;
    
    signal data_sub : vector_array(0 to N-1)(DATA_WIDTH - 1 downto 0);
    signal data_sub_out : vector_array(0 to N-1)(DATA_WIDTH downto 0);
    
    signal exp_res : vector_array(0 to N-1)(DATA_WIDTH-1 downto 0);
    signal exp_res_reg : vector_array(0 to N-1)(DATA_WIDTH-1 downto 0);
    
    signal reshape_arr : vector_array(0 to N-1)(DATA_WIDTH+2 downto 0);
    signal reshape_arr_1 : vector_array(0 to N-1)(DATA_WIDTH+STAGES downto 0);
    
    
    signal sum_res : std_logic_vector(DATA_WIDTH+STAGES -1 downto 0);
    signal sum_div : std_logic_vector(DATA_WIDTH+2 downto 0);
    
    signal data_out : vector_array(0 to N-1)(DATA_WIDTH+2 downto 0) := (others => (others => '0'));
    signal data_out_reg : vector_array(0 to N-1)(DATA_WIDTH-1 downto 0) := (others => (others => '0'));
    
    signal o_valid : std_logic:= '0';
    signal read_idx : integer := -1;
    signal write_idx : integer := -1;
    signal data_out_ready : std_logic := '0';
     
begin

    inc_read: process(clk,rst)
    begin
        if rst = '1' then
            read_idx <= -1;
        else
            if rising_edge(clk) then
                if read_idx < N-1 then
                    read_idx <= read_idx + 1;
                    if read_idx > N -1 then
                        read_idx <= N-1;
                    end if;
                end if;
            end if;
        end if;
    end process inc_read;
    
    read_proc : process(clk,rst)
    begin
        if rst = '1' then
            if read_idx > -1 and read_idx <= N-1 then
                data(read_idx) <= (others => '0');
            end if;
        else    
            if rising_edge(clk) then
                if read_idx > -1 and read_idx <= N-1 then 
                    data(read_idx) <= input;
                end if;                    
            end if;
        end if; 
    end process read_proc;
    
    
      gen_max_tree: max_tree
      generic map(
        WIDTH=> DATA_WIDTH,
        N=> N 
      )
      port map(
            clk => clk,
            rst => rst,
            data_in => data,
            max_out => max_out,
            o_valid => o_valid
            
          );
      
      reg_max: process(clk,rst)
      begin
          if rst = '1' then
                max_val <= (others => '0');
          else
              if rising_edge(clk) then
                if o_valid = '1' then 
                    max_val <= max_out;
                end if;
              end if;
          end if;
      end process reg_max;      
      
      
      
      gen_calc: for i in 0 to N - 1 generate
        gen_sub: IntAddSub_w12_XsY_Freq200_uid2
        port map(
            X=> data(i),
            Y=> max_val,
            R=> data_sub_out(i)
        );        
      end generate;
      
      reg_sub: process(clk,rst)
         variable sub_idx : integer := 0;
      begin
        if rst = '1' then
           data_sub <= (others => (others => '0'));
            sub_idx := 0;
        else
            if rising_edge(clk) then
                for i in 0 to N-1 loop
                    data_sub(i) <= data_sub_out(i)(DATA_WIDTH downto 1);
                end loop;
             end if;
        end if;
        
      end process;
      
      reg_id: process(clk,rst)         
      begin
        if rst = '1' then
            selected_idxs <= (others => 0);
        else
            if rising_edge(clk) then
                for idx in 0 to N-1 loop
                    selected_idxs(idx) <= idxs_out(idx); 
                end loop;                
            end if;
        end if;
        
      end process;
    
      gen_comps : for i in 0 to N-1 generate
        sel_idx :  search_idx PORT map
        (
            clk=> clk,
            rst => rst,
            din => data_sub(i),
            idx => idxs_out(i)
          );
        
        exp_comp : exp_lut PORT MAP
        (
            clk=> clk,
            rst => rst,
            din => data_sub(i),
            idx => idxs_out(i),
            dout => exp_res(i)
        );
    end generate;
    
    
    
    
      add_vecs: sum_array
       generic map(
        N      =>N,
        W      => DATA_WIDTH,
        STAGES => STAGES
      )
      port map(
        A      => exp_res,
        SUM_OUT =>sum_res
      );
      
      exp_reg: process(clk,rst)
      begin
        if rst = '1' then
            exp_res_reg <= (others =>(others => '0'));
        else
            if rising_edge(clk) then
                exp_res_reg <= exp_res;
            end if;
        end if;
      end process exp_reg;
    
    /*exp_res_done : process(clk, rst)
        variable sum_idx : integer := 0;
    begin
        if rst = '1' then
            sum_idx := 0;
            sum_res <= (others => '0');
        else
            if rising_edge(clk) then
                if sum_idx <= N - 1 then
                    sum_res <= std_logic_vector(resize(signed(sum_res) + signed(exp_res(sum_idx)), DATA_WIDTH));
                    sum_idx := sum_idx + 1;  
                end if;
            end if;
        end if;
    end process exp_res_done;
    reshape_comps : for i in 0 to N-1 generate 
        reshape_comp : FxPReshape
        GENERIC MAP(
            XI_MSB=>4,
            XI_LSB=>-8,
            YO_MSB=>4,
            YO_LSB=>-13
        )  
        PORT MAP
        (
            xi => exp_res(i),
            yo => reshape_arr_1(i)
        );
    end generate;
    
    add_tree : adder_tree
    generic map(
        N => N,
        W => DATA_WIDTH,
        STAGES => STAGES
      )
      port map(
        clk     => clk,
        data_in => reshape_arr_1,
        sum_out => sum_res
      );*/
   
    
    reshape_comps_1 : for i in 0 to N-1 generate 
        reshape_comp_1 : FxPReshape
        GENERIC MAP(
            XI_MSB=>4,
            XI_LSB=>-8,
            YO_MSB=>4,
            YO_LSB=>-11
        )  
        PORT MAP
        (
            xi => exp_res_reg(i),
            yo => reshape_arr(i)
        );
    end generate;
    
    
    reshape_comp_sum : FxPReshape
        GENERIC MAP(
            XI_MSB=>4,
            XI_LSB=>-12,
            YO_MSB=>4,
            YO_LSB=>-11
        )  
        PORT MAP
        (
            xi => sum_res,
            yo => sum_div
        );

    
    
    gen_divs : for i in 0 to N-1 generate 
        div_comp : FPDiv_4_8_Freq200_uid2 PORT MAP
        (
            clk=> clk,
            X=> reshape_arr(i),
            Y=> sum_div,
            R=> data_out(i)
        );
    end generate;
    
    data_reg: process(clk,rst)
    begin
        if rst = '1' then
            data_out_reg <= (others => (others => '0'));
            data_out_ready <= '0';
        else
            if rising_edge(clk) then
                for i in 0 to N-1 loop
                    if data_out(i) /= X"00" then
                        data_out_reg(i) <= data_out(i)(DATA_WIDTH downto 1);
                        data_out_ready <= '1';
                    end if; 
                end loop;
            end if;
        end if;
    end process data_reg;
    
    write_idx_proc: process(clk,rst)        
    begin
        if rst = '1' then
            write_idx <= -1;
        else
            if rising_edge(clk) then
                if data_out_ready = '1' then
                    if write_idx < N-1 then
                        write_idx <= write_idx + 1;
                        if write_idx > N -1 then
                            write_idx <= N-1;
                        end if; 
                    end if; 
                end if; 
            end if;
        end if;
    end process;
    
    
    write_proc: process(clk,rst)        
    begin
        if rst = '1' then
            valid_out <= '0';
            done <= '0';
        else
            if rising_edge(clk) then
                if done = '0' and data_out_ready = '1' then
                    if write_idx > -1 and write_idx <= N - 1 then
                        output <= data_out_reg(write_idx);
                        valid_out <= '1';
                        if write_idx = N - 1 then
                            done <= '1';
                            valid_out <= '0';
                        end if;
                    end if;
                end if;
            end if;
        end if;
    end process write_proc;
     
end Behavioral;





