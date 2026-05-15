; Map season tracking - stores last-visited season per map (2 bits each).
; Data lives in SRAM (sMapSeasons), not WRAM, to avoid bank 1 overflow.

GetFlatMapIndex:
; Convert (wMapGroup, wMapNumber) to a flat index in de.
	ld a, [wMapGroup]
	dec a
	ld c, a
	ld b, 0
	sla c
	rl b ; bc = (group-1) * 2
	ld hl, MapGroupOffsets
	add hl, bc
	ld a, [hli]
	ld d, [hl]
	ld e, a ; de = group base offset
	ld a, [wMapNumber]
	dec a
	add e
	ld e, a
	ret nc
	inc d
	ret

SetMapSeason::
; Store current season in the 2-bit slot for the current map in SRAM.
	call GetFlatMapIndex ; de = flat index
	call GetSeason       ; a = season (0-3)
	push af
	; compute byte offset and bit position
	ld a, e
	and 3
	add a ; a = bit position (0, 2, 4, or 6)
	ld b, a ; b = shift count
	srl d
	rr e
	srl d
	rr e ; de = byte offset
	pop af
	ld c, a ; c = season value
	; enable SRAM
	push bc
	push de
	ld a, BANK(sMapSeasons)
	call GetSRAMBank
	pop de
	pop bc
	; address the byte
	ld hl, sMapSeasons
	add hl, de
	; build mask and shifted value
	ld a, %00000011
	ld d, c ; d = season value
	ld e, b ; e = shift count
	inc e
.shift
	dec e
	jr z, .apply
	sla d
	add a
	jr .shift
.apply
	cpl ; invert mask to clear target bits
	and [hl] ; clear old season bits
	or d  ; set new season bits
	ld [hl], a
	jmp CloseSRAM

GetMapSeason::
; Return the last-visited season for the current map in a (0-3).
; Reads from SRAM.
	call GetFlatMapIndex ; de = flat index
	ld a, e
	and 3
	add a ; a = bit position (0, 2, 4, or 6)
	ld b, a ; b = shift count
	srl d
	rr e
	srl d
	rr e ; de = byte offset
	; enable SRAM
	push bc
	push de
	ld a, BANK(sMapSeasons)
	call GetSRAMBank
	pop de
	pop bc
	; address the byte
	ld hl, sMapSeasons
	add hl, de
	ld a, [hl]
	call CloseSRAM
	; shift right by b positions
	inc b
.shift
	dec b
	jr z, .done
	srl a
	jr .shift
.done
	and %00000011
	ret

CheckMapSeasonChanged::
; Compare last-visited season with current season.
; Return a = TRUE if different, a = 0 if same.
	call GetMapSeason
	ld b, a
	call GetSeason
	cp b
	jr nz, .changed
	xor a
	ret
.changed
	ld a, TRUE
	ret

; Cumulative map count at the start of each group (word entries).
MapGroupOffsets:
	dw   0 ; group  1 (16 maps)
	dw  16 ; group  2 (13 maps)
	dw  29 ; group  3 (86 maps)
	dw 115 ; group  4 (17 maps)
	dw 132 ; group  5 (10 maps)
	dw 142 ; group  6 (22 maps)
	dw 164 ; group  7 (21 maps)
	dw 185 ; group  8 ( 7 maps)
	dw 192 ; group  9 ( 8 maps)
	dw 200 ; group 10 (15 maps)
	dw 215 ; group 11 (35 maps)
	dw 250 ; group 12 (19 maps)
	dw 269 ; group 13 ( 7 maps)
	dw 276 ; group 14 (11 maps)
	dw 287 ; group 15 (10 maps)
	dw 297 ; group 16 (11 maps)
	dw 308 ; group 17 (21 maps)
	dw 329 ; group 18 (25 maps)
	dw 354 ; group 19 (12 maps)
	dw 366 ; group 20 ( 7 maps)
	dw 373 ; group 21 (67 maps)
	dw 440 ; group 22 ( 9 maps)
	dw 449 ; group 23 (18 maps)
	dw 467 ; group 24 (15 maps)
	dw 482 ; group 25 (20 maps)
	dw 502 ; group 26 (12 maps)
	dw 514 ; group 27 ( 8 maps)
	dw 522 ; group 28 ( 7 maps)
	dw 529 ; group 29 ( 2 maps)
	dw 531 ; group 30 (18 maps)
	dw 549 ; group 31 (29 maps)
	dw 578 ; group 32 ( 9 maps)
	dw 587 ; group 33 ( 6 maps)
	dw 593 ; group 34 ( 4 maps)
	dw 597 ; group 35 ( 2 maps)
	dw 599 ; group 36 ( 6 maps)
	dw 605 ; group 37 ( 2 maps)
	assert 605 + 2 == NUM_FLAT_MAPS, "NUM_FLAT_MAPS is stale; update it and MapGroupOffsets"
