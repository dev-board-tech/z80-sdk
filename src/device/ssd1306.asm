INCLUDE "dev/i2c_s_h.asm"

SECTION KERNEL_DRIVER_SSD1306_I2C

SSD1306_BIT_MASK_TABLE:
DEFB  0b00000001, 0b00000010, 0b00000100, 0b00001000, 0b00010000, 0b00100000, 0b01000000, 0b10000000


		GLOBAL i2cs_ssd1306_Init
		GLOBAL i2cs_ssd1306_get_size_x
		GLOBAL i2cs_ssd1306_get_size_y
		GLOBAL i2cs_ssd1306_SetPos
		GLOBAL i2cs_ssd1306_GetPos
		GLOBAL i2cs_ssd1306_WrBuffer
		
		GLOBAL i2cs_ssd1306_PutChar

;-----------------------------------------------------------------------
; Return:
; a = x screen size
;-----------------------------------------------------------------------
i2cs_ssd1306_get_size_x:
	ld a, 128;
	ret

;-----------------------------------------------------------------------
; Return:
; a = y screen size
;-----------------------------------------------------------------------
i2cs_ssd1306_get_size_y:
	ld a, 64;
	ret

;-----------------------------------------------------------------------
; Required:
; bc = x
; de = y
; iy = screen param pointer
; Altered:
; a
;-----------------------------------------------------------------------
i2cs_ssd1306_SetPos:
	ld a, c
	ld (iy + SSD1306_POS_X), a
	ld a, e
	ld (iy + SSD1306_POS_Y), a
	ret
	
;-----------------------------------------------------------------------
; Return:
; bc = x
; de = y
; iy = screen param pointer
; Altered:
; a
;-----------------------------------------------------------------------
i2cs_ssd1306_GetPos:
	ld a, (iy + SSD1306_POS_X)
	ld c, a
	xor b
	ld a, (iy + SSD1306_POS_Y)
	ld e, a
	xor d
	ret
	
;-----------------------------------------------------------------------
; Required:
; bc = Color
; iy = screen param pointer
; Altered:
; a
;-----------------------------------------------------------------------
i2cs_ssd1306_SetColorInk:
	ld (iy + SSD1306_COLOR_INK), bc
	ret
	
;-----------------------------------------------------------------------
; Return:
; bc = Color
; iy = screen param pointer
; Altered:
; a
;-----------------------------------------------------------------------
i2cs_ssd1306_GetColorInk:
	ld bc, (iy + SSD1306_COLOR_INK)
	ret
	
;-----------------------------------------------------------------------
; Return:
; iy = screen param pointer
; Altered:
; a
;-----------------------------------------------------------------------
i2cs_ssd1306_SetPixel:
	push de
	push hl
	ld e, (iy + SSD1306_POS_X)
	ld d, 0
	ld a, e
	and 0x7F
	ld e, a
	ld hl, iy
	add hl, SSD1306_VBUFFER
	add hl, de
	ld a, (iy + SSD1306_POS_Y)
	and 0xF8
	ld e, a
	sla e
	rl d
	sla e
	rl d
	sla e
	rl d
	sla e
	rl d
	add hl, de
	push hl
	ld a, (iy + SSD1306_POS_Y)
	and 0x07
	ld e, a
	ld d, 0
	ld hl, SSD1306_BIT_MASK_TABLE
	add hl, de
	ld a, (hl); Get byte from mask table
	pop hl
	ld d, (hl)
	ld e, (iy + SSD1306_COLOR_INK + 0)
	bit 0, e; Check if color is different than zero
	jr nz,i2cs_ssd1306_LetSetBufferBit
	neg
	and d; Clear the targeted bit in the buffer
	jr i2cs_ssd1306_SkipSetBufferBit
i2cs_ssd1306_LetSetBufferBit:
	or d; Set the targeted bit in the buffer
i2cs_ssd1306_SkipSetBufferBit:
	ld (hl), a
	pop hl
	pop de
	ret
