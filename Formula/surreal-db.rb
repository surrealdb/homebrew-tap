class SurrealDb < Formula
  desc "Scalable, distributed, collaborative, document-graph database"
  homepage "https://surrealdb.com"
  version "4.1.0"

  # The database alone, as the `surreal` formula installed it until 3.2.3. Its
  # executable is `surreal-db`, because `surreal` is now the CLI, which runs
  # this database for `surreal db …` when it finds it on PATH and has none of
  # its own installed.

  on_macos do
    on_arm do
      url "https://download.surrealdb.com/v4.1.0/surreal-v4.1.0.darwin-arm64.tgz"
      sha256 "41c19319278cbf6931556e78339f9968809995d06d37758befa7a53a43cbbf29"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.0/surreal-v4.1.0.darwin-amd64.tgz"
      sha256 "20500922dbf5b3ee667ad94a03acf3370bf1396257b734953b6eea18aad4a0ee"
    end
  end

  on_linux do
    on_arm do
      url "https://download.surrealdb.com/v4.1.0/surreal-v4.1.0.linux-arm64.tgz"
      sha256 "2d97e68c514e7d9b8eac397a1a2009dc9ccb5a9802e4ffcc138bc5af098bd934"
    end
    on_intel do
      url "https://download.surrealdb.com/v4.1.0/surreal-v4.1.0.linux-amd64.tgz"
      sha256 "65224540f59b1ec4461aecd4011e0b485fc9052c2f3571f388219c02a5b511bd"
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
