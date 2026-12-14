# frozen_string_literal: true
##
# This class represents a keygen (public / private key generator) found in a
# Form. When the field has no value, it generates a key pair and computes its
# own value to match the challenge the first time its value or key is read.
# Call key to access the public/private key pair.

class Mechanize::Form::Keygen < Mechanize::Form::Field
  # The challenge for this <keygen>.
  attr_reader :challenge

  def initialize(node, value = nil)
    super
    @challenge = node['challenge']

    @spki = OpenSSL::Netscape::SPKI.new
    @spki.challenge = @challenge.to_s

    @key = nil
  end

  # The key associated with this <keygen> tag. When the field has no value,
  # the first call generates it.
  def key
    generate_key if needs_key?
    @key
  end

  # The value of this field. When the field has no value, the first call
  # generates a key pair and returns the signed public key and challenge.
  def value
    generate_key if needs_key?
    @value
  end

  def query_value
    [[@name, value || '']]
  end

  # Generates a key pair and sets the field's value.
  def generate_key(key_size = 2048)
    # Spec at http://dev.w3.org/html5/spec/Overview.html#the-keygen-element
    @key = OpenSSL::PKey::RSA.new key_size
    @spki.public_key = @key.public_key
    @spki.sign @key, OpenSSL::Digest::MD5.new
    self.value = @spki.to_pem
  end

  private

  def needs_key?
    @key.nil? && (@value.nil? || @value.empty?)
  end
end
