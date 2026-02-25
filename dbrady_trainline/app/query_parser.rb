require_relative "models/train_journey"

class QueryParser
  def initialize(raw_data)
    @raw_data = raw_data
  end

  def parse
    @raw_data.fetch("journeys", []).map do |journey_data|
      Models::TrainJourney.new(journey_data)
    end
  end
end