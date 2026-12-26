return {
	"linux-bytes/codesage.nvim",
	lazy = false,
	opts = {
		command = { "codex", "--sandbox", "read-only" },
		prompt = {
			before = "",
			middle = "{codeinfo}",
			after = [[请用中文解释上面代码的作用]],
		},
		codeinfo = "both",
		explain_key = "?",
		toggle_key = "<F7>",
		layout_key = "<F8>",
		window = {
			position = "float",
			split_size = 0.4,
			width = 0.86,
			height = 0.82,
			border = "rounded"
		},
	},
}
