class Location
  LOCATIONS = [
    { name: "London",        lat: 51.5074, lon: -0.1278 },
    { name: "Edinburgh",     lat: 55.9533, lon: -3.1883 },
    { name: "Cardiff",       lat: 51.4816, lon: -3.1791 },
    { name: "Manchester",    lat: 53.4808, lon: -2.2426 },
    { name: "Birmingham",    lat: 52.4862, lon: -1.8904 },
    { name: "Bristol",       lat: 51.4545, lon: -2.5879 },
    { name: "Newcastle",     lat: 54.9783, lon: -1.6178 },
    { name: "Cornwall",      lat: 50.2660, lon: -5.0527 },
    { name: "Lake District", lat: 54.4609, lon: -3.0886 },
    { name: "Brighton",      lat: 50.8225, lon: -0.1372 },
    { name: "Inverness",     lat: 57.4778, lon: -4.2247 },
    { name: "Pembrokeshire", lat: 51.8003, lon: -4.9700 }
  ].freeze

  attr_reader :name, :lat, :lon

  def initialize(name:, lat:, lon:)
    @name = name
    @lat = lat
    @lon = lon
  end

  def self.all
    LOCATIONS.map { |loc| new(**loc) }
  end

  def self.find_by_name(name)
    all.find { |loc| loc.name == name }
  end

  def slug
    name.parameterize
  end
end
