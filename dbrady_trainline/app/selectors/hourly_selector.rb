module Selectors
  class HourlySelector
    def initialize(journeys)
      @journeys = journeys
    end

    def filter
      grouped = @journeys.group_by { |j| j.departure_at.strftime("%Y-%m-%d-%H") }
      grouped.values.map do |journeys_in_hour|
        journeys_in_hour.min_by(&:departure_at)
      end
    end
  end
end