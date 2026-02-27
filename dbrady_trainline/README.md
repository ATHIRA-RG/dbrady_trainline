# TrainSearch – Trainline Search Bot

A modular Ruby implementation of a train search bot that loads static journey data (mocked Trainline responses), normalizes it into domain objects, applies selection logic, and returns results in the required segment format.

---

## 🧩 Problem Overview

The goal is to implement:

```ruby
TrainSearch.run(from:, to:, departure_at:)

app/
  train_search.rb          # Public API entry point
  data_source.rb           # Loads static JSON fixtures
  query_parser.rb          # Maps raw JSON → domain objects

  models/
    train_journey.rb       # Domain model for a journey
    fare.rb                # Value object for fares

  selectors/
    hourly_selector.rb     # Business rule for segment selection
```

  ## Highlights (quick)
  - Minimal dependency surface (Ruby stdlib + RSpec)
  - Clear project layout: data loading → parsing → selecting → formatting
  - Lightweight, deterministic fixtures for reproducible tests
  - Small, focused unit specs that document behavior

  ## Table of contents
  - What it does
  - Project structure
  - Usage / Example
  - Tests
  - Design notes & extension points
  - How to run locally

  ## What it does
  The `TrainSearch.run(from:, to:, departure_at:)` entry point:

  - Loads a fixture matching the requested route (via `DataSource`) — fixtures live under `fixtures/`.
  - Parses the raw JSON into `Models::TrainJourney` objects (`QueryParser`).
  - Applies selection rules (currently `Selectors::HourlySelector`) to pick one journey per departure-hour.
  - Formats the selected journeys into an array of segment hashes via `Formatters::JsonFormatter`.

  This pipeline is intentionally simple and modular so each piece can be tested and extended independently.

  ## Project structure

  - `app/`
    - `train_search.rb` — public API that wires the pipeline
    - `data_source.rb` — fixture loader and normalizer
    - `query_parser.rb` — converts raw JSON into domain objects
    - `models/`
      - `train_journey.rb` — domain model with behavior (duration, fares)
      - `fare.rb` — value object representing a fare
    - `selectors/`
      - `hourly_selector.rb` — business rule: pick earliest journey per hour
    - `formatters/`
      - `json_formatter.rb` — produces API-friendly segment hashes

  - `fixtures/` — static JSON that represents mocked Trainline responses (e.g. `london_paris.json`)
  - `spec/` — RSpec tests demonstrating expected behavior

  ## Usage / Example

  Example (in Ruby):

  ```ruby
  require_relative "app/train_search"
  require "date"

  results = TrainSearch.run(
    from: "London",
    to: "Paris",
    departure_at: DateTime.parse("2023-04-26T06:00:00+00:00")
  )

  puts results.first # => a hash representing the selected segment
  ```

  A typical segment hash contains symbol keys such as `:departure_station`, `:arrival_station`, `:duration_in_minutes`, and `:fares` (each fare is a small hash).

  ## Tests

  This project uses RSpec. To run the suite locally:

  ```bash
  bundle install
  bundle exec rspec
  ```

  The specs are intentionally small and focused — they document the parsing, model behavior, selection rule, and final formatting.

  ## Design notes & extension points

  - DataSource: currently reads fixtures by normalized route name (e.g. `london_paris.json`). Replace `DataSource.load` with a network-backed implementation to talk to a real API.
  - QueryParser: central mapping layer. If the external API changes shape, update only this class.
  - Models: encapsulate behaviors like duration computation and fare shaping. Adding validations or richer types is straightforward.
  - Selectors: the `HourlySelector` is an example policy. You can add more selectors (cheapest-per-hour, fastest, flexible filters) and swap them into the pipeline.
  - Formatters: `JsonFormatter` maps domain objects to the final output structure.

  ## How to run locally (copy-paste)

  ```bash
  # from project root
  bundle install
  bundle exec rspec

  # quick manual run in irb or a small script
  ruby -r ./app/train_search -e "p TrainSearch.run(from: 'London', to: 'Paris', departure_at: DateTime.parse('2023-04-26T06:00:00+00:00'))"
  ```
