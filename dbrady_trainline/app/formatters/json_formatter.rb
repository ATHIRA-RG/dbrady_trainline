module Formatters
  class JsonFormatter
    def initialize(journeys)
      @journeys = journeys
    end

    def to_a
      @journeys.map(&:to_segment_hash)
    end
  end
end