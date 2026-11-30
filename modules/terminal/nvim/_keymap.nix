{
	vim = {
		binds.whichKey.enable = true;
		ui.borders.plugins.which-key = {
			enable = true;
			style = "rounded";
		};

		keymaps = [
			{
				mode = "x";
				key = "p";
        action = "p`[v`]=";
				desc = "Paste without replacing clipboard";
			}
      {
        mode = "n";
        key = "p";
        action = "p`[v`]=";
        desc = "Paste and reindent";
      }
		] ++ map (key: {
			mode = ["n" "x"];
			inherit key;
			action = ''"_${key}'';
			desc = "Delete/change without yanking";
		}) ["d" "D" "c" "C"];
	};
}
