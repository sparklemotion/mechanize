# frozen_string_literal: true

# A Hash that looks up HTTP headers case-insensitively.  Keys are stored
# downcased, so every key-based accessor normalizes its argument the same
# way +[]+ does.
class Mechanize::Headers < Hash
  def [](key)
    super(key.downcase)
  end

  def []=(key, value)
    super(key.downcase, value)
  end
  alias store []=

  def key?(key)
    super(key.downcase)
  end

  alias has_key? key?
  alias include? key?
  alias member? key?

  def fetch(key, *args, &block)
    super(key.downcase, *args, &block)
  end

  def delete(key, &block)
    super(key.downcase, &block)
  end

  def dig(key, *rest)
    super(key.downcase, *rest)
  end

  def values_at(*keys)
    super(*keys.map { |key| key.downcase })
  end

  def fetch_values(*keys, &block)
    super(*keys.map { |key| key.downcase }, &block)
  end

  def assoc(key)
    super(key.downcase)
  end

  def canonical_each
    block_given? or return enum_for(__method__)
    each { |key, value|
      key = key.capitalize
      key.gsub!(/-([a-z])/) { "-#{$1.upcase}" }
      yield [key, value]
    }
  end
end

