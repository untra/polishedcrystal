; Calendar helper routines for the seasonal calendar system.
; All dates are derived from wCurDay (0-111) at runtime.
; Season = wCurDay / 28, Date = (wCurDay % 28) + 1

GetSeason::
; Return the current season (0-3) in a.
; 0=Spring, 1=Summer, 2=Fall, 3=Winter
	ld a, [wCurDay]
	ld c, 0
.div
	sub DAYS_PER_SEASON
	jr c, .done
	inc c
	jr .div
.done
	ld a, c
	ret

GetDayOfSeason::
; Return the current day within the season (1-28) in a.
	ld a, [wCurDay]
.mod
	sub DAYS_PER_SEASON
	jr nc, .mod
	add DAYS_PER_SEASON
	inc a ; 1-based
	ret

GetSeasonAndDate::
; Return season in b, date (1-28) in a.
	ld a, [wCurDay]
	ld b, 0
.div
	sub DAYS_PER_SEASON
	jr c, .done
	inc b
	jr .div
.done
	add DAYS_PER_SEASON
	inc a ; 1-based
	ret

CheckHoliday::
; Check if the current date matches a holiday.
; Return holiday ID in a (0 = no holiday).
	call GetSeasonAndDate
	; b = season, a = date
	ld c, a ; c = date
	ld hl, HolidayTable
.loop
	ld a, [hli]
	and a
	ret z ; end of table, a = 0 (no holiday)
	ld d, a ; d = holiday ID
	ld a, [hli] ; season
	cp b
	jr nz, .skip_date
	ld a, [hli] ; start date
	cp c
	jr z, .found
	jr nc, .next ; start > current, skip
	ld a, [hli] ; end date
	cp c
	jr c, .loop ; end < current, skip
.found
	ld a, d ; holiday ID
	ret
.skip_date
	inc hl
.next
	inc hl
	jr .loop

CheckSeasonalWeather::
; Check if the current map has a seasonal weather override.
; Input: wMapGroup, wMapNumber
; Output: carry set if override applies, a = OW_WEATHER_* or OW_WEATHER_FORCE_CLEAR
;         carry clear if no override
	call GetSeason
	ld e, a ; e = season index (0-3)
	ld d, 0
	; Check simple table first
	ld hl, SeasonalWeatherTable
.simple_loop
	ld a, [hli]
	cp -1
	jr z, .check_special
	ld b, a ; map group
	ld a, [wMapGroup]
	cp b
	jr nz, .simple_skip
	ld a, [hli] ; map number
	ld b, a
	ld a, [wMapNumber]
	cp b
	jr nz, .simple_skip_weather
	; found the map - index into the 4 weather bytes by season
	add hl, de
	ld a, [hl]
	cp SEASONAL_WEATHER_NONE
	jr z, .not_found ; no override this season
	scf
	ret
.simple_skip
	inc hl ; skip map number
.simple_skip_weather
	; skip 4 weather bytes
	inc hl
	inc hl
	inc hl
	inc hl
	jr .simple_loop

.check_special
	; Check the special rules table
	ld hl, SeasonalWeatherSpecialTable
.special_loop
	ld a, [hli]
	cp -1
	jr z, .not_found
	ld b, a
	ld a, [wMapGroup]
	cp b
	jr nz, .special_skip
	ld a, [hli] ; map number
	ld b, a
	ld a, [wMapNumber]
	cp b
	jr nz, .special_skip_ptr
	; found - tail call the handler via pointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl
.special_skip
	inc hl ; skip map number
.special_skip_ptr
	inc hl ; skip pointer low
	inc hl ; skip pointer high
	jr .special_loop

.not_found
	xor a
	ret ; carry clear

CyclingRoadWeather:
; Summer weekends = sunny, Winter weekdays = rain
	call GetSeason
	cp SEASON_SUMMER
	jr z, .check_weekend
	cp SEASON_WINTER
	jr z, .check_weekday
	; Spring/Fall: no override
	xor a
	ret
.check_weekend
	call GetWeekday
	cp SATURDAY
	jr z, .force_clear
	cp SUNDAY
	jr z, .force_clear
	; weekday in summer: no override
	xor a
	ret
.check_weekday
	call GetWeekday
	cp SATURDAY
	jr z, .no_override
	cp SUNDAY
	jr z, .no_override
	; weekday in winter: rain
	ld a, OW_WEATHER_RAIN
	scf
	ret
.no_override
	xor a
	ret
.force_clear
	ld a, OW_WEATHER_FORCE_CLEAR
	scf
	ret

MtMoonPathWeather:
; Thursdays only, 25% chance, random weather
	call GetWeekday
	cp THURSDAY
	jr nz, .no_override
	; 25% chance to trigger
	call Random
	cp 25 percent + 1
	jr nc, .no_override
	; pick random weather from 4 options
	call Random
	and %00000011 ; 0-3, uniform 4-way split
	ld hl, .weather_options
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	scf
	ret
.weather_options
	db OW_WEATHER_RAIN
	db OW_WEATHER_FORCE_CLEAR ; sunny
	db OW_WEATHER_SANDSTORM
	db OW_WEATHER_SNOW
.no_override
	xor a
	ret

ApplySeasonalWildOverlay::
; Check if the current map+season has a seasonal encounter override.
; If found, 50% chance to replace the current encounter.
; Output: carry set if override applied, wTempWildMonSpecies/wCurPartyLevel/wWildMonForm updated
;         carry clear if no override
	call GetSeason
	ld e, a ; e = season
	ld hl, SeasonalWildOverlays
.loop
	ld a, [hli]
	cp -1
	jr z, .not_found
	; check map group
	ld d, a
	ld a, [wMapGroup]
	cp d
	jr nz, .skip_entry
	; check map number
	ld a, [hli]
	ld d, a
	ld a, [wMapNumber]
	cp d
	jr nz, .skip_3
	; check season
	ld a, [hli]
	cp e
	jr nz, .skip_data
	; match found - 50% chance to apply
	call Random
	cp 50 percent
	jr nc, .not_found ; 50% chance: don't override
	; apply override
	ld a, [hli] ; level
	ld [wCurPartyLevel], a
	ld a, [hli] ; species
	ld [wTempWildMonSpecies], a
	ld a, [hl] ; form
	ld [wWildMonForm], a
	scf
	ret
.skip_entry
	inc hl ; map number
.skip_3
	inc hl ; season
.skip_data
	inc hl ; level
	inc hl ; species
	inc hl ; form
	jr .loop
.not_found
	xor a ; carry clear
	ret

INCLUDE "data/events/holidays.asm"
INCLUDE "data/maps/seasonal_weather.asm"
INCLUDE "data/wild/seasonal_overlays.asm"
INCLUDE "engine/events/map_seasons.asm"
