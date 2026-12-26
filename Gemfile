source "https://rubygems.org"

gem "rails", github: "rails/rails", branch: "main"

gem "bootsnap", require: false
gem "importmap-rails"
gem "jbuilder"
gem "propshaft"
gem "puma"
gem "solid_cache"
gem "sqlite3"
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "turbo-rails"

group :development, :test do
  gem "brakeman", require: false
  gem "bundler-audit", require: false
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "rubocop-rails-omakase", require: false
end

group :development do
  gem "capistrano", "~> 3.20", require: false
  gem "capistrano-rails", "~> 1.6", require: false
  gem "capistrano-rbenv", "~> 2.2", require: false
  gem "web-console"
end

group :test do
  # Unreleased fix for Chrome 158+ rejecting Capybara's session reset (teamcapybara/capybara#2867).
  # Go back to the released gem once a version after 3.40.0 is out.
  gem "capybara", github: "teamcapybara/capybara", ref: "d9ae2d5b49aa0849205a86d2ac104cc4126e42c5"
  gem "selenium-webdriver"
end
