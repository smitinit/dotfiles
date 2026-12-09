-- leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- plugin manager

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

	-- theme
	{
		-- "nanotech/jellybeans.vim",
		-- "navarasu/onedark.nvim",
		"sainnhe/edge",
		lazy = false,
		priority = 1000,

		config = function()
			vim.g.sonokai_enable_italic = true
			vim.cmd.colorscheme("edge")
		end,
	},

	-- csv view
	{
		"hat0uma/csvview.nvim",

		opts = {
			parser = {
				async_chunk_size = 50,
			},

			view = {
				display_mode = "border",
			},
		},

		cmd = {
			"CsvViewEnable",
			"CsvViewDisable",
			"CsvViewToggle",
		},
	},
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":tsupdate",

		config = function()
			require("nvim-treesitter").install({
				"python",
				"xml",
				"javascript",
				"typescript",
				"html",
				"css",
			})

			vim.api.nvim_create_autocmd("filetype", {
				pattern = {
					"python",
					"xml",
					"javascript",
					"typescript",
					"html",
					"css",
				},

				callback = function(args)
					vim.treesitter.start(args.buf)
				end,
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",

		config = function()
			vim.lsp.enable("pyright")
			vim.lsp.enable("lemminx")

			vim.lsp.enable("ts_ls")
			vim.lsp.enable("eslint")
		end,
	},
	{
		"nvim-telescope/telescope.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
			},
		},
		config = function()
			require("telescope").setup({
				extensions = {
					fzf = {
						fuzzy = true,
						override_generic_sorter = true,
						override_file_sorter = true,
						case_mode = "smart_case",
					},
				},
			})

			require("telescope").load_extension("fzf")
		end,
		keys = {
			{
				"<leader>b",
				"<cmd>Telescope buffers<cr>",
				desc = "list buffers",
			},
			{
				"<leader>ff",
				"<cmd>Telescope find_files<cr>",
				desc = "find files",
			},
			{
				"<leader>ss",
				"<cmd>Telescope lsp_document_symbols<cr>",
				desc = "find symbols",
			},
            -- {
            --     "<leader>ll",
            --     function()
            --         local telescope = require("telescope.builtin")
            --         local actions = require("telescope.actions")
            --
            --         local exclusions = { "test", "l10n", "i18n" }
            --
            --         local function parse_exclusions(input)
            --             local patterns = {}
            --
            --             for pattern in input:gmatch("[^,]+") do
            --                 pattern = vim.trim(pattern)
            --
            --                 if pattern ~= "" then
            --                     table.insert(patterns, pattern)
            --                 end
            --             end
            --
            --             return patterns
            --         end
            --
            --         local function live_grep(query)
            --             telescope.live_grep({
            --                 file_ignore_patterns = exclusions,
            --                 default_text = query or "",
            --
            --                 attach_mappings = function(prompt_bufnr, map)
            --                     map("i", "<C-e>", function()
            --                         local current_query =
            --                         vim.api.nvim_buf_get_lines(
            --                             prompt_bufnr, 0, 1, false
            --                         )[1] or ""
            --
            --                         current_query = current_query:gsub("^> ?", "")
            --
            --                         actions.close(prompt_bufnr)
            --
            --                         vim.schedule(function()
            --                             vim.ui.input({
            --                                 prompt = "Exclude (comma-separated): ",
            --                                 default = table.concat(exclusions, ","),
            --                             }, function(input)
            --                                 if input == nil then
            --                                     live_grep(current_query)
            --                                     return
            --                                 end
            --
            --                                 exclusions = parse_exclusions(input)
            --                                 live_grep(current_query)
            --                             end)
            --                         end)
            --                     end)
            --
            --                     return true
            --                 end,
            --             })
            --         end
            --
            --         live_grep("")
            --     end,
            --     desc = "Live grep with on-demand exclusions",
            -- },
            {
                "<leader>ll",
                function()
                    local telescope = require("telescope.builtin")
                    local actions = require("telescope.actions")

                    local exclusions = { "test", "l10n", "i18n" }
                    local file_patterns = ""

                    local function parse_patterns(input)
                        local patterns = {}

                        for pattern in input:gmatch("%S+") do
                            pattern = vim.trim(pattern)

                            if pattern ~= "" then
                                table.insert(patterns, pattern)
                            end
                        end

                        return patterns
                    end

                    -- ADD IT HERE: convert simple inputs into ripgrep globs
                    -- local function make_globs(input)
                    --     local globs = {}
                    --
                    --     for pattern in input:gmatch("%S+") do
                    --         pattern = vim.trim(pattern)
                    --
                    --         if pattern ~= "" then
                    --             if pattern:sub(-1) == "/" then
                    --                 -- orm/ -> orm/**
                    --                 pattern = "**/" .. pattern .. "**"
                    --             elseif not pattern:find("[*?%[%]{}]") then
                    --                 if not pattern:find("/", 1, true)
                    --                     and not pattern:find("%.") then
                    --                     -- py -> *.py
                    --                     pattern = "*." .. pattern
                    --                 end
                    --             end
                    --
                    --             table.insert(globs, pattern)
                    --         end
                    --     end
                    --
                    --     return globs
                    -- end
                    
                    local function make_globs(input)
                        local globs = {}

                        local extensions = {
                            py = true,
                            xml = true,
                            csv = true,
                            js = true,
                            css = true,
                            html = true,
                            json = true,
                            sql = true,
                            md = true,
                            toml = true,
                            yml = true,
                            yaml = true,
                        }

                        for pattern in input:gmatch("%S+") do
                            pattern = vim.trim(pattern)

                            if pattern ~= "" then
                                if pattern:sub(-1) == "/" then
                                    -- Folder: orm/ -> **/orm/**
                                    pattern = "**/" .. pattern .. "**"
                                elseif not pattern:find("[*?%[%]{}]") then
                                    if extensions[pattern] then
                                        -- Extension: py -> *.py
                                        pattern = "*." .. pattern
                                    else
                                        -- Filename: model -> *model*
                                        pattern = "*" .. pattern .. "*"
                                    end
                                end

                                table.insert(globs, pattern)
                            end
                        end

                        return globs
                    end

                    local function live_grep(query)
                        telescope.live_grep({
                            file_ignore_patterns = exclusions,

                            additional_args = function()
                                local args = {}

                                for _, pattern in ipairs(make_globs(file_patterns)) do
                                    table.insert(args, "--glob")
                                    table.insert(args, pattern)
                                end

                                return args
                            end,

                            default_text = query or "",

                            attach_mappings = function(prompt_bufnr, map)
                                -- Ctrl+E: configure exclusions
                                map("i", "<C-e>", function()
                                    local current_query =
                                    vim.api.nvim_buf_get_lines(
                                        prompt_bufnr, 0, 1, false
                                    )[1] or ""

                                    current_query = current_query:gsub("^> ?", "")

                                    actions.close(prompt_bufnr)

                                    vim.schedule(function()
                                        vim.ui.input({
                                            prompt = "Exclude (comma-separated): ",
                                            default = table.concat(exclusions, " "),
                                        }, function(input)
                                            if input ~= nil then
                                                exclusions = parse_patterns(input)
                                            end

                                            live_grep(current_query)
                                        end)
                                    end)
                                end)

                                -- Ctrl+I: configure file/folder filters
                                map("i", "<C-f>", function()
                                    local current_query =
                                    vim.api.nvim_buf_get_lines(
                                        prompt_bufnr, 0, 1, false
                                    )[1] or ""

                                    current_query = current_query:gsub("^> ?", "")

                                    actions.close(prompt_bufnr)

                                    vim.schedule(function()
                                        vim.ui.input({
                                            prompt = "File/folder filter (comma-separated): ",
                                            default = file_patterns,
                                        }, function(input)
                                            if input ~= nil then
                                                file_patterns = vim.trim(input)
                                            end

                                            live_grep(current_query)
                                        end)
                                    end)
                                end)

                                return true
                            end,
                        })
                    end

                    live_grep("")
                end,
                desc = "Live grep with exclusions and file filters",
            },
			{
				"<leader>h",
				"<cmd>Telescope help_tags<cr>",
				desc = "help",
			},
			{
				"<leader>r",
				"<cmd>Telescope oldfiles<cr>",
				desc = "recent files",
			},
		},
	},
	{
		"stevearc/conform.nvim",
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },
				python = { "ruff_format" },
				xml = { lsp_format = "never" },

				javascript = { "prettier" },
				typescript = { "prettier" },
				javascriptreact = { "prettier" },
				typescriptreact = { "prettier" },
			},

			-- format_on_save = {
			-- 	timeout_ms = 500,
			-- 	lsp_fallback = "fallback",
			-- },
		},
	},
	{
		"numtostr/comment.nvim",
		opts = {},
		keys = {
			{
				"<c-_>",
				"gcc",
				mode = "n",
				remap = true,
				desc = "toggle comment",
			},
			{
				"<c-_>",
				"gc",
				mode = "v",
				remap = true,
				desc = "toggle comment",
			},
			{
				"<c-_>",
				"<c-o>gcc",
				mode = "i",
				remap = true,
				desc = "toggle comment",
			},
		},
	},
	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"l3mon4d3/luasnip",
			"saadparwaiz1/cmp_luasnip",
			"onsails/lspkind.nvim",
		},

		config = function()
			local cmp = require("cmp")
			local lspkind = require("lspkind")

			cmp.setup({
				snippet = {
					expand = function(args)
						require("luasnip").lsp_expand(args.body)
					end,
				},

				mapping = cmp.mapping.preset.insert({
                    ["<c-space>"] = cmp.mapping.complete(),
					["<cr>"] = cmp.mapping.confirm({ select = false }),
					["<c-e>"] = cmp.mapping.abort(),

					["<tab>"] = cmp.mapping.select_next_item(),
					["<s-tab>"] = cmp.mapping.select_prev_item(),
				}),

				sources = {
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
					{ name = "buffer" },
					{ name = "path" },
				},

				formatting = {
					format = lspkind.cmp_format({
						mode = "symbol_text",
						maxwidth = 50,
					}),
				},
			})
		end,
	},
	{
		"williamboman/mason.nvim",
		config = function()
			require("mason").setup()
		end,
	},
	{
		"odoo/odoo-neovim",
	},
	{
		"mfussenegger/nvim-dap",
		dependencies = {
			"rcarriga/nvim-dap-ui",
			"nvim-neotest/nvim-nio",
			"theHamsta/nvim-dap-virtual-text",
		},

		config = function()
			local dap = require("dap")
			local dapui = require("dapui")

			dapui.setup()

			require("nvim-dap-virtual-text").setup()

			  -- debugpy adapter
              dap.adapters.python = function(callback, config)
                  local connect = config.connect or config

                  callback({
                      type = "server",
                      host = connect.host or "127.0.0.1",
                      port = assert(connect.port, "debugpy port is required"),
                      options = {
                          source_filetype = "python",
                      },
                  })
              end

			dap.configurations.python = {
				{
					type = "python",
					request = "attach",
					name = "Odoo: Attach (neovim)",

					connect = {
						host = "127.0.0.1",
						port = 5678,
					},

					justMyCode = false,
                    subProcess = true
				},
			}

			-- Open DAP UI automatically
			dap.listeners.before.attach.dapui_config = function()
				dapui.open()
			end

			dap.listeners.before.event_terminated.dapui_config = function()
				dapui.close()
			end

			dap.listeners.before.event_exited.dapui_config = function()
				dapui.close()
			end

			-- Debugging keys
			vim.keymap.set("n", "<F5>", dap.continue, {
				desc = "debug continue",
			})

			vim.keymap.set("n", "<F9>", dap.toggle_breakpoint, {
				desc = "debug breakpoint",
			})

			vim.keymap.set("n", "<F10>", dap.step_over, {
				desc = "debug step over",
			})

			vim.keymap.set("n", "<F11>", dap.step_into, {
				desc = "debug step into",
			})

			vim.keymap.set("n", "<S-F11>", dap.step_out, {
				desc = "debug step out",
			})

			vim.keymap.set("n", "<S-F5>", dap.terminate, {
				desc = "debug stop",
			})

			vim.keymap.set("n", "<F6>", dapui.toggle, {
				desc = "debug UI",
			})

			vim.keymap.set("n", "<leader>de", function()
				dapui.eval()
			end, {
				desc = "debug evaluate",
			})

			vim.keymap.set("n", "<leader>dr", function()
				dap.repl.open()
			end, {
				desc = "debug REPL",
			})
		end,
	},
	{
		"tpope/vim-fugitive",
	},
	{
		"sindrets/diffview.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
		config = true,
	},
	{
		"lewis6991/gitsigns.nvim",
		config = function()
			require("gitsigns").setup({
				current_line_blame = false,
				current_line_blame_opts = {
					delay = 300,
					virt_text_pos = "eol",
				},
			})

			vim.keymap.set("n", "<leader>gb", function()
				require("gitsigns").blame_line({ full = true })
			end, { desc = "git blame line" })

			vim.keymap.set("n", "<leader>gb", function()
				require("gitsigns").toggle_current_line_blame()
			end, { desc = "toggle line blame" })
		end,
	},
})

