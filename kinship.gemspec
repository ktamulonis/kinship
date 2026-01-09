# frozen_string_literal: true

require_relative "lib/kinship/version"

Gem::Specification.new do |spec|
  spec.name                  = "kinship"
  spec.version               = Kinship::VERSION
  spec.authors               = ["hackliteracy"]
  spec.email                 = ["hackliteracy@gmail.com"]

  spec.summary               = "Schema-inferred relationship graphs for Ruby applications"
  spec.description           = <<~DESC
    Kinship is a schema-inferred relationship graph for Ruby applications.
    It automatically discovers parent/child relationships between models
    by inspecting attributes (e.g. user_id, post_id) and builds a complete
    in-memory graph with zero configuration.

    Kinship enables deep relationship traversal, automatic join planning,
    and eliminates common N+1 query patterns without requiring has_many or
    belongs_to declarations. It is framework-agnostic and works with Rails,
    Jetski, and custom ORMs.
  DESC

  spec.homepage              = "https://github.com/ktamulonis/kinship"
  spec.license               = "MIT"
  spec.required_ruby_version = ">= 3.0"

  spec.metadata = {
    "homepage_uri"      => "https://github.com/ktamulonis/kinship",
    "source_code_uri"   => "https://github.com/ktamulonis/kinship",
    "changelog_uri"     => "https://github.com/ktamulonis/kinship/blob/main/CHANGELOG.md",
    "rubygems_mfa_required" => "true"
  }

  # Files included in the gem
  gemspec = File.basename(__FILE__)
    spec.files = Dir.glob("{lib,exe}/**/*") + %w[
    README.md
    LICENSE.txt
    CHANGELOG.md
  ]

  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.read.split("\x0").reject do |f|
      f == gemspec ||
        f.start_with?(
          "bin/",
          "test/",
          "spec/",
          "features/",
          ".git",
          "appveyor",
          "Gemfile"
        )
    end
  end

  spec.require_paths = ["lib"]
end

