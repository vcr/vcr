Feature: Allow HTTP connections when no cassette

  `allow_http_connections_when_no_cassette` defaults to `false`. When no
  cassette is inserted, VCR [raises an error](/cassettes/no_cassette.md)
  for an unhandled HTTP request. Set this option to `true` to let these
  requests reach the server.

  Background:
    Given a file named "vcr_setup.rb" with:
      """ruby
      if ARGV.include?('--with-server')
        $server = start_sinatra_app do
          get('/') { "Hello" }
        end
      end

      require 'vcr'

      VCR.configure do |c|
        c.allow_http_connections_when_no_cassette = true
        c.hook_into :webmock
        c.cassette_library_dir = 'cassettes'
        c.default_cassette_options = {
          match_requests_on: [:method, :host, :path]
        }
      end
      """
    And the directory "vcr/cassettes" does not exist

  Scenario: Allow HTTP connections when no cassette
    Given a file named "no_cassette.rb" with:
      """ruby
      require 'vcr_setup.rb'

      puts "Response: " + Net::HTTP.get_response('localhost', '/', $server ? $server.port : 0).body
      """
    When I run `ruby no_cassette.rb --with-server`
    Then the output should contain "Response: Hello"

  Scenario: Cassettes record and replay as normal
    Given a file named "record_replay_cassette.rb" with:
      """ruby
      require 'vcr_setup.rb'

      VCR.use_cassette('localhost') do
        puts "Response: " + Net::HTTP.get_response('localhost', '/', $server ? $server.port : 0).body
      end
      """
    When I run `ruby record_replay_cassette.rb --with-server`
    Then the output should contain "Response: Hello"
    And the file "cassettes/localhost.yml" should contain "Hello"

    When I run `ruby record_replay_cassette.rb`
    Then the output should contain "Response: Hello"