vim.api.nvim_set_hl(0, "normal", { bg = "none" })
vim.api.nvim_set_hl(0, "normalnc", { bg = "none" })
vim.api.nvim_set_hl(0, "signcolumn", { bg = "none" })
vim.api.nvim_set_hl(0, "endofbuffer", { bg = "none" })
vim.api.nvim_set_hl(0, "linenr", { bg = "none" })
vim.api.nvim_set_hl(0, "cursorlinenr", { bg = "none" })

-- general
vim.opt.number = true
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.termguicolors = true
vim.opt.signcolumn = "no"

-- folding
vim.opt.foldenable = false
vim.opt.foldlevel = 99
vim.opt.foldmethod = "manual"

-- indentation
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.smartindent = true

-- search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

-- ui
vim.opt.wrap = true

-- splits
vim.opt.splitbelow = true
vim.opt.splitright = true

-- scrolling
vim.opt.scrolloff = 4
vim.opt.sidescrolloff = 4

-- files
vim.opt.undofile = true
vim.opt.swapfile = false
vim.opt.backup = false

-- completion
vim.opt.completeopt = {
	"menu",
	"menuone",
	"noselect",
}

-- keymaps
local map = vim.keymap.set

-- treesitter & lsp
map("n", "gd", vim.lsp.buf.definition, { desc = "go to definition" })
map("n", "gr", vim.lsp.buf.references, { desc = "find references" })
map("n", "K", vim.lsp.buf.hover, { desc = "hover" })
map("n", "<leader>rn", vim.lsp.buf.rename, { desc = "rename" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "code action" })
map("n", "<leader>d", vim.diagnostic.open_float, {
	desc = "line diagnostics",
})
map("n", "[d", vim.diagnostic.goto_prev, {
	desc = "previous diagnostic",
})
map("n", "]d", vim.diagnostic.goto_next, {
	desc = "next diagnostic",
})

