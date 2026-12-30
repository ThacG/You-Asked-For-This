--!strict
-- Pictures for the loading screen. No words or buttons are painted into them.
-- If one cannot load, the plain red and blue backdrop stays.
return {
	Icon = "rbxassetid://80922005758859", -- the official DoubleG icon
	Backgrounds = {
		{ small = "rbxassetid://106788687166453", tiles = { "rbxassetid://111887643636131", "rbxassetid://71484548184663", "rbxassetid://105175531544254", "rbxassetid://99372718828172", "rbxassetid://96798841179947", "rbxassetid://110390785745424", "rbxassetid://91378335062615", "rbxassetid://83375998587651", "rbxassetid://111082513366498", "rbxassetid://95085927792625", "rbxassetid://102504669975551", "rbxassetid://73347810488631" } }, -- Desert
		{ small = "rbxassetid://106384297027581", tiles = { "rbxassetid://111887643636131", "rbxassetid://119350859302532", "rbxassetid://100741725297943", "rbxassetid://75079028655548", "rbxassetid://96798841179947", "rbxassetid://93862397872581", "rbxassetid://87288371751666", "rbxassetid://125327217774902", "rbxassetid://76536786192115", "rbxassetid://134333453321838", "rbxassetid://122241834679326", "rbxassetid://77443399010927" } }, -- Lobby
		{ small = "rbxassetid://76783504230703", tiles = { "rbxassetid://111887643636131", "rbxassetid://114532552862527", "rbxassetid://90313438221164", "rbxassetid://127184754987324", "rbxassetid://96798841179947", "rbxassetid://111395651239796", "rbxassetid://120807059354095", "rbxassetid://128942449085988", "rbxassetid://123028039286507", "rbxassetid://96643259476111", "rbxassetid://80361786440954", "rbxassetid://104567736336759" } }, -- Shop
	} :: { { small: string, tiles: { string } } },
}
