# frozen_string_literal: true
require 'mechanize/test_case'
require 'minitest/mock'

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

  def test_page_forms_does_not_generate_key
    page = html_page '<form><keygen name="userkey" challenge="c"></form>'

    OpenSSL::PKey::RSA.stub(:new, ->(*) { flunk "generated a key while parsing" }) do
      assert_kind_of Mechanize::Form::Keygen, page.forms.first.field_with(name: 'userkey')
    end
  end

  def test_key_generated_once_on_first_use
    generated = 0
    rsa_new = OpenSSL::PKey::RSA.method(:new)
    keygen = Mechanize::Form::Keygen.new node('keygen', 'name' => 'userkey', 'challenge' => 'c')

    OpenSSL::PKey::RSA.stub(:new, ->(*args) { generated += 1; rsa_new.call(*args) }) do
      assert_equal 0, generated

      value = keygen.value
      assert_equal 1, generated
      assert_same value, keygen.value
      assert_equal [['userkey', value]], keygen.query_value
      assert_equal keygen.key.public_key.to_pem,
                   OpenSSL::Netscape::SPKI.new(value).public_key.to_pem
      assert_equal 1, generated
    end
  end

  def test_given_value_does_not_generate_key
    keygen = Mechanize::Form::Keygen.new node('keygen', 'name' => 'userkey'), 'given'

    OpenSSL::PKey::RSA.stub(:new, ->(*) { flunk "generated a key for a field with a value" }) do
      assert_equal 'given', keygen.value
      assert_nil keygen.key
      assert_equal [['userkey', 'given']], keygen.query_value
    end
  end

end

