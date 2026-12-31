{
  description = "Computing environments for running student demos and exercises";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      python = pkgs.python3.withPackages (ps: with ps; [
        numpy matplotlib tkinter jupyter ipykernel scipy
      ]);
      renv = pkgs.rWrapper.override {
        packages = with pkgs.rPackages; [
          ggplot2
          knitr
          rmarkdown
          ggraph
          pracma
        ];
      };
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = [
          (
          pkgs.gnuplot
          python
          renv
          pkgs.quarto
          pkgs.pandoc
          pkgs.pkg-config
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
              '';       
      };
    };
}