;-----------------------------------------------------------------------
; Required:
; a = command to send
; hl = buffer address
; Return:
; Flag C = 0' if success, 1' if error
; Altered:
; a
;-----------------------------------------------------------------------
i2cs_ssd1306_WrCmd:
	push de
	ld d, a
	ld a, SSD1306_I2C_ADDRESS
	ld (iy + SSD1306_CBUFFER + 0), a
	ld a, 0
	ld (iy + SSD1306_CBUFFER + 1), a
	ld a, d
	ld (iy + SSD1306_CBUFFER + 2), a
	ld de, 3
	call i2cs_W
	pop de
	ret
;-----------------------------------------------------------------------
; Required:
; hl = buffer address
; Return:
; Flag C = 0' if success, 1' if error
; Altered:
; a
;-----------------------------------------------------------------------
i2cs_ssd1306_WrBuffer:
	push bc
	push hl
	
	ld hl, iy
	add hl, SSD1306_CBUFFER
	
	ld a, SSD1306_COLUMNADDR
	call i2cs_ssd1306_WrCmd
	ld a, 0
	call i2cs_ssd1306_WrCmd
	ld a, 127
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_PAGEADDR
	call i2cs_ssd1306_WrCmd
	ld a, 0
	call i2cs_ssd1306_WrCmd
	ld a, 7
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_I2C_ADDRESS
	ld (iy + SSD1306_VBUFFER - 2), a
	ld a, 0x40
	ld (iy + SSD1306_VBUFFER - 1), a
	ld de, SSD1306_VBUFFER_LEN + 2
	ld hl, iy
	add hl, SSD1306_VBUFFER - 2
	call i2cs_W
	
	pop hl
	pop bc
	ret
;-----------------------------------------------------------------------
; Required:
; Return:
; Flag C = 0' if success, 1' if error
; Altered:
; a
;-----------------------------------------------------------------------
i2cs_ssd1306_Init:
	push bc
	push hl
	BOARD_LOAD_IO_ADDR(SIOA_ADDRESS)
	
	ld hl, iy
	add hl, SSD1306_CBUFFER

	ld a, SSD1306_DISPLAYOFF
	call i2cs_ssd1306_WrCmd
	ld a, SSD1306_SETDISPLAYCLOCKDIV
	call i2cs_ssd1306_WrCmd
	ld a, 0x80
	call i2cs_ssd1306_WrCmd

	ld a, SSD1306_SETMULTIPLEX
	call i2cs_ssd1306_WrCmd
	ld a, 64
	call i2cs_ssd1306_WrCmd

	ld a, SSD1306_SETDISPLAYOFFSET
	call i2cs_ssd1306_WrCmd
	ld a, 0x00
	call i2cs_ssd1306_WrCmd
	ld a, SSD1306_SETSTARTLINE | 0x3F
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_CHARGEPUMP
	call i2cs_ssd1306_WrCmd
	ld a, 0x14
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_MEMORYMODE
	call i2cs_ssd1306_WrCmd
	ld a, 0x00
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_SEGREMAP | 0x01
	call i2cs_ssd1306_WrCmd
	ld a, SSD1306_COMSCANDEC
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_SETCOMPINS
	call i2cs_ssd1306_WrCmd
	ld a, 0x12
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_SETCONTRAST
	call i2cs_ssd1306_WrCmd
	ld a, 0xCF
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_SETPRECHARGE
	call i2cs_ssd1306_WrCmd
	ld a, 0xF1
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_SETVCOMDETECT
	call i2cs_ssd1306_WrCmd
	ld a, 0x40
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_DISPLAYALLON_RESUME
	call i2cs_ssd1306_WrCmd

	ld a, SSD1306_NORMALDISPLAY
	call i2cs_ssd1306_WrCmd
	
	ld a, SSD1306_DEACTIVATE_SCROLL
	call i2cs_ssd1306_WrCmd
	
	DELAYMS(2)
	
	ld a, SSD1306_DISPLAYON
	call i2cs_ssd1306_WrCmd
	pop hl
	pop bc
	ret
	
	
	
