--!strict
-- The game is for all ages: nothing of ours may use a word from Ages, and nobody may get one printed.
-- texts: file name to source, every script that ships.
-- Every text in quotes, and every one in backticks without what is filled in.
local function literals(source: string): { string }
	local plain, list = string.gsub(source, "%-%-[^\n]*", ""), {}
	for literal in string.gmatch(plain, '"([^"\n]*)"') do
		table.insert(list, literal)
	end
	for literal in string.gmatch(plain, "`([^`\n]*)`") do
		table.insert(list, (string.gsub(literal, "%b{}", " ")))
	end
	return list
end

return function(Ages: any, Blanks: any, Desk: any, texts: { [string]: string }): string
	local failed: { string } = {}
	local count = 0
	for file, source in texts do
		for _, literal in literals(source) do
			local plain = string.gsub(string.gsub(literal, "(%l)(%u)", "%1 %2"), "[Ss]moke [Bb]reak", "smokebreak") -- WineRack is wine, too
			for word in string.gmatch(plain, "%a+") do
				count += 1
				if not Ages.fits(word) then
					table.insert(failed, `{file}: "{word}" in "{string.sub(literal, 1, 60)}"`)
				end
			end
		end
		for name in string.gmatch(source, "%f[%w]([%a_]+)%s*=") do
			for word in string.gmatch(string.gsub(name, "(%l)(%u)", "%1 %2"), "%a+") do
				if not Ages.fits(word) then
					table.insert(failed, `{file}: named {name}`)
				end
			end
		end
	end
	for blank in Blanks.Things do -- typed words: never known, never passed on, always reported
		for _, words in Ages.Never do
			for _, word in words do
				count += 1
				local known, new, refused = Desk.read(Blanks, { [blank] = 1 }, 1, { [blank] = string.upper(word) })
				if known[blank] or #new > 0 or refused ~= 1 then
					table.insert(failed, `{word} gets through as {blank}`)
				end
			end
		end
		local known, _, refused = Desk.read(Blanks, { [blank] = 1 }, 1, { [blank] = Blanks.Things[blank][1].words[1] })
		if not known[blank] or refused ~= 0 then
			table.insert(failed, `{blank} refuses its own first word`)
		end
	end
	return if #failed == 0 then `{count} words, 0 failed` else `{#failed} FAILED\n` .. table.concat(failed, "\n")
end
