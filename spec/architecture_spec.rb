# frozen_string_literal: true

require_relative 'spec_helper'

RSpec.describe 'ArchUnitRuby 0.0.1 against a consumer project' do
  def files
    ArchUnit.project_files(ROOT)
  end

  def layers
    ArchUnit.project_layers(ROOT)
            .layer('api').defined_by_folder('app/api')
            .layer('application').defined_by_folder('app/application')
            .layer('domain').defined_by_folder('app/domain')
            .layer('infrastructure').defined_by_folder('app/infrastructure')
  end

  def slices
    ArchUnit.project_slices(ROOT).defined_by('app/(**)/')
  end

  context 'file dependency rules' do
    it 'passes a clean boundary through the RSpec matcher' do
      rule = files.in_folder('app/domain')
                  .should_not.depend_on_files.in_folder('app/api')

      expect(rule).to pass
    end

    it 'detects the deliberate API-to-infrastructure shortcut' do
      rule = files.in_folder('app/api')
                  .should_not.depend_on_files.in_folder('app/infrastructure')

      expect(rule.check).to contain_exactly(
        have_attributes(
          dependency: have_attributes(
            source_label: 'app/api/orders_controller.rb',
            target_label: 'app/infrastructure/order_repository.rb'
          )
        )
      )
    end

    it 'detects both edges of a deliberate file cycle' do
      rule = files.in_folder('app/cycles').should.have_no_cycles

      violations = rule.check
      expect(violations).not_to be_empty
      cycle_evidence = violations.map { |violation| violation.cycle.join(' ') }.join(' ')
      expect(cycle_evidence).to include('app/cycles/alpha.rb', 'app/cycles/beta.rb')
    end

    it 'detects a forbidden external module' do
      rule = files.in_folder('app/infrastructure')
                  .should_not.depend_on_external_modules.matching('json')

      expect(rule.check).to contain_exactly(
        have_attributes(
          dependency: have_attributes(
            target_label: 'json',
            cumulated_edges: contain_exactly(have_attributes(target: 'json', external: true))
          )
        )
      )
    end
  end

  context 'file shape rules' do
    it 'accepts correctly named service files' do
      rule = files.in_folder('app/application')
                  .should.have_name('*_service.rb')

      expect(rule.check).to be_empty
    end

    it 'reports a deliberately misnamed legacy service' do
      rule = files.in_folder('app/legacy')
                  .should.have_name('*_service.rb')

      expect(rule.check.map { |violation| violation.projected_node.label }).to eq(
        ['app/legacy/bad_name.rb']
      )
    end

    it 'runs a custom source predicate in both passing and failing forms' do
      passing = files.in_folder('app/domain').should.adhere_to(
        ->(file) { file.lines_of_code < 20 }, 'stay below 20 non-blank lines'
      )
      failing = files.in_folder('app/legacy').should.adhere_to(
        ->(file) { file.lines_of_code < 2 }, 'stay below two non-blank lines'
      )

      expect(passing.check).to be_empty
      expect(failing.check).to contain_exactly(be_a(ArchUnit::CustomFileViolation))
    end

    it 'guards an empty selector and supports the explicit opt-out' do
      rule = files.in_folder('app/does-not-exist').should.have_name('*.rb')

      expect(rule.check).to contain_exactly(be_a(ArchUnit::EmptyTestViolation))
      options = ArchUnit::CheckOptions.new(allow_empty_tests: true)
      expect(rule.check(options)).to be_empty
    end
  end

  context 'layer policies' do
    it 'passes the clean dependency direction for the application and domain' do
      rule = layers
             .where_layer('application').may_only_depend_on_layers('domain')
             .where_layer('domain').may_only_depend_on_layers

      expect(rule.check).to be_empty
    end

    it 'detects the API bypassing the application layer' do
      rule = layers.where_layer('api').may_only_depend_on_layers('application')

      expect(rule.check).to contain_exactly(
        have_attributes(
          source_layer: 'api', target_layer: 'infrastructure',
          dependency: have_attributes(
            source_label: 'app/api/orders_controller.rb',
            target_label: 'app/infrastructure/order_repository.rb'
          )
        )
      )
    end
  end

  context 'slice rules' do
    it 'passes for an absent reverse dependency' do
      rule = slices.should_not.contain_dependency('domain', 'api')

      expect(rule.check).to be_empty
    end

    it 'detects the API-to-infrastructure slice dependency' do
      rule = slices.should_not.contain_dependency('api', 'infrastructure')

      expect(rule.check).to contain_exactly(
        have_attributes(source_slice: 'api', target_slice: 'infrastructure')
      )
    end
  end

  context 'metrics' do
    it 'measures and accepts the small application service' do
      selection = ArchUnit.metrics(ROOT)
                          .for_classes_matching('OrderService')
                          .count.method_count

      expect(selection.measure.map(&:value)).to eq([1])
      expect(selection.should_be_below_or_equal(1).check).to be_empty
    end

    it 'reports a deliberately impossible method-count threshold' do
      rule = ArchUnit.metrics(ROOT)
                     .for_classes_matching('OrderService')
                     .count.method_count.should_be_below(1)

      expect(rule.check).to contain_exactly(
        have_attributes(metric_name: :method_count, value: 1, threshold: 1)
      )
    end
  end

  context 'offline reports' do
    it 'builds a graph snapshot and exports self-contained HTML' do
      FileUtils.mkdir_p(ARTIFACTS)
      report = ArchUnit.project_graph(ROOT).titled('Ruby consumer architecture')
      snapshot = report.snapshot
      path = File.join(ARTIFACTS, 'dependency-graph.html')

      expect(snapshot.summary.node_count).to be >= 7
      expect(report.export_as_html(path)).to be_nil
      expect(File.read(path)).to include('<!DOCTYPE html>', 'Ruby consumer architecture')
    end

    it 'exports a self-contained metrics report' do
      FileUtils.mkdir_p(ARTIFACTS)
      output = File.join(ARTIFACTS, 'count-metrics')
      options = ArchUnit::MetricsExportOptions.new(
        title: 'Ruby consumer metrics', include_timestamp: false
      )

      result = ArchUnit.metrics(ROOT).in_folder('app/**').count.export_as_html(output, options)

      expect(result).to be_nil
      expect(File.read("#{output}.html")).to include('<!DOCTYPE html>', 'Ruby consumer metrics')
    end
  end
end
