{ lib, options, ... }: {
    # Home Manager 26.05 cannot enable difftool without replacing git diff.
    programs.difftastic.git = lib.optionalAttrs (options.programs.difftastic.git ? mode) {
        enable = true;
        mode = "difftool";
    };
}
