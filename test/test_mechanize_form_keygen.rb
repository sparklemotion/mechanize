# frozen_string_literal: true
require 'mechanize/test_case'

class TestMechanizeFormKeygen < Mechanize::TestCase

  def setup
    super

    keygen = node('keygen',
                  'name' => 'userkey',
                  'challenge' => 'f4832e1d200df3df8c5c859edcabe52f')

    @keygen = Mechanize::Form::Keygen.new keygen
  end

  def test_challenge
    assert_equal "f4832e1d200df3df8c5c859edcabe52f", @keygen.challenge
  end

  def test_key
    assert @keygen.key.kind_of?(OpenSSL::PKey::PKey), "Not an OpenSSL key"
    assert @keygen.key.private?, "Not a private key"
  end

  def test_spki_signature
    skip("JRuby PKI doesn't handle this for reasons I've been unable to understand") if RUBY_ENGINE=~/jruby/
    spki = OpenSSL::Netscape::SPKI.new @keygen.value
    assert_equal @keygen.challenge, spki.challenge
    assert_equal @keygen.key.public_key.to_pem, spki.public_key.to_pem
    assert spki.verify(@keygen.key.public_key)
  end

  def test_no_challenge
    keygen = Mechanize::Form::Keygen.new node('keygen', 'name' => 'userkey')

    assert_nil keygen.challenge
    assert keygen.key.private?, "Not a private key"
    assert_equal "", OpenSSL::Netscape::SPKI.new(keygen.value).challenge
  end

  def test_no_challenge_in_page_forms
    page = html_page '<form><keygen name="userkey"></form>'

    assert_equal 1, page.forms.length
    assert_kind_of Mechanize::Form::Keygen, page.forms.first.field_with(name: 'userkey')
  end

end

