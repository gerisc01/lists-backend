require 'sinatra/base'
require_relative './minitest_wrapper'
require 'rack/test'
require_relative './test-api'

class ExceptionsApiTest < MinitestWrapper
  include Rack::Test::Methods

  def app
    Api.new
  end

  def assert_not_found(message)
    assert_equal 404, last_response.status
    assert_equal 'application/json', last_response.content_type
    assert_equal({'error' => 'Not Found', 'message' => message}, JSON.parse(last_response.body))
  end

  def test_unknown_path_failure
    get '/api/nope'
    assert_not_found('Route (GET /api/nope) Not Found')
  end

  def test_unknown_path_raw_bytes_failure
    get '/', {}, 'PATH_INFO' => "/api/h\u00e9\xFF".b
    assert_not_found("Route (GET /api/h\u00e9\uFFFD) Not Found")
  end

  def test_unknown_method_failure
    patch '/api/items/1'
    assert_not_found('Route (PATCH /api/items/1) Not Found')
  end

  # The server's log reads the message too, but the test environment turns it off.
  def test_id_invalid_utf8_failure
    Api.stubs(:dump_errors?).returns(true)
    get '/api/items/%ff'
    assert_not_found("Item (\uFFFD) Not Found")
  end

end
