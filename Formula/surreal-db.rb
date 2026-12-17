class SurrealDb < Formula
  desc "Scalable, distributed, collaborative, document-graph database"
  homepage "https://surrealdb.com"
  version "4.1.1"

  # The database alone, as the `surreal` formula installed it until 3.2.3. Its
  # executable is `surreal-db`, because `surreal` is now the CLI, which runs
  # this database for `surreal db …` when it finds it on PATH and has none of
  # its own installed.

  on_macos do
    on_arm do
      url "https://download.surrealdb.com/v4.1.1/surreal-v4.1.1.darwin-arm64.tgz"
      sha256 "e021b1d14a58dababed2ed30d42dd76823fdde2d17ba84cb75335acd17da8176"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.1/surreal-v4.1.1.darwin-amd64.tgz"
      sha256 "bf50917108a074c3518f79ae7c9c0e0bf99b00089e0df56e6d60a4f4e63aafa1"
    end
  end

  on_linux do
    on_arm do
      url "https://download.surrealdb.com/v4.1.1/surreal-v4.1.1.linux-arm64.tgz"
      sha256 "a9560b24d9b010b3b898c7ac8552efb0a36741dc78af844ab6b7a0719579a707"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.1/surreal-v4.1.1.linux-amd64.tgz"
      sha256 "79f2404bbb043eea19539dc87d21d2eec55fe5502dd77a18b6b4b4aae58bd4b7"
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
