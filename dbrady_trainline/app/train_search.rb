require_relative "data_source"
require_relative "query_parser"
require_relative "selectors/hourly_selector"
require_relative "formatters/json_formatter"

module TrainSearch
  def self.run(from:, to:, departure_at:)
    raw_data = DataSource.load(from: from, to: to)
    journeys = QueryParser.new(raw_data).parse

    selected = Selectors::HourlySelector.new(journeys).filter
    Formatters::JsonFormatter.new(selected).to_a
  end
end