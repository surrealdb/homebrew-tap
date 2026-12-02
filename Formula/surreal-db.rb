class SurrealDb < Formula
  desc "Scalable, distributed, collaborative, document-graph database"
  homepage "https://surrealdb.com"
  version "4.0.2"

  # The database alone, as the `surreal` formula installed it until 3.2.3. Its
  # executable is `surreal-db`, because `surreal` is now the CLI, which runs
  # this database for `surreal db …` when it finds it on PATH and has none of
  # its own installed.

  on_macos do
    on_arm do
      url "https://download.surrealdb.com/v4.0.2/surreal-v4.0.2.darwin-arm64.tgz"
      sha256 "8b86b796a1526b5601a685437b46dfaf2aaccf235c354f552704abfb666fca6c"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.0.2/surreal-v4.0.2.darwin-amd64.tgz"
      sha256 "876280e22be7af2c87a9780c0116d01160655dd2158f7fa58cbbc2235de9f8f9"
    end
  end

  on_linux do
    on_arm do
      url "https://download.surrealdb.com/v4.0.2/surreal-v4.0.2.linux-arm64.tgz"
      sha256 "db08ccfd64f108f62403158ace90cbe779950c0b28a10c7fe54c6dcd46ecf675"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.0.2/surreal-v4.0.2.linux-amd64.tgz"
      sha256 "e68d53a556a2ab6cfdba2a91caefc9914de9d4f851af969a234ecbd380c77f8c"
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
