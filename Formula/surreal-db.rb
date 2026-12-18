class SurrealDb < Formula
  desc "Scalable, distributed, collaborative, document-graph database"
  homepage "https://surrealdb.com"
  version "4.1.2"

  # The database alone, as the `surreal` formula installed it until 3.2.3. Its
  # executable is `surreal-db`, because `surreal` is now the CLI, which runs
  # this database for `surreal db …` when it finds it on PATH and has none of
  # its own installed.

  on_macos do
    on_arm do
      url "https://download.surrealdb.com/v4.1.2/surreal-v4.1.2.darwin-arm64.tgz"
      sha256 "4406cf465e63ae66da8f962383e12095f9644ed52aafabd28d3069df1a8eb8c7"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.2/surreal-v4.1.2.darwin-amd64.tgz"
      sha256 "a0a1ae5fc6337a3e8712dd3903ff91924b42a22015601daca8df4a4bddf6cc36"
    end
  end

  on_linux do
    on_arm do
      url "https://download.surrealdb.com/v4.1.2/surreal-v4.1.2.linux-arm64.tgz"
      sha256 "c724c5161c86d27752c4ec15b113770b6c05f3411e42f949532b7104fd3b2ff4"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.2/surreal-v4.1.2.linux-amd64.tgz"
      sha256 "d245d9588c8ca8488da07ed204e112a1f9fd419a9d7b84e970e10631da90c26b"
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
