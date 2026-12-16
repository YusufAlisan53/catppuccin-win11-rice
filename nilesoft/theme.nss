// ============================================================================
// NILESOFT SHELL — CATPPUCCIN MOCHA TRANSLUCENT GLASS THEME (0.0 MB RAM)
// Base: #1e1e2e | Border: #313244 | Text: #cdd6f4 | Accent: #89b4fa
// ============================================================================

theme
{
	name = "modern"
	dark = true
	view = view.small

	background
	{
		color = #1e1e2e
		opacity = 88
		effect = 3
	}

	border
	{
		enabled = true
		size = 1
		color = #313244
		opacity = 90
		radius = 2
	}

	shadow
	{
		enabled = true
		size = 6
		opacity = 35
		color = #11111b
	}

	item
	{
		opacity = 100
		prefix = 1
		text
		{
			normal = #cdd6f4
			select = #cdd6f4
			normal-disabled = #6c7086
			select-disabled = #6c7086
		}
		back
		{
			select = #313244
			select-disabled = #181825
		}
		radius = 1
	}

	separator
	{
		size = 1
		color = #313244
	}

	symbol
	{
		normal = #89b4fa
		select = #b4befe
		normal-disabled = #585b70
		select-disabled = #585b70
	}

	image
	{
		enabled = true
		align = 2
		color = [#cdd6f4, #89b4fa, #313244]
	}

	font
	{
		size = 14
		name = "Segoe UI Variable Text"
		weight = 4
	}
}
