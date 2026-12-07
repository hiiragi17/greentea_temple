source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.4.13"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 8.1.4"

# The original asset pipeline for Rails [https://github.com/rails/sprockets-rails]
gem "sprockets-rails"

# Use postgresql as the database for Active Record
gem "pg", "~> 1.7"

# Use the Puma web server [https://github.com/puma/puma]
gem "puma", "~> 8.1"

gem "rack", "~> 3.2"

# json 3.0+ は create_additions を含む未知オプションで ArgumentError を送出するようになり、
# 本番の bin/rails db:migrate 起動時に落ちる回帰が発生した（json は Gemfile 未固定の間接
# 依存だったため、bundle lock 実行のたびに意図せず 3.x へ引き上がり得る）。2系に明示固定する。
gem "json", "< 3"

# Use Redis adapter to run Action Cable in production
# gem "redis", "~> 4.0"

# Use Kredis to get higher-level data types in Redis [https://github.com/rails/kredis]
# gem "kredis"

# Use Active Model has_secure_password [https://guides.rubyonrails.org/active_model_basics.html#securepassword]
# gem "bcrypt", "~> 3.1.7"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ mingw mswin x64_mingw jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# CORS for API (#113)
gem 'rack-cors'

# 荒らし対策: API へのリクエストレート制限
gem 'rack-attack'

# JSON serializer for API (#114)
gem 'jsonapi-serializer', '~> 2.2'

# JWT for API authentication (#115)
gem 'jwt', '~> 3.3'

# Localization
gem 'rails-i18n'

# Pagination
gem 'kaminari'

# Search
gem 'ransack', '~> 6.1'

# Image upload
gem 'carrierwave', '~> 3.1'
gem 'mini_magick'

# ActiveRecord
# 1.5+ で Rails 7.1 に対応（1.4 系は `.import` が ArgumentError になる / #134）
gem 'activerecord-import', '>= 1.5'

# scraping
gem 'open-uri'
gem 'nokogiri'

# google map
gem 'geocoder'
gem 'geokit-rails'

# Ruby 3.4 で default gem から外れた標準ライブラリ。
# geocoder が maxmind 連携で require するため明示的に追加（未追加だと LoadError）。
gem 'csv'

gem 'rexml', '~> 3.2', '>= 3.2.5'

# Redirection
gem 'open_uri_redirections'

# APIを環境変数化
gem 'dotenv-rails'

# SEO
gem 'meta-tags'

# Use Active Storage variants [https://guides.rubyonrails.org/active_storage_overview.html#transforming-images]
# image_processing 2.0+ は mini_magick/ruby-vips が soft dependency 化されたため、
# carrierwave 経由の間接依存に任せず明示的に依存を宣言する（未宣言だと
# ActiveStorage 起動時に vips gem の LoadError が発生する。#279 対応）。
# 1.x は GHSA-jm85-wxjw-3vv5 / GHSA-v99p-m5vm-fqqc（CRITICAL）の影響を受けるため 2.0.3 以上を使う。
# mini_magick は上で宣言済み。ruby-vips は libvips（Dockerfile で導入済み）に依存するが、CI など libvips の無い環境でも起動できるよう起動時の require はしない（require: false）。
gem "image_processing", "~> 2.0", ">= 2.0.3"
gem "ruby-vips", require: false

group :development, :test do
  # See https://guides.rubyonrails.org/debugging_rails_applications.html#debugging-with-the-debug-gem
  gem "debug", platforms: %i[ mri mingw x64_mingw ]

  # Test
  gem 'factory_bot_rails'
  gem 'rspec-rails'
  gem 'pry-byebug'

  # Code analyse
  gem 'rubocop', require:false
  gem 'rubocop-rails', require:false
  gem 'erb_lint', require: false
end

group :development do
  # Use console on exceptions pages [https://github.com/rails/web-console]
  gem "web-console"

  # Add speed badges [https://github.com/MiniProfiler/rack-mini-profiler]
  # gem "rack-mini-profiler"

  # Speed up commands on slow machines / big apps [https://github.com/rails/spring]
  # gem "spring"
end

group :test do
  gem 'faker'
  gem 'fuubar'
  gem 'shoulda-matchers'
  gem 'timecop'
end
