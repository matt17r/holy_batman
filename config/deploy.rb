lock "~> 3.20.0"

set :application, "holy_batman"
set :repo_url, "git@github.com:matt17r/holy_batman.git"

set :deploy_to, "/home/matthew/holy_batman"

def branch_name(default_branch)
  branch = ENV.fetch("BRANCH", default_branch)
  (branch == ".") ? `git rev-parse --abbrev-ref HEAD`.chomp : branch
end

set :branch, branch_name("main")

# Keep the last 5 releases
set :keep_releases, 5

# Files and directories that persist across releases
set :linked_files, %w[config/master.key]
set :linked_dirs, %w[storage log tmp/pids tmp/cache tmp/sockets public/assets]

# Which Ruby version manager to use
set :rbenv_type, :user
set :rbenv_ruby, File.read(".ruby-version").strip

# Bundler: install without dev/test gems, and store the bundle in shared/
set :bundle_without, %w[development test]
set :bundle_path, -> { shared_path.join("bundle") }

# The site answers here once it is up. 3060 must match config/puma.rb, the
# systemd unit, and the cloudflared ingress rule for holy.matt17r.com.
set :health_check_url, "http://localhost:3060/up"

namespace :deploy do
  # db:prepare creates and seeds the database on the first deploy and migrates after that.
  after :updated, :prepare_databases do
    on roles(:web) do
      within release_path do
        with rails_env: fetch(:rails_env) do
          execute :rails, "db:prepare"
        end
      end
    end
  end

  after :published, :restart_puma do
    on roles(:web) do
      execute "systemctl --user restart puma-holy-batman"
    end
  end

  after :restart_puma, :check_health do
    on roles(:web) do
      url = fetch(:health_check_url)
      execute "for i in $(seq 1 15); do curl -sf #{url} > /dev/null && exit 0; sleep 1; done; exit 1"
    end
  end
end
