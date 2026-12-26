library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity lock_core is
    generic (
        -- Mac dinh 20 chu ky de de mo phong; nap kit 100MHz thi doi thanh 1000000000 (10s)
        LOCK_DURATION : integer := 20
    );
    port (
        clk        : in  std_logic;
        rst_n      : in  std_logic; -- Reset tich cuc muc thap (chuan AXI)
        submit     : in  std_logic; -- Xung xac nhan nhap ma
        relock     : in  std_logic; -- Lenh khoa lai
        pin_in     : in  std_logic_vector(15 downto 0); -- 4 so BCD nguoi dung nhap
        pin_set    : in  std_logic_vector(15 downto 0); -- Mat ma dung
        unlocked   : out std_logic;
        locked_out : out std_logic;
        wrong_cnt  : out std_logic_vector(1 downto 0);
        state_dbg  : out std_logic_vector(1 downto 0)
    );
end lock_core;

architecture Behavioral of lock_core is
    type state_t is (S_IDLE, S_UNLOCKED, S_LOCKOUT);
    signal state       : state_t := S_IDLE;
    signal err_count   : unsigned(1 downto 0) := (others => '0');
    signal lock_timer  : integer range 0 to LOCK_DURATION := 0;
    signal submit_prev : std_logic := '0';
    signal submit_rise : std_logic;
begin
    -- Phat hien canh len cua tin hieu submit de tranh tinh nhieu lan khi giu nut
    submit_rise <= submit and (not submit_prev);

    process(clk)
    begin
    if rising_edge(clk) then
    if rst_n = '0' then
    state       <= S_IDLE;
    err_count   <= (others => '0');
    lock_timer  <= 0;
    submit_prev <= '0';
    else
    submit_prev <= submit;

    case state is
    when S_IDLE =>
    lock_timer <= 0;
    if submit_rise = '1' then
    if pin_in = pin_set then
    err_count <= (others => '0');
    state     <= S_UNLOCKED;
    else
    if err_count = 2 then
       -- Day la lan sai thu 3 -> Khoa tam
     err_count  <= to_unsigned(3, 2);
     lock_timer <= LOCK_DURATION;
     state      <= S_LOCKOUT;
     else
     err_count <= err_count + 1;
     end if;
     end if;
     end if;

  when S_UNLOCKED =>
  if relock = '1' then
   state <= S_IDLE;
   end if;
   when S_LOCKOUT =>
 if lock_timer > 0 then
    lock_timer <= lock_timer - 1;
  else
     err_count <= (others => '0');
     state     <= S_IDLE;
   end if;
   end case;
   end if;
   end if;
   end process;

    -- Tin hieu ngo ra
    unlocked   <= '1' when state = S_UNLOCKED else '0';
    locked_out <= '1' when state = S_LOCKOUT  else '0';
    wrong_cnt  <= std_logic_vector(err_count);

     with state select
     state_dbg <= "00" when S_IDLE,
                  "01" when S_UNLOCKED,
                  "10" when S_LOCKOUT,
                 "11" when others;
end Behavioral;