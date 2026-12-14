local map = vim.keymap.set

-- Basics
map("i", "jk", "<Esc>", { desc = "Escape insert" })
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
map("n", "<leader>Q", "<cmd>qa!<cr>", { desc = "Quit all (force)" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- snacks pickers
map("n", "<leader>ff", function() require("snacks").picker.files() end, { desc = "Find files" })
map("n", "<leader>fg", function() require("snacks").picker.grep() end, { desc = "Live grep" })
map("n", "<leader>fb", function() require("snacks").picker.buffers() end, { desc = "Buffers" })
map("n", "<leader>fh", function() require("snacks").picker.help() end, { desc = "Help tags" })
map("n", "<leader>fd", function() require("snacks").picker.diagnostics_buffer() end, { desc = "Doc diagnostics" })

-- snacks explorer sidebar
map("n", "<leader>e", function() require("snacks").explorer() end, { desc = "Open explorer" })
