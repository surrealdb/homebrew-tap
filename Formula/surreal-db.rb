class SurrealDb < Formula
  desc "Scalable, distributed, collaborative, document-graph database"
  homepage "https://surrealdb.com"
  version "4.1.3"

  # The database alone, as the `surreal` formula installed it until 3.2.3. Its
  # executable is `surreal-db`, because `surreal` is now the CLI, which runs
  # this database for `surreal db …` when it finds it on PATH and has none of
  # its own installed.

  on_macos do
    on_arm do
      url "https://download.surrealdb.com/v4.1.3/surreal-v4.1.3.darwin-arm64.tgz"
      sha256 "b28249800172e49ef019f100556b1113b7622b3ee3bf6f4f9b43795f75d3ea5e"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.3/surreal-v4.1.3.darwin-amd64.tgz"
      sha256 "874057cf3b58813c4b67e5b58f324fa35e05e1b241a0398365e25f6d61d67dee"
    end
  end

  on_linux do
    on_arm do
      url "https://download.surrealdb.com/v4.1.3/surreal-v4.1.3.linux-arm64.tgz"
      sha256 "7e7dfcca92b9533830cf8910bd5ec3960f99d10548fc29898ca39db907edc1bc"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.3/surreal-v4.1.3.linux-amd64.tgz"
      sha256 "39498ddb969fef3b10a21b5267c80ae588cdf11b416eeb50f44d3808a043603a"
    end
  end

  def install
    bin.install "surreal" => "surreal-db"
  end

  def caveats
    <<~EOS
      The database is installed as `surreal-db`, not `surreal`:
        surreal-db start

      `surreal` is now the SurrealDB CLI, which installs and manages the
      database and its other components. To install it:
        brew install surrealdb/tap/surreal

      For local development only, this formula ships a service that starts a
      single-node database storing its data under:
        #{var}/surreal.db
      The database is available on the default port of 8000:
        #{Formatter.url("http://localhost:8000")}
    EOS
  end

  service do
    run [opt_bin/"surreal-db", "start", "--user", "root", "--pass", "root", "rocksdb://#{var}/surreal.db"]
    working_dir var
    keep_alive true
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/surreal-db version")

    port = free_port
    pid = spawn bin/"surreal-db", "start", "--bind", "127.0.0.1:#{port}", "memory"
    begin
      ready = 30.times.any? do
        sleep 1
        quiet_system bin/"surreal-db", "is-ready", "--endpoint", "http://127.0.0.1:#{port}"
      end
      assert ready, "`surreal-db start` did not become ready"
    ensure
      Process.kill("TERM", pid)
      Process.wait(pid)
    end
  end
end
