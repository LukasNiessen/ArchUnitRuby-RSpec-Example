# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe 'the public RubyGems installation' do
  it 'loads the exact registry release requested by Gemfile' do
    specification = Gem.loaded_specs.fetch('archunit')

    expect(ArchUnit::VERSION).to eq('0.0.1')
    expect(specification.version.to_s).to eq('0.0.1')
    expect(specification.source).to be_a(Bundler::Source::Rubygems)
  end

  it 'exposes all five public architecture entry points' do
    expect(ArchUnit).to respond_to(
      :project_files, :project_layers, :project_slices, :project_graph, :metrics
    )
  end
end

