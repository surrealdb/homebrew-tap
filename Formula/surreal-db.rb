class SurrealDb < Formula
  desc "Scalable, distributed, collaborative, document-graph database"
  homepage "https://surrealdb.com"
  version "4.1.4"

  # The database alone, as the `surreal` formula installed it until 3.2.3. Its
  # executable is `surreal-db`, because `surreal` is now the CLI, which runs
  # this database for `surreal db …` when it finds it on PATH and has none of
  # its own installed.

  on_macos do
    on_arm do
      url "https://download.surrealdb.com/v4.1.4/surreal-v4.1.4.darwin-arm64.tgz"
      sha256 "f5a1bcdf2e4c47089200aff63f8a1014b22b5e6af8b4e319ec6d3142d6950a63"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.4/surreal-v4.1.4.darwin-amd64.tgz"
      sha256 "85a1a775e4e8cbc829d2885d08589ed682b41f4839909bc2d5869d1d848ca910"
    end
  end

  on_linux do
    on_arm do
      url "https://download.surrealdb.com/v4.1.4/surreal-v4.1.4.linux-arm64.tgz"
      sha256 "d0f222631af8f4746f8ad1d1c65df316135ad1958d02b14e40f3e9dca268bfc5"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.4/surreal-v4.1.4.linux-amd64.tgz"
      sha256 "d2430ce84d5da1e7b0f5585ed55dc591456c5b4299643c8c0686992e1158d5c4"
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