-- find all rc
local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")

local files = {
	vim.fn.expand("~/.config/nvim/init.lua"),
	vim.fn.expand("~/.bashrc"),
	vim.fn.expand("~/.zshrc"),
}

map("n", "<leader>p", function()
	pickers
		.new({}, {
			prompt_title = "config files",

			finder = finders.new_table({
				results = files,
			}),

			sorter = conf.generic_sorter({}),

			attach_mappings = function(prompt_bufnr, map)
				actions.select_default:replace(function()
					local selection = action_state.get_selected_entry()

					actions.close(prompt_bufnr)

					vim.cmd("edit " .. vim.fn.fnameescape(selection[1]))
				end)

				return true
			end,
		})
		:find()
end)

-- search
map("n", "<esc>", "<cmd>nohlsearch<cr>", {
	desc = "clear search",
})

-- optimize built-in netrw
-- vim.g.netrw_banner = 0         -- hide the bulky help banner
-- vim.g.netrw_liststyle = 3      -- use a tree style instead of plain list
-- vim.g.netrw_browse_split = 0   -- open files in the same window
-- vim.g.netrw_altv = 1           -- open splits to the right
-- vim.g.netrw_fastbrowse = 0     -- keep directories strictly in sync
-- vim.g.netrw_keepdir = 0        -- keep the current directory synced with explorer

