{
  description = "Computing environments for running student demos and exercises";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
      };
      python = pkgs.python3.withPackages (ps: with ps; [
        numpy matplotlib tkinter jupyter ipykernel scipy pandas
      ]);

      # Base interpreter for uv: the Python version the book tells students
      # to use, with nothing installed except tkinter (which pip cannot
      # provide). The wrapper adds libstdc++ and zlib to LD_LIBRARY_PATH for
      # this interpreter only, so manylinux wheels from PyPI load without
      # nix-ld and without changing the library path of R or Quarto.
      uvPython = pkgs.python311.buildEnv.override {
        extraLibs = [ pkgs.python311.pkgs.tkinter ];
        makeWrapperArgs = [
          "--prefix" "LD_LIBRARY_PATH" ":"
          (pkgs.lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib pkgs.zlib ])
        ];
      };

      renv = pkgs.rWrapper.override {
        packages = with pkgs.rPackages; [
          ggplot2
          knitr
          rmarkdown
          tidyverse
          ggraph
          pracma
          palmerpenguins
          reticulate
        ];
      };
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.gnuplot
          python
          renv
          pkgs.quarto
          pkgs.pandoc
          pkgs.pkg-config
          pkgs.uv
          uvPython
        ];
        nativeBuildInputs = [
          pkgs.pkg-config
        ];
        buildInputs = [
          pkgs.fontconfig
          pkgs.freetype
        ];
        shellHook = ''
            export QUARTO_R=${renv}/bin/R
            export QUARTO_PYTHON=${python}/bin/python
            # chapters that mix R and Python chunks run Python through reticulate
            export RETICULATE_PYTHON=${python}/bin/python

            # uv: use the Nix interpreters, never download one (uv's own
            # builds do not run on NixOS), and keep its cache in the repo.
            repo_root=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
            export UV_PYTHON_DOWNLOADS=never
            export UV_PYTHON_PREFERENCE=only-system
            export UV_CACHE_DIR="$repo_root/.uv-cache"
            unset repo_root
              '';       
      };
    };
}
