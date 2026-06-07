{
  description = "glad";

  inputs = {
    flake-utils = {
      url = "github:numtide/flake-utils";
    };

    nixpkgs = {
      url = "github:nixos/nixpkgs/nixpkgs-unstable";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;

          config = { };
        };
      in
      {
        devShells = {
          default = pkgs.mkShell {
            packages = with pkgs; [
              cmake
              python3
            ];

            shellHook = ''
              							if [ ! -d .venv ]; then
              								echo -e "\nvirtual environment directory not found\n\ncreating ..."
              								
              								python -m venv .venv
              							fi


              							echo -e "\nactivating virtual environment\n"
              							
              							source .venv/bin/activate

              							echo -e "installing dependencies\n"

              							pip install --upgrade pip

              							python -m pip install -r ./requirements.txt
            '';
          };
        };

        packages = {
          default = pkgs.python3Packages.buildPythonPackage rec {
            pname = "glad";
            pyproject = true;
            version = "2.0.8";

            src = ./.;

            build-system = with pkgs.python3Packages; [ setuptools ];

            dependencies = with pkgs.python3Packages; [
              jinja2
            ];
          };

          release = pkgs.python3Packages.buildPythonPackage rec {
            pname = "glad";
            pyproject = true;
            version = "2.0.8";

            src = ./.;

            build-system = with pkgs.python3Packages; [ setuptools ];

            dependencies = with pkgs.python3Packages; [
              jinja2
            ];

            postFixup = "wrapProgram $out/bin/glad --add-flags '--quiet'";
          };
        };
      }
    );
}
