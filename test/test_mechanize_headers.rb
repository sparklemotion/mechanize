# frozen_string_literal: true
require 'mechanize/test_case'

class TestMechanizeHeaders < Mechanize::TestCase
  def setup
    super

    @headers = Mechanize::Headers.new
    @headers['content-type'] = 'text/html'
    @headers['Content-encoding'] = 'gzip'
    @headers['SERVER'] = 'Apache/2.2'
  end

  def test_aref
    assert_equal('Apache/2.2', @headers['server'])
    assert_equal('text/html', @headers['Content-Type'])
  end

  def test_key?
    assert_equal(true, @headers.key?('content-Encoding'))
  end

  def test_include_eh_is_case_insensitive
    assert_equal(true, @headers.include?('Content-Type'))
    assert_equal(true, @headers.has_key?('Content-Type'))
    assert_equal(true, @headers.member?('Content-Type'))
    assert_equal(false, @headers.include?('X-Missing'))
  end

  def test_fetch_is_case_insensitive
    assert_equal('text/html', @headers.fetch('Content-Type'))
    assert_equal('default', @headers.fetch('X-Missing', 'default'))
    assert_equal('block', @headers.fetch('X-Missing') { 'block' })
    assert_raises(KeyError) { @headers.fetch('X-Missing') }
  end

  def test_store_is_case_insensitive
    @headers.store('X-Custom-Header', 'value')
    assert_equal('value', @headers['x-custom-header'])
  end

  def test_delete_is_case_insensitive
    assert_equal('text/html', @headers.delete('Content-Type'))
    assert_equal(false, @headers.key?('content-type'))
  end

  def test_dig_is_case_insensitive
    assert_equal('text/html', @headers.dig('Content-Type'))
    assert_nil(@headers.dig('X-Missing'))
  end

  def test_values_at_is_case_insensitive
    assert_equal(['text/html', 'gzip'],
                 @headers.values_at('Content-Type', 'Content-Encoding'))
  end

  def test_fetch_values_is_case_insensitive
    assert_equal(['text/html', 'gzip'],
                 @headers.fetch_values('Content-Type', 'Content-Encoding'))
  end

  def test_assoc_is_case_insensitive
    assert_equal(['content-type', 'text/html'], @headers.assoc('Content-Type'))
  end

  def test_canonical_each
    all_keys = ['Content-Type', 'Content-Encoding', 'Server']
    keys = all_keys.dup
    @headers.canonical_each { |key, value|
      case keys.delete(key)
      when *all_keys
        # ok
      else
        flunk "unexpected key: #{key}"
      end
    }
    assert_equal([], keys)
  end
end
