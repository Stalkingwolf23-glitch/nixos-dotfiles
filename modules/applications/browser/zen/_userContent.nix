{ config, inputs, lib, pkgs, ... }:

let
	zen = config.programs.zen-browser;
	chrome = "${zen.profilesPath}/${zen.profiles."default".path}/chrome";
	src = inputs.zenppuccin;
	install = "${pkgs.coreutils}/bin/install";
in
{
	programs.zen-browser.profiles.default.settings = {
		"zenppuccin.dark-flavor" = "mocha";
		"zenppuccin.accent" = "blue";
	};

	home.activation.zenppuccinContent = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
		chrome=${lib.escapeShellArg chrome}
		run ${install} -D -T -m 0644 "${src}/userContent.css" "$chrome/userContent.css"

		for css in "${src}"/theme/*.css; do
			run ${install} -D -T -m 0644 "$css" "$chrome/theme/''${css##*/}"
		done
	'';
}
