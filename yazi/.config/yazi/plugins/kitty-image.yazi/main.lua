-- Shows images where the terminal drops kitty graphics: in nvim :terminal and in tmux popups.
-- https://sw.kovidgoyal.net/kitty/graphics-protocol/#unicode-placeholders
local M = {}

-- Row numbers from https://sw.kovidgoyal.net/kitty/_downloads/f0a0de9ec8d9ff4456206db8e0814937/rowcolumn-diacritics.txt
local ROW_MARKS = "0305 030D 030E 0310 0312 033D 033E 033F 0346 034A 034B 034C 0350 0351 0352 0357 035B 0363 0364 0365 0366 0367 0368 0369 036A 036B 036C 036D 036E 036F 0483 0484 0485 0486 0487 0592 0593 0594 0595 0597 0598 0599 059C 059D 059E 059F 05A0 05A1 05A8 05A9 05AB 05AC 05AF 05C4 0610 0611 0612 0613 0614 0615 0616 0617 0657 0658 0659 065A 065B 065D 065E 06D6 06D7 06D8 06D9 06DA 06DB 06DC 06DF 06E0 06E1 06E2 06E4 06E7 06E8 06EB 06EC 0730 0732 0733 0735 0736 073A 073D 073F 0740 0741 0743 0745 0747 0749 074A"

local SEND_IMAGE = [[
[ -e "$2" ] || { magick "$1[0]" -thumbnail "1200x1200>" "png:$2.$$" && mv "$2.$$" "$2"; } || exit
printf '\033_G%s;%s\033\\' "$3" "$(printf %s "$2" | base64 -w0)" > "$4"
]]

local function tmux(...)
	local output = Command("tmux"):arg({ ... }):output()
	return output and output.stdout or ""
end

local function find_kitty_tty()
	local is_popup = tmux("display-message", "-p", "#{client_termname}"):find("^tmux") ~= nil
	if not is_popup and not os.getenv("NVIM") then
		return
	end

	local newest, kitty_tty = -1, nil
	for time, term, tty in tmux("list-clients", "-F", "#{client_activity} #{client_termname} #{client_tty}"):gmatch("(%d+) (%S+) (%S+)") do
		if not term:find("^tmux") and tonumber(time) > newest then
			newest, kitty_tty = tonumber(time), term == "xterm-kitty" and tty or nil
		end
	end
	return kitty_tty
end

function M:peek(job)
	local kitty_tty = os.getenv("TMUX") and find_kitty_tty()
	local cache = ya.file_cache(job)
	if not kitty_tty or not cache then
		return require("image"):peek(job)
	end

	local source = fs.cha(cache) and cache or job.file.path
	local png = tostring(cache) .. ".png"
	local id = tonumber(ya.hash(png):sub(1, 6), 16)
	local command = string.format("a=T,U=1,q=2,t=f,f=100,i=%d,c=%d,r=%d", id, job.area.w, job.area.h)
	Command("sh"):arg({ "-c", SEND_IMAGE, "sh", tostring(source), png, command, kitty_tty }):output()

	local lines = {}
	for mark in ROW_MARKS:gmatch("%x+") do
		if #lines == job.area.h then
			break
		end
		local cell = utf8.char(0x10EEEE)
		lines[#lines + 1] = ui.Line(cell .. utf8.char(tonumber(mark, 16)) .. cell:rep(job.area.w - 1))
	end
	ya.preview_widget(job, ui.Text(lines):area(job.area):fg(string.format("#%06x", id)))
end

function M:seek() end

function M:preload(job)
	return require("image"):preload(job)
end

return M
