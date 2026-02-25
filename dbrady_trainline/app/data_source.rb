require "json"

module DataSource
  FIXTURE_PATH = File.expand_path("../../fixtures", __FILE__)

  def self.load(from:, to:)
    filename = "#{normalize(from)}_#{normalize(to)}.json"
    path = File.join(FIXTURE_PATH, filename)

    raise "Fixture not found" unless File.exist?(path)

    JSON.parse(File.read(path))
  end

  def self.normalize(value)
    value.downcase.gsub(" ", "_")
  end
end