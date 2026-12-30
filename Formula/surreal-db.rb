class SurrealDb < Formula
  desc "Scalable, distributed, collaborative, document-graph database"
  homepage "https://surrealdb.com"
  version "4.1.6"

  # The database alone, as the `surreal` formula installed it until 3.2.3. Its
  # executable is `surreal-db`, because `surreal` is now the CLI, which runs
  # this database for `surreal db …` when it finds it on PATH and has none of
  # its own installed.

  on_macos do
    on_arm do
      url "https://download.surrealdb.com/v4.1.6/surreal-v4.1.6.darwin-arm64.tgz"
      sha256 "1e6737763f7bf1709f15b4dfe92077a2d2fe20f8b7566347a5bdcff367d1352e"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.6/surreal-v4.1.6.darwin-amd64.tgz"
      sha256 "765ad58e5598152d829dead7d0dc3131d0b89865451f05f56b7a5581619ddcb5"
    end
  end

  on_linux do
    on_arm do
      url "https://download.surrealdb.com/v4.1.6/surreal-v4.1.6.linux-arm64.tgz"
      sha256 "a2d0639a8d3f3aacca06869e563a6c0aa30c51770ac477bc228261e14bded955"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.6/surreal-v4.1.6.linux-amd64.tgz"
      sha256 "691ce7915ef2f4e4fb6f6bd2fa83e17a10e1a7a85f2016369b26bc6b9cdda759"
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
