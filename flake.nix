{
  description = "LibrePods Android development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    # android-nixpkgs gives reproducible Android SDK components
    android-nixpkgs = {
      url = "github:tadfisher/android-nixpkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, flake-utils, android-nixpkgs }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
            android_sdk.accept_license = true;
          };
        };

        android-sdk = android-nixpkgs.sdk.${system} (sdkPkgs: with sdkPkgs; [
          cmdline-tools-latest
          build-tools-36-0-0
          platform-tools
          platforms-android-36
          # The project also needs an older platform if compileSdk pinpoints a different one
          # add e.g. platforms-android-34 if Gradle complains
        ]);
      in {
        devShells.default = pkgs.mkShell {
          buildInputs = [
            android-sdk
            pkgs.jdk21         # AGP 8.x needs JDK 17+; 21 is safe
            pkgs.gradle
            pkgs.git
          ];

          shellHook = ''
            export ANDROID_HOME="${android-sdk}/share/android-sdk"
            export ANDROID_SDK_ROOT="$ANDROID_HOME"
            export GRADLE_OPTS="-Dorg.gradle.project.android.aapt2FromMavenOverride=$ANDROID_HOME/build-tools/36.0.0/aapt2"
            echo "LibrePods dev shell ready."
            echo "ANDROID_HOME=$ANDROID_HOME"
            echo "JDK: $(java -version 2>&1 | head -1)"
          '';
        };
      });
}
