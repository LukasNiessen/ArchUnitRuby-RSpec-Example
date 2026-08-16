# Validation result

Validated on 2026-08-16 in the official `ruby:3.3` container (Ruby 3.3.12).

```text
18 examples, 0 failures
```

The suite installed `archunit` 0.0.1 from RubyGems and verified that Bundler did not use a Git or
path source. It exercises the RSpec matcher, internal and external file dependencies, file cycles,
naming, custom predicates, empty-selection protection and its opt-out, layer policies, slices,
count metrics, graph snapshots, and self-contained graph/metrics HTML exports.

Deliberate violations are asserted as structured results, so they prove detection without making the
RSpec process red.

Coverage intentionally does not claim exhaustive validation of PlantUML parsing, every graph format,
all LCOM/distance variants, Minitest integration, monorepo extraction, or native Windows Ruby.