-- explorer
map("n", "<leader>e", "<cmd>Explore<cr>", {
	desc = "explorer",
})

-- better window navigation
map("n", "<c-h>", "<c-w>h", {
	desc = "move left",
})

map("n", "<c-j>", "<c-w>j", {
	desc = "move down",
})

map("n", "<c-k>", "<c-w>k", {
	desc = "move up",
})

map("n", "<c-l>", "<c-w>l", {
	desc = "move right",
})

-- foramt lua
map("n", "<leader>x", function()
	require("conform").format({
		async = true,
		lsp_format = "fallback",
	})
end, { desc = "format file" })

-- resize windows
map("n", "<c-up>", "<cmd>resize +2<cr>")
map("n", "<c-down>", "<cmd>resize -2<cr>")
map("n", "<c-left>", "<cmd>vertical resize -2<cr>")
map("n", "<c-right>", "<cmd>vertical resize +2<cr>")

-- move selected lines
map("v", "J", ":m '>+1<cr>gv=gv")
map("v", "K", ":m '<-2<cr>gv=gv")

-- keep cursor centered
map("n", "<c-d>", "<c-d>zz")
map("n", "<c-u>", "<c-u>zz")
map("n", "n", "nzz")
map("n", "n", "nzz")

-- autocommands:
-- highlight yanked text
vim.api.nvim_create_autocmd("textyankpost", {
	desc = "highlight yanked text",

	group = vim.api.nvim_create_augroup("yank_highlight", { clear = true }),

	callback = function()
		vim.highlight.on_yank()
	end,
})

-- format python with ruff
vim.api.nvim_create_autocmd("bufwritepre", {
	desc = "format python with ruff",

	pattern = "*.py",

	callback = function()
		vim.lsp.buf.format({
			async = false,
		})
	end,
})

vim.api.nvim_create_autocmd("bufwritepre", {
	pattern = "*.xml",
	callback = function()
		vim.lsp.buf.format({
			async = false,
		})
	end,
})

-- xml treesitter highlighting
vim.api.nvim_create_autocmd("filetype", {
	pattern = "xml",
	callback = function()
		vim.api.nvim_set_hl(0, "@tag.xml", { link = "statement" })
		vim.api.nvim_set_hl(0, "@tag.attribute.xml", { link = "identifier" })
		vim.api.nvim_set_hl(0, "@string.xml", { link = "string" })
		vim.api.nvim_set_hl(0, "@tag.delimiter.xml", { link = "delimiter" })
	end,
})
