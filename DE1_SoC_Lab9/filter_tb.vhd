library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use ieee.numeric_std.all;
use STD.textio.all;

entity filter_tb is
end entity;

architecture arch of filter_tb is
  component audio_filter is
    port (
      clk, reset_n : in std_logic;
      write        : in std_logic;
      address      : in std_logic;
      data_in      : in std_logic_vector(15 downto 0);
      data_out     : out std_logic_vector(15 downto 0)
    );
  end component;

  constant period : time := 20 ns;

  signal clk       : std_logic                     := '0';
  signal reset_n   : std_logic                     := '0';
  signal filter_en : std_logic                     := '0';
  signal address   : std_logic                     := '0';
  signal data_in   : std_logic_vector(15 downto 0) := (others => '0');
  signal data_out  : std_logic_vector(15 downto 0) := (others => '0');
  type audio is array (0 to 39) of signed(15 downto 0);

begin
  --port map
  uut : audio_filter
  port map
  (
    clk      => clk,
    reset_n  => reset_n,
    write    => filter_en,
    address  => address,
    data_in  => data_in,
    data_out => data_out
  );

  -- clock process
  clock : process
  begin
    clk <= not clk;
    wait for period/2;
  end process;

  --stim process
  stimulus : process is
    file read_file            : text open read_mode is "one_cycle_200_8k.csv";
    file results_file         : text open write_mode is "output_waveform.csv";
    variable lineIn           : line;
    variable lineOut          : line;
    variable readValue        : integer := 0;
    variable writeValue       : integer := 0;
    variable audioSampleArray : audio   := (others => (others => '0'));
    variable sim_done         : boolean := false;
  begin
    wait for 100 ns;
    reset_n <= '1';
    wait for 100 ns;
    -- Read data from file into an array
    for i in 0 to 39 loop
      readline(read_file, lineIn);
      read(lineIn, readValue);
      audioSampleArray(i) := to_signed(readValue, 16);
      wait for 50 ns;
    end loop;
    file_close(read_file);


    --read to high pass filter first
    address <= '1';
    data_in <= x"0001";
    wait for period * 2;
    address <= '0';
    wait for period * 2;
    -- Apply the test data and put the result into an output file
    for j in 0 to 39 loop
      -- Your code here...
      -- Read the data from the array and apply it to Data_In
      data_in <= std_logic_vector(audioSampleArray(j));
      wait until clk = '0';
      filter_en <= '1';
      wait for period;
      filter_en <= '0';
      -- Remember to provide an enable pulse with each new sample
      -- Write filter output to file
      writeValue := to_integer(signed(data_out));
      write(lineOut, writeValue);
      writeline(results_file, lineOut);
      -- Your code here...
      wait for period * 3;
    end loop;

    --then read to low pass filter
    address <= '1';
    data_in <= x"0000";
    wait for period * 2;
    address <= '0';
    wait for period * 2;
    -- Apply the test data and put the result into an output file
    for j in 0 to 39 loop
      -- Your code here...
      -- Read the data from the array and apply it to Data_In
      data_in <= std_logic_vector(audioSampleArray(j));
      wait until clk = '0';
      filter_en <= '1';
      wait for period;
      filter_en <= '0';
      -- Remember to provide an enable pulse with each new sample
      -- Write filter output to file
      writeValue := to_integer(signed(data_out));
      write(lineOut, writeValue);
      writeline(results_file, lineOut);
      -- Your code here...
      wait for period * 3;
    end loop;
    
    file_close(results_file);
    -- end simulation
    sim_done := true;
    wait for 100 ns;
    -- last wait statement needs to be here to prevent the process
    -- sequence from restarting at the beginning
    wait;
  end process stimulus;

end architecture;