# frozen_string_literal: true

require 'fileutils'
require 'json'
require 'archunit'

ROOT = File.expand_path('..', __dir__)
ARTIFACTS = File.join(ROOT, 'artifacts')

RSpec.configure do |config|
  config.order = :defined

  config.before do
    ArchUnit.clear_graph_cache
  end

  config.after do
    ArchUnit.clear_graph_cache
  end
end

