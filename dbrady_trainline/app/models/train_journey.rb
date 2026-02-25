require "date"
require_relative "fare"

module Models
  class TrainJourney
    attr_reader :departure_station,
                :departure_at,
                :arrival_station,
                :arrival_at,
                :changeovers

    def initialize(data)
      @departure_station = data["departure_station"]
      @departure_at = DateTime.parse(data["departure_at"])
      @arrival_station = data["arrival_station"]
      @arrival_at = DateTime.parse(data["arrival_at"])
      @changeovers = data["changeovers"] || 0
      @fare_data = data["fares"] || []
    end

    def duration_in_minutes
      ((arrival_at - departure_at) * 1440).to_i
    end

    def fares
      @fare_data.map { |f| Fare.new(f) }
    end

    def to_segment_hash
      {
        departure_station: departure_station,
        departure_at: departure_at,
        arrival_station: arrival_station,
        arrival_at: arrival_at,
        service_agencies: ["thetrainline"],
        duration_in_minutes: duration_in_minutes,
        changeovers: changeovers,
        products: ["train"],
        fares: fares.map(&:to_h)
      }
    end
  end
end