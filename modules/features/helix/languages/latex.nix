_: {
  flake.modules = {
    # The language on pc hosts: its toolchain on the system, and its Helix
    # setup in the wrapped hx (modules/features/helix).
    nixos.pc =
      { pkgs, ... }:
      {
        # Toolchain, for the shell too.
        environment.systemPackages = with pkgs; [
          texliveSmall
        ];

        # Only hx needs these: on its PATH alone.
        programs.rebar.extraPackages = with pkgs; [
          texlab
        ];

        programs.rebar.languages = {
          language = [
            {
              name = "latex";
              auto-format = true;
              language-servers = [ "texlab" ];
            }
          ];

          language-server.texlab.config.texlab = {
            build = {
              # Use latexmk for automatic dependency management
              executable = "latexmk";
              args = [
                "-pdf"
                "-interaction=nonstopmode"
                "-synctex=1"
                "%f"
              ];
              onSave = true;
            };
            forwardSearch = {
              # Example: Opens the PDF in Zathura at the correct line
              executable = "zathura";
              args = [
                "--synctex-forward"
                "%l:1:%f"
                "%p"
              ];
            };
          };
        };
      };
  };
}
