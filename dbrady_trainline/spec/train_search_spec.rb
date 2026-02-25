require_relative "../app/train_search"
require "date"

RSpec.describe TrainSearch do
  it "returns formatted segments" do
    results = TrainSearch.run(
      from: "London",
      to: "Paris",
      departure_at: DateTime.parse("2023-04-26T06:00:00+00:00")
    )

    expect(results).to be_an(Array)
    expect(results.first[:departure_station]).to eq("London")
    expect(results.first[:fares]).to be_an(Array)
  end
end