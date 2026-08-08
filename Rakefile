# frozen_string_literal: true

require_relative 'config/env'
require 'sequel'
require 'uri'

Sequel.extension :migration

# Connects to the `postgres` database in order to create/drop the application database.
def maintenance_db
  uri = URI.parse(Settings.database_url)
  name = uri.path[1..]
  uri.path = '/postgres'
  Sequel.connect(uri.to_s) { |db| yield db, name }
end

namespace :db do
  desc 'Create the database'
  task :create do
    maintenance_db do |db, name|
      if db[:pg_database].where(datname: name).empty?
        db.run(%(CREATE DATABASE "#{name}"))
        puts "created database #{name}"
      else
        puts "database #{name} already exists"
      end
    end
  end

  desc 'Drop the database'
  task :drop do
    maintenance_db do |db, name|
      db.run(%(DROP DATABASE IF EXISTS "#{name}"))
      puts "dropped database #{name}"
    end
  end

  desc 'Run migrations (VERSION=n to migrate/rollback to a specific version)'
  task :migrate do
    version = ENV.fetch('VERSION', nil)
    target = version && Integer(version)
    Sequel.connect(Settings.database_url) do |db|
      Sequel::Migrator.run(db, Settings.migrations_dir, target: target)
    end
    puts "migrated to #{target || 'the latest version'}"
  end

  desc 'create + migrate (idempotent)'
  task prepare: %i[create migrate]

  desc 'drop + create + migrate'
  task reset: %i[drop prepare]

  desc 'Load example data'
  task :seed do
    require_relative 'config/environment'
    load File.join(APP_ROOT, 'db', 'seeds.rb')
  end
end

desc 'Interactive console with the app loaded'
task :console do
  require 'pry'
  require_relative 'config/environment'
  Pry.start
end

begin
  require 'rspec/core/rake_task'
  RSpec::Core::RakeTask.new(:spec)
  task default: :spec
rescue LoadError
  nil
end
