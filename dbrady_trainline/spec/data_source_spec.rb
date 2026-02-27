require_relative "../app/data_source"

RSpec.describe DataSource do
  describe ".load" do
    it "loads a fixture and returns parsed JSON" do
      data = DataSource.load(from: "London", to: "Paris")

      expect(data).to be_a(Hash)
      expect(data).to have_key("journeys")
    end

    it "raises when fixture is missing" do
      expect {
        DataSource.load(from: "NoWhere", to: "Nowhere")
      }.to raise_error(RuntimeError, /Fixture not found/)
    end
  end

  describe ".normalize" do
    it "normalizes values by downcasing and replacing spaces with underscores" do
      expect(DataSource.normalize("New York")).to eq("new_york")
    end
  end
end
