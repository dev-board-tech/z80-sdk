INCLUDE "lib/gfxCharTable6x8.asm"

;-----------------------------------------------------------------------
; Required:
; a = char
; bc = Color
; hl = Character table
; iy = screen param pointer
; Altered:
; a
;-----------------------------------------------------------------------
draw_Char:
	push iy
	sub (iy + 4)
	push hl
	ld l, a
	ld h, 0
	add hl, hl
	ld de, hl
	add hl, hl
	add hl, de
	ld bc, hl
	pop hl ; Pop table address
	add hl, de
	
	
	pop iy
	ret
