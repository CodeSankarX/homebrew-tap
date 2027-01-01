class BloodyRedis < Formula
  desc "Redis 7.0.0 server rewritten in Blood: all 240 commands, same RDB/AOF"
  homepage "https://codesankarx.github.io/bloody-redis/"
  url "https://github.com/CodeSankarX/bloody-redis/archive/refs/tags/v1.2.2.tar.gz"
  sha256 "55c67747704306001b5a701f24ff604255818528d6c3499572d0c4d396db3663"
  license "MIT"
  head "https://github.com/CodeSankarX/bloody-redis.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # The Blood compiler is not in Homebrew, so it is pinned as a resource.
  # Blood publishes no Intel-macOS compiler build, so Intel Macs are unsupported.
  on_macos do
    on_arm do
      resource "blood" do
        url "https://github.com/anomalyco/blood/releases/download/v0.0.29/blood-0.0.29-macos-arm64.tar.gz"
        sha256 "f9d08c66232ecf20ac9b57653e9556fd1f21e956e72cae2ba7cf829e303e7e86"
      end
    end
  end

  on_linux do
    on_intel do
      resource "blood" do
        url "https://github.com/anomalyco/blood/releases/download/v0.0.29/blood-0.0.29-linux-x86_64.tar.gz"
        sha256 "9b79537d6096747979ea1d63d92a14aacd4a041ab8e1b4c6e8e74329ab421083"
      end
    end
    on_arm do
      resource "blood" do
        url "https://github.com/anomalyco/blood/releases/download/v0.0.29/blood-0.0.29-linux-arm64.tar.gz"
        sha256 "7d89c373b932ae318c022644e7101fa9a2cd792ff293e76012c19abcc5b51025"
      end
    end
  end

  depends_on "git" => :build
  depends_on "openssl@3"

  def install
    if OS.mac? && Hardware::CPU.intel?
      odie "bloody-redis needs the Blood compiler, which has no Intel-macOS build"
    end

    resource("blood").stage buildpath/"blood-toolchain"

    openssl = Formula["openssl@3"]
    ENV.prepend_path "LIBRARY_PATH", openssl.opt_lib
    ENV.prepend_path "CPATH", openssl.opt_include

    # NOTE: `blood build` clones the pinned lua dependency (package.lock)
    # from github.com/anomalyco/blood on first build, so the build needs
    # network access, which Homebrew allows in the build phase by default.
    system buildpath/"blood-toolchain/blood", "build", "-o", "bloody-redis"
    bin.install "bloody-redis"
    bin.install_symlink bin/"bloody-redis" => "bredis"
  end

  test do
    require "socket"
    port = free_port
    pid = spawn bin/"bloody-redis", "--port", port.to_s, "--save", "", "--dir", testpath.to_s
    begin
      sleep 2
      socket = TCPSocket.new("127.0.0.1", port)
      socket.write("PING\r\n")
      assert_match "+PONG", socket.readpartial(64)
      socket.write("SET brew ok\r\nGET brew\r\n")
      assert_match "ok", socket.readpartial(64)
      socket.close
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
