-- Words spellcheck accepts in this project.
for _, word in ipairs({
	-- keep-sorted start
	"agenix",
	"bunpi",
	"disko",
	"earlyoom",
	"facter",
	"jechton",
	"niri",
	"noctalia",
	"rtk",
	"stylix",
	"voxtype",
	"zram",
	-- keep-sorted end
}) do
	vim.cmd.spellgood({ word, bang = true, mods = { silent = true } })
end
