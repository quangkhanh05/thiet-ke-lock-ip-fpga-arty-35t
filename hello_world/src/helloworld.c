#include "xil_printf.h"
#include "xil_io.h"
#include "xparameters.h"
#include "xuartlite_l.h"
#include "sleep.h"

#define LOCK_BASEADDR XPAR_LOCK_IP_0_BASEADDR

#define REG_CTRL      0x00U  /* bit0: submit, bit1: relock, bit2: soft_reset */
#define REG_INPUT_PIN 0x04U  /* [15:0] PIN nhap vao (BCD 4 so) */
#define REG_SET_PIN   0x08U  /* [15:0] PIN cai dat  (BCD 4 so) */
#define REG_STATUS    0x0CU  /* bit0: unlocked, bit1: locked_out, [3:2]: wrong_cnt */

#define CTRL_SUBMIT   (1U << 0)
#define CTRL_RST      (1U << 2)

static void pulse_ctrl(u32 mask)
{
    Xil_Out32(LOCK_BASEADDR + REG_CTRL, mask);
    usleep(100);
    Xil_Out32(LOCK_BASEADDR + REG_CTRL, 0U);
    usleep(100);
}

static u16 read_pin_bcd(void)
{
    u16 bcd = 0;
    int count = 0;

    while (count < 4) {
        u8 c = XUartLite_RecvByte(STDIN_BASEADDRESS);
        if (c >= '0' && c <= '9') {
            bcd = (u16)((bcd << 4) | (c - '0'));
            count++;
        }
    }
    xil_printf("\r\n");
    return bcd;
}

int main(void)
{
    /* Reset ban dau va dat PIN mac dinh = 1234 */
    pulse_ctrl(CTRL_RST);
    Xil_Out32(LOCK_BASEADDR + REG_SET_PIN, 0x1234U);
    usleep(100);

    xil_printf("\r\n=== HE THONG KHOA MAT MA (PIN: 1234) ===\r\n");

    while (1) {
        u32 st = Xil_In32(LOCK_BASEADDR + REG_STATUS);
        u32 locked_out = (st >> 1) & 0x1U;

        if (locked_out) {
            xil_printf(" -> SAI 3 LAN! KHOA TAM 5 GIAY...\r\n");
            sleep(5);
            xil_printf(" -> Da het khoa, moi nhap lai.\r\n\r\n");
            continue;
        }

        xil_printf("Nhap PIN (4 so): ");
        u16 pin = read_pin_bcd();

        Xil_Out32(LOCK_BASEADDR + REG_INPUT_PIN, (u32)pin);
        usleep(10);
        pulse_ctrl(CTRL_SUBMIT);

        st = Xil_In32(LOCK_BASEADDR + REG_STATUS);
        u32 unlocked  = (st >> 0) & 0x1U;
        locked_out    = (st >> 1) & 0x1U;
        u32 wrong_cnt = (st >> 2) & 0x3U;

        if (unlocked) {
            xil_printf(" -> MO KHOA THANH CONG!\r\n\r\n");
        } else if (locked_out) {
            xil_printf(" -> NHAP SAI 3 LAN! KHOA TAM 5 GIAY...\r\n");
            sleep(5);
            xil_printf(" -> Da het khoa, moi nhap lai.\r\n\r\n");
        } else {
            xil_printf(" -> SAI MAT KHAU! (Lan %u/3)\r\n\r\n", wrong_cnt);
        }
    }

    return 0;
}