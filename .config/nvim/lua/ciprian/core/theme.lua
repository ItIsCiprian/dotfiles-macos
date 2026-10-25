local opt = vim.opt

-- [[ Theme switching ]]

-- Colorschemes available for :ThemeSwitch, keyed by their short name.
-- The background is declared per theme so that colorschemes picking a flavour
-- from `background` (catppuccin, rose-pine) stay consistent.
local themes = {
	tokyonight = { colorscheme = "tokyonight", background = "dark" },
	kanagawa = { colorscheme = "kanagawa-dragon", background = "dark" },
	kanagawa_paper = { colorscheme = "kanagawa-paper", background = "light" },
	catppuccin = { colorscheme = "catppuccin-macchiato", background = "dark" },
	rose_pine = { colorscheme = "rose-pine", background = "dark" },
	gruvbox = { colorscheme = "gruvbox", background = "dark" },
}

-- Catppuccin counterpart used when toggling between light and dark
local light_theme = { colorscheme = "catppuccin-latte", background = "light" }
local dark_theme = themes.catppuccin

-- Theme applied on startup
local default_theme = "catppuccin"

local light_schemes = {
	light_theme.colorscheme,
	"rose-pine-dawn",
	"kanagawa-paper",
}

local function set_theme(theme_name, background)
	opt.background = background or "dark"
	vim.cmd.colorscheme(theme_name)
	vim.g.current_theme = theme_name
end

local function set(theme)
	set_theme(theme.colorscheme, theme.background)
end

-- Auto theme detection based on terminal/system (adjusted for WSL)
local function detect_theme()
	-- Check terminal background color (approximate method)
	local bg = vim.fn.synIDattr(vim.fn.synIDtrans(vim.fn.hlID("Normal")), "bg")
	if bg and bg:lower() == "#000000" then
		return "dark"
	elseif bg and bg:lower() == "#ffffff" then
		return "light"
	end

	-- Fallback to vim's background setting
	return vim.o.background or "dark"
end

local function create_commands()
	for name, theme in pairs(themes) do
		vim.api.nvim_create_user_command(
			"Theme" .. name:gsub("^%l", string.upper):gsub("_(%l)", string.upper),
			function()
				set(theme)
			end,
			{}
		)
	end

	vim.api.nvim_create_user_command("ThemeSwitch", function(opts)
		local theme = themes[opts.args]
		if theme then
			set(theme)
		else
			print("Available themes: " .. table.concat(vim.tbl_keys(themes), ", "))
		end
	end, {
		nargs = 1,
		complete = function()
			return vim.tbl_keys(themes)
		end,
	})

	vim.api.nvim_create_user_command("ThemeAuto", function()
		local detected = detect_theme()
		if detected == "light" then
			set(light_theme)
		else
			set(dark_theme)
		end
		print("Auto-detected theme: " .. detected)
	end, {})

	vim.api.nvim_create_user_command("ThemeToggle", function()
		local is_light = vim.tbl_contains(light_schemes, vim.g.colors_name or "")
		if is_light then
			set(dark_theme)
		else
			set(light_theme)
		end
	end, {})
end

local function create_keymaps()
	vim.keymap.set("n", "<leader>tt", "<cmd>ThemeToggle<CR>", { desc = "Toggle light/dark theme" })
	vim.keymap.set("n", "<leader>ta", "<cmd>ThemeAuto<CR>", { desc = "Auto-detect theme" })
	vim.keymap.set("n", "<leader>ts", "<cmd>ThemeSwitch ", { desc = "Switch theme" })
end

local M = {}

function M.setup()
	create_commands()
	create_keymaps()

	-- The colorscheme plugins are loaded by lazy.nvim, so apply the theme once
	-- the runtime path is in place
	vim.api.nvim_create_autocmd("VimEnter", {
		once = true,
		callback = function()
			local auto_theme = os.getenv("NVIM_THEME")
			set(auto_theme and themes[auto_theme] or themes[default_theme])
		end,
	})
end

return M
