# Homebrew formula for ATLAS FORGE.
#
# Installs the standalone binary rather than building from source. FORGE
# depends on a compiled pydantic-core and a pinned Claude SDK, and a
# source-built formula would need every one of those as a `resource` block —
# regenerated on each release, and broken by any transitive pin that moves.
# The binary is one artifact with one checksum.
#
# Lives in a tap (HouseGarofalo/homebrew-tap), not homebrew-core: core requires
# notability this does not have and would not want to argue for.
class AtlasForge < Formula
  desc "Terminal-native AI coding platform (CLI + TUI) for the ATLAS ecosystem"
  homepage "https://github.com/HouseGarofalo/atlas-forge"
  version "0.1.0"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/HouseGarofalo/atlas-forge/releases/download/v#{version}/forge-macos-arm64"
      sha256 "REPLACE_WITH_RELEASE_SHA256_MACOS_ARM64"
    end
    on_intel do
      url "https://github.com/HouseGarofalo/atlas-forge/releases/download/v#{version}/forge-macos-x64"
      sha256 "REPLACE_WITH_RELEASE_SHA256_MACOS_X64"
    end
  end

  on_linux do
    on_intel do
      url "https://github.com/HouseGarofalo/atlas-forge/releases/download/v#{version}/forge-linux-x64"
      sha256 "REPLACE_WITH_RELEASE_SHA256_LINUX_X64"
    end
  end

  def install
    # Both names, because `atlas-forge` is what ATLAS scripts invoke and
    # `forge` is what a person types.
    bin.install Dir["forge-*"].first => "forge"
    bin.install_symlink bin/"forge" => "atlas-forge"

    generate_completions_from_executable(
      bin/"forge", "--show-completion", shells: [:bash, :zsh, :fish]
    )
  end

  def caveats
    <<~EOS
      FORGE talks to model providers through a gateway or a local runtime.
      Check what it can currently reach:

        forge doctor --probe

      Sessions and history live under your platform data directory; `forge
      sessions list` shows them.
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/forge --version")
    # `doctor` without --probe opens no sockets, so this stays offline-safe in
    # Homebrew's sandboxed test environment.
    assert_match "python", shell_output("#{bin}/forge doctor --json")
  end
end
