require_relative "../app/query_parser"
require_relative "../app/models/train_journey"
require_relative "../app/models/fare"
require_relative "../app/selectors/hourly_selector"
require_relative "../app/formatters/json_formatter"

RSpec.describe QueryParser do
  context "with journeys data" do
    let(:raw) do
      {
        "journeys" => [
          {
            "departure_station" => "London",
            "departure_at" => "2023-04-26T06:00:00+00:00",
            "arrival_station" => "Paris",
            "arrival_at" => "2023-04-26T09:00:00+00:00",
            "changeovers" => 1,
            "fares" => [
              { "name" => "Advance Single", "price_in_cents" => 1939, "currency" => "GBP", "comfort_class" => 1 }
            ]
          }
        ]
      }
    end

    it "returns an array of TrainJourney objects" do
      parser = QueryParser.new(raw)
      result = parser.parse

      expect(result).to be_an(Array)
      expect(result.first).to be_a(Models::TrainJourney)
    end
  end
end

RSpec.describe Models::TrainJourney do
  let(:data) do
    {
      "departure_station" => "London",
      "departure_at" => "2023-04-26T06:00:00+00:00",
      "arrival_station" => "Paris",
      "arrival_at" => "2023-04-26T09:30:00+00:00",
      "changeovers" => 2,
      "fares" => [
        { "name" => "Advance Single", "price_in_cents" => 1939, "currency" => "GBP", "comfort_class" => 1 }
      ]
    }
  end

  subject { described_class.new(data) }

  it "parses DateTime attributes and exposes fields" do
    expect(subject.departure_station).to eq("London")
    expect(subject.arrival_station).to eq("Paris")
    expect(subject.departure_at).to be_a(DateTime)
    expect(subject.arrival_at).to be_a(DateTime)
    expect(subject.changeovers).to eq(2)
  end

  it "computes duration_in_minutes correctly" do
    # 3.5 hours -> 210 minutes
    expect(subject.duration_in_minutes).to eq(210)
  end

  it "returns Fare objects from fares and to_segment_hash contains expected keys" do
    fares = subject.fares
    expect(fares).to all(be_a(Models::Fare))

    seg = subject.to_segment_hash
    expect(seg).to include(:departure_station, :arrival_station, :duration_in_minutes, :fares)
    expect(seg[:fares].first).to include(:name, :price_in_cents, :currency, :comfort_class)
  end
end

RSpec.describe Models::Fare do
  let(:data) { { "name" => "Advance", "price_in_cents" => 1000, "currency" => "GBP", "comfort_class" => 1 } }
  subject { described_class.new(data) }

  it "exposes attributes and returns hash via to_h" do
    expect(subject.name).to eq("Advance")
    expect(subject.price_in_cents).to eq(1000)
    expect(subject.currency).to eq("GBP")
    expect(subject.to_h).to eq({ name: "Advance", price_in_cents: 1000, currency: "GBP", comfort_class: 1 })
  end
end

RSpec.describe Selectors::HourlySelector do
  it "selects earliest journey per departure hour" do
    a = Models::TrainJourney.new({
      "departure_station" => "A",
      "departure_at" => "2023-04-26T06:10:00+00:00",
      "arrival_station" => "B",
      "arrival_at" => "2023-04-26T07:00:00+00:00",
      "fares" => []
    })

    b = Models::TrainJourney.new({
      "departure_station" => "A",
      "departure_at" => "2023-04-26T06:05:00+00:00",
      "arrival_station" => "B",
      "arrival_at" => "2023-04-26T07:00:00+00:00",
      "fares" => []
    })

    c = Models::TrainJourney.new({
      "departure_station" => "A",
      "departure_at" => "2023-04-26T07:00:00+00:00",
      "arrival_station" => "B",
      "arrival_at" => "2023-04-26T08:00:00+00:00",
      "fares" => []
    })

    selected = described_class.new([a, b, c]).filter
    expect(selected.map(&:departure_at)).to contain_exactly(b.departure_at, c.departure_at)
  end
end

RSpec.describe Formatters::JsonFormatter do
  it "converts journeys to array of hashes with symbol keys" do
    j = Models::TrainJourney.new({
      "departure_station" => "A",
      "departure_at" => "2023-04-26T06:10:00+00:00",
      "arrival_station" => "B",
      "arrival_at" => "2023-04-26T07:00:00+00:00",
      "fares" => []
    })

    out = described_class.new([j]).to_a
    expect(out).to be_an(Array)
    expect(out.first[:departure_station]).to eq("A")
    expect(out.first[:duration_in_minutes]).to be_a(Integer)
  end
end
