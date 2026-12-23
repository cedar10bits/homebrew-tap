class Zazat < Formula
  desc "List and search source code definitions with their line ranges"
  homepage "https://github.com/cedar10bits/zazat"
  url "https://github.com/cedar10bits/zazat/archive/refs/tags/v0.0.1.tar.gz"
  sha256 "d72cad21c443df25c4145b1df5cb516efbe9f76697c16923eee8c17f337b7ea6"
  license all_of: ["MIT", "Apache-2.0"]

  bottle do
    root_url "https://github.com/cedar10bits/homebrew-tap/releases/download/zazat-0.0.1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:  "6d713295dca5b966f8c41d84f4a8d9ea2d10b3a073687ca9b6b13a897b6eebcc"
    sha256 cellar: :any_skip_relocation, x86_64_linux: "0bebda2c172980ac181d2cdcd6f0cb6c2a6fe1b738cbfee87fca6024a8c67605"
  end

  depends_on "go" => :build

  def install
    ENV["CGO_ENABLED"] = "0" if OS.linux?
    ldflags = "-X github.com/cedar10bits/zazat/internal/cli.version=#{version}"
    system "go", "build", *std_go_args(ldflags:)

    # Homebrew keeps Go's LICENSE outside GOROOT.
    inreplace "scripts/third-party-licenses.sh", "goroot=$(go env GOROOT)", "goroot=#{formula_opt_prefix("go")}"
    system "scripts/third-party-licenses.sh", "THIRD_PARTY_LICENSES", bin/"zazat"
    prefix.install "THIRD_PARTY_LICENSES"
  end

  test do
    (testpath/"a.ts").write "export function hello() {}\n"
    assert_match "function hello()", shell_output("#{bin}/zazat a.ts")
    assert_match version.to_s, shell_output("#{bin}/zazat --version")
  end
end
