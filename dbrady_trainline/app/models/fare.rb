module Models
  class Fare
    attr_reader :name, :price_in_cents, :currency, :comfort_class

    def initialize(data)
      @name = data["name"]
      @price_in_cents = data["price_in_cents"]
      @currency = data["currency"]
      @comfort_class = data["comfort_class"]
    end

    def to_h
      {
        name: name,
        price_in_cents: price_in_cents,
        currency: currency,
        comfort_class: comfort_class
      }
    end
  end
end