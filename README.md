# ArchUnitRuby Examples

This is a collection of architecture-testing examples using the public `archunit` RubyGem. It does
not use a path or Git dependency: `Gemfile` pins the registry release `0.0.1` exactly.

The mock application has domain, application, infrastructure, API, and legacy areas. It includes
deliberate dependency, naming, cycle, layer, slice, external-module, and metric violations. The RSpec
suite keeps the repository green by asserting that ArchUnitRuby detects those known violations, while
also exercising rules that are expected to pass.

Run locally with Ruby 3.3 or newer:

```sh
bundle install
bundle exec rspec
```

Or run in a clean container:

```sh
docker run --rm -v "$PWD:/work" -w /work ruby:3.3 sh -lc "bundle install && bundle exec rspec"
```

Generated graph and metrics pages are written to `artifacts/` by the report tests.
