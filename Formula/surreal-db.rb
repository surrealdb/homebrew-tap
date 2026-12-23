class SurrealDb < Formula
  desc "Scalable, distributed, collaborative, document-graph database"
  homepage "https://surrealdb.com"
  version "4.1.5"

  # The database alone, as the `surreal` formula installed it until 3.2.3. Its
  # executable is `surreal-db`, because `surreal` is now the CLI, which runs
  # this database for `surreal db …` when it finds it on PATH and has none of
  # its own installed.

  on_macos do
    on_arm do
      url "https://download.surrealdb.com/v4.1.5/surreal-v4.1.5.darwin-arm64.tgz"
      sha256 "8d0a4593808c78f85d52e79a21695966d74f7f94938b4bd4a82a261b3a6446b3"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.5/surreal-v4.1.5.darwin-amd64.tgz"
      sha256 "fd755f79e8f9d5249a3fe3242e50b66782b77b7a6d6ef5bf6ae204a776a55bf7"
    end
  end

  on_linux do
    on_arm do
      url "https://download.surrealdb.com/v4.1.5/surreal-v4.1.5.linux-arm64.tgz"
      sha256 "8949b7ba11eaed8f815668aee7dbf5af03f8dcf9483b29598600532dc823e5d2"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.5/surreal-v4.1.5.linux-amd64.tgz"
      sha256 "bc4657758563ce8308dc17fc5333a270ab22edca1bb0a7c65041f486f470f6e1"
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
