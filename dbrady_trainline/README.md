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

  formatters/
    json_formatter.rb      # Responsible for API output formatting

fixtures/
  london_paris.json