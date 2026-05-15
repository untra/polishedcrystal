HolidayTable:
; Seasonal Holiday Table
; Format: holiday_id, season, start_date, end_date
; Terminated by 0
; Dates are 1-based (1-28 within each season)
;
; First-match semantics: only one holiday ID is returned at a time.
; Single-day holidays are listed before overlapping week-long holidays
; in the same season range so they take priority on their specific date.
;
; Centerpiece "main days" within a festival week (e.g., day 20 for BBQ,
; day 25 for Christmas) should be checked with checkdate in map scripts,
; not encoded as additional holiday table entries.

; --- Spring ---
	db HOLIDAY_NEW_BARK_NEW_YEAR,      SEASON_SPRING,  1,  1
	db HOLIDAY_CELADON_SPRING_SALE,    SEASON_SPRING,  1,  7
	db HOLIDAY_CHERRYGROVE_BERRY_FEST, SEASON_SPRING,  8, 14
	db HOLIDAY_VICTORY_DAY,            SEASON_SPRING, 15, 15
	db HOLIDAY_FUCHSIA_FLOWER_PAGEANT, SEASON_SPRING, 15, 21
	db HOLIDAY_CIANWOOD_SPRING_BREAK,  SEASON_SPRING, 22, 28

; --- Summer ---
	db HOLIDAY_VERMILION_SUMMER_FEST,  SEASON_SUMMER,  4,  4
	db HOLIDAY_OLIVINE_FISHING_COMP,   SEASON_SUMMER,  1,  7
	db HOLIDAY_GOLDENROD_SUMMER_SALE,  SEASON_SUMMER,  8, 14
	db HOLIDAY_LAKE_OF_RAGE_BBQ,       SEASON_SUMMER, 15, 21
	db HOLIDAY_CINNABAR_BEACH_PARTY,   SEASON_SUMMER, 22, 28

; --- Fall ---
	db HOLIDAY_CELADON_FALL_SALE,      SEASON_FALL,    1,  7
	db HOLIDAY_SAFFRON_FALL_FESTIVAL,  SEASON_FALL,   13, 13
	db HOLIDAY_ECRUTEAK_SPIRIT_FEST,   SEASON_FALL,    8, 14
	db HOLIDAY_VIOLET_HARVEST_FAIR,    SEASON_FALL,   15, 21
	db HOLIDAY_LAVENDER_HALLOWEEN,     SEASON_FALL,   22, 28

; --- Winter ---
	db HOLIDAY_AZALEA_GRATITUDE_MKT,   SEASON_WINTER,  1,  7
	db HOLIDAY_CERULEAN_WINTER_FEST,   SEASON_WINTER,  8,  8
	db HOLIDAY_GOLDENROD_WINTER_SALE,  SEASON_WINTER,  8, 14
	db HOLIDAY_PEWTER_HOLIDAY_LIGHTS,  SEASON_WINTER, 15, 21
	db HOLIDAY_BLACKTHORN_CHRISTMAS,   SEASON_WINTER, 22, 28

	db 0 ; end of table
