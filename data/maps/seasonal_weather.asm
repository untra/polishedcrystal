; Seasonal Weather Policy Tables
; Checked first in SetCurrentWeather — overrides overcast and hardcoded weather.

; Simple table: fixed weather per season.
; Format: map_group, map_id, spring, summer, fall, winter
; Weather bytes: OW_WEATHER_*, OW_WEATHER_FORCE_CLEAR ($fe), or SEASONAL_WEATHER_NONE ($ff)
; Terminated by -1

SeasonalWeatherTable:
; Goldenrod routes: Summer=sunny, Winter=rain
	db GROUP_ROUTE_34, MAP_ROUTE_34, SEASONAL_WEATHER_NONE, OW_WEATHER_FORCE_CLEAR, SEASONAL_WEATHER_NONE, OW_WEATHER_RAIN
	db GROUP_ROUTE_35, MAP_ROUTE_35, SEASONAL_WEATHER_NONE, OW_WEATHER_FORCE_CLEAR, SEASONAL_WEATHER_NONE, OW_WEATHER_RAIN
; Blackthorn routes: Spring/Fall=sandstorm, Winter=snow
	db GROUP_ROUTE_45, MAP_ROUTE_45, OW_WEATHER_SANDSTORM, SEASONAL_WEATHER_NONE, OW_WEATHER_SANDSTORM, OW_WEATHER_SNOW
	db GROUP_ROUTE_46, MAP_ROUTE_46, OW_WEATHER_SANDSTORM, SEASONAL_WEATHER_NONE, OW_WEATHER_SANDSTORM, OW_WEATHER_SNOW
; Mt. Silver approach: Spring=rain, Summer=sunny, Fall=sandstorm, Winter=snow
	db GROUP_ROUTE_28, MAP_ROUTE_28, OW_WEATHER_RAIN, OW_WEATHER_FORCE_CLEAR, OW_WEATHER_SANDSTORM, OW_WEATHER_SNOW
	db GROUP_SILVER_CAVE_OUTSIDE, MAP_SILVER_CAVE_OUTSIDE, OW_WEATHER_RAIN, OW_WEATHER_FORCE_CLEAR, OW_WEATHER_SANDSTORM, OW_WEATHER_SNOW
; Kanto side route: Summer=sunny
	db GROUP_ROUTE_14, MAP_ROUTE_14, SEASONAL_WEATHER_NONE, OW_WEATHER_FORCE_CLEAR, SEASONAL_WEATHER_NONE, SEASONAL_WEATHER_NONE
	db -1 ; end of table

; Special rules table: routes needing weekday/random logic.
; Format: map_group, map_id, handler_pointer (2 bytes)
; Terminated by -1

SeasonalWeatherSpecialTable:
; Cycling Road: Summer weekends=sunny, Winter weekdays=rain
	db GROUP_ROUTE_16_WEST,  MAP_ROUTE_16_WEST
	dw CyclingRoadWeather
	db GROUP_ROUTE_17_NORTH, MAP_ROUTE_17_NORTH
	dw CyclingRoadWeather
	db GROUP_ROUTE_17_SOUTH, MAP_ROUTE_17_SOUTH
	dw CyclingRoadWeather
	db GROUP_ROUTE_18_WEST,  MAP_ROUTE_18_WEST
	dw CyclingRoadWeather
; Mt. Moon path: Thursdays, 25% chance, random weather
	db GROUP_ROUTE_3, MAP_ROUTE_3
	dw MtMoonPathWeather
	db GROUP_ROUTE_4, MAP_ROUTE_4
	dw MtMoonPathWeather
	db -1 ; end of table
