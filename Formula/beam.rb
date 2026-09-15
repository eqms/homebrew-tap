class Beam < Formula
  desc "Directory jumper for the Fish shell with a Ratatui database editor"
  homepage "https://github.com/eqms/beam"
  url "https://github.com/eqms/beam/archive/refs/tags/v1.0.4.tar.gz"
  sha256 "9fc220eaa170ed7d38eadd60706478d919e2d297367a68d69c90c316bd927f80"
  license "MIT"
  head "https://github.com/eqms/beam.git", branch: "main"

  depends_on "rust" => :build
  depends_on "fzf"
  depends_on :macos

  def install
    # The editor is a Rust crate under tui/; the CLI and the ranking engine are
    # POSIX sh and awk and are installed as they are.
    system "cargo", "install", *std_cargo_args(path: "tui")
    bin.install "bin/beam", "bin/beam-import-zoxide"
    pkgshare.install Dir["share/*.awk"]
    # conf.d/beam.fish resolves the Homebrew layout from its own location:
    # <prefix>/share/fish/vendor_conf.d/beam.fish -> <prefix>/share/beam/*.awk,
    # with `beam` and `beam-tui` taken from PATH.
    (share/"fish/vendor_conf.d").install "conf.d/beam.fish"
    (share/"fish/vendor_functions.d").install Dir["functions/*.fish"]
    (share/"fish/vendor_completions.d").install Dir["completions/*.fish"]
  end

  def caveats
    <<~EOS
      Fish loads beam from its vendor directories on the next shell start:
      `z`, `zi` and `ze` are then available. Nothing needs to be added to
      config.fish.
    EOS
  end

  test do
    assert_match "directory jumper", shell_output("#{bin}/beam --help")
    assert_path_exists share/"fish/vendor_conf.d/beam.fish"
    assert_path_exists pkgshare/"query.awk"
  end
end
