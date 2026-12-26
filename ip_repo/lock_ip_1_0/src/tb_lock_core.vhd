library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_lock_core is
end tb_lock_core;

architecture Behavioral of tb_lock_core is
    signal clk        : std_logic := '0';
    signal rst_n      : std_logic := '0';
    signal submit     : std_logic := '0';
    signal relock     : std_logic := '0';
    signal pin_in     : std_logic_vector(15 downto 0) := x"0000";
    signal pin_set    : std_logic_vector(15 downto 0) := x"1234";
    signal unlocked   : std_logic;
    signal locked_out : std_logic;
    signal wrong_cnt  : std_logic_vector(1 downto 0);
    signal state_dbg  : std_logic_vector(1 downto 0);

    constant CLK_PERIOD : time := 10 ns;
    begin
    uut: entity work.lock_core
    generic map ( LOCK_DURATION => 15  )
    port map (
clk        => clk,
rst_n      => rst_n,
 submit     => submit,
 relock     => relock,
pin_in     => pin_in,
pin_set    => pin_set,
unlocked   => unlocked,
locked_out => locked_out,
wrong_cnt  => wrong_cnt,
state_dbg  => state_dbg
        );

    -- Tao xung clock 100 MHz
clk_process : process
begin
clk <= '0';
  wait for CLK_PERIOD / 2;
 clk <= '1';
wait for CLK_PERIOD / 2;
 end process;

    -- Kich ban kiem thu
 stim_proc: process
 procedure press_submit(constant code : in std_logic_vector(15 downto 0)) is
begin
 pin_in <= code;
 wait for CLK_PERIOD;
 submit <= '1';
wait for CLK_PERIOD;
submit <= '0';
 wait for CLK_PERIOD * 2;
end procedure;
begin
        -- 1. Reset he thong
 rst_n <= '0';
 wait for CLK_PERIOD * 3;
rst_n <= '1';
wait for CLK_PERIOD * 2;

        -- 2. Nhap sai 3 lan lien tiep
press_submit(x"0001"); -- Sai lan 1 -> wrong_cnt = 1
press_submit(x"0002"); -- Sai lan 2 -> wrong_cnt = 2
press_submit(x"0003"); -- Sai lan 3 -> wrong_cnt = 3, locked_out = 1

        -- 3. Thu nhap mat ma DUNG trong luc dang bi khoa tam (phai bi bo qua)
 press_submit(x"1234");

        -- 4. Cho het thoi gian khoa tam (15 chu ky)
 wait for CLK_PERIOD * 18;

        -- 5. Nhap mat ma DUNG sau khi het khoa -> unlocked = 1
 press_submit(x"1234");

        -- 6. Khoa lai thu cong
wait for CLK_PERIOD * 2;
relock <= '1';
wait for CLK_PERIOD;
relock <= '0';

wait for CLK_PERIOD * 5;
 wait;
 end process;
end Behavioral;