; startscrollright
; Activate a right handed scroll for rows start through stop
; Hint, the display is 16 rows tall. To scroll the whole display, run:
; ssd1306_scrollright(0x00, 0x0F)
;void ssd1306_startscrollright(unsigned int start, unsigned int stop)
;{
;	ssd1306_command(SSD1306_RIGHT_HORIZONTAL_SCROLL);
;	ssd1306_command(0X00);
;	ssd1306_command(start);
;	ssd1306_command(0X00);
;	ssd1306_command(stop);
;	ssd1306_command(0X00);
;	ssd1306_command(0XFF);
;	ssd1306_command(SSD1306_ACTIVATE_SCROLL);
;}

; startscrollleft
; Activate a right handed scroll for rows start through stop
; Hint, the display is 16 rows tall. To scroll the whole display, run:
; ssd1306_scrollright(0x00, 0x0F)
;void ssd1306_startscrollleft(unsigned int start, unsigned int stop)
;{
;	ssd1306_command(SSD1306_LEFT_HORIZONTAL_SCROLL);
;	ssd1306_command(0X00);
;	ssd1306_command(start);
;	ssd1306_command(0X00);
;	ssd1306_command(stop);
;	ssd1306_command(0X00);
;	ssd1306_command(0XFF);
;	ssd1306_command(SSD1306_ACTIVATE_SCROLL);
;}

; startscrolldiagright
; Activate a diagonal scroll for rows start through stop
; Hint, the display is 16 rows tall. To scroll the whole display, run:
; ssd1306_scrollright(0x00, 0x0F)
;void ssd1306_startscrolldiagright(unsigned int start, unsigned int stop)
;{
;	ssd1306_command(SSD1306_SET_VERTICAL_SCROLL_AREA);
;	ssd1306_command(0X00);
;	ssd1306_command(SSD1306_LCDHEIGHT);
;	ssd1306_command(SSD1306_VERTICAL_AND_RIGHT_HORIZONTAL_SCROLL);
;	ssd1306_command(0X00);
;	ssd1306_command(start);
;	ssd1306_command(0X00);
;	ssd1306_command(stop);
;	ssd1306_command(0X01);
;	ssd1306_command(SSD1306_ACTIVATE_SCROLL);
;}

; startscrolldiagleft
; Activate a diagonal scroll for rows start through stop
; Hint, the display is 16 rows tall. To scroll the whole display, run:
; ssd1306_scrollright(0x00, 0x0F)
;void ssd1306_startscrolldiagleft(unsigned int start, unsigned int stop)
;{
;	ssd1306_command(SSD1306_SET_VERTICAL_SCROLL_AREA);
;	ssd1306_command(0X00);
;	ssd1306_command(SSD1306_LCDHEIGHT);
;	ssd1306_command(SSD1306_VERTICAL_AND_LEFT_HORIZONTAL_SCROLL);
;	ssd1306_command(0X00);
;	ssd1306_command(start);
;	ssd1306_command(0X00);
;	ssd1306_command(stop);
;	ssd1306_command(0X01);
;	ssd1306_command(SSD1306_ACTIVATE_SCROLL);
;}

;void ssd1306_stopscroll(void)
;{
;	ssd1306_command(SSD1306_DEACTIVATE_SCROLL);
;}

; Dim the display
; dim = true: display is dimmed
; dim = false: display is normal
;void ssd1306_dim(unsigned int dim)
;{
;	unsigned int contrast;
;
;	if (dim) {
;		contrast = 0;	// Dimmed display
;	} else {
;		if (_vccstate == SSD1306_EXTERNALVCC) {
;			contrast = 0x9F;
;		} else {
;			contrast = 0xCF;
;		}
;	}
;	// the range of contrast to too small to be really useful
;	// it is useful to dim the display
;	ssd1306_command(SSD1306_SETCONTRAST);
;	ssd1306_command(contrast);
;}

i2cs_ssd1306_PutChar:
	ret
	
	
	
	
	

