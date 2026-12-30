# default_cassette_options

The initial value of `default_cassette_options` is the following hash.

  ```ruby
  {
    record: :once,
    record_on_error: true,
    match_requests_on: [:method, :uri],
    allow_unused_http_interactions: true,
    drop_unused_requests: false,
    serialize_with: :yaml,
    persist_with: :file_system,
    persister_options: {}
  }
  ```

  Assigning a hash to `default_cassette_options` updates only the keys
  you supply. Options passed to an individual cassette take precedence
  for that cassette.

## Background

_Given_ a file named "vcr_setup.rb" with:

```ruby
require 'vcr'

VCR.configure do |c|
  c.default_cassette_options = { record: :new_episodes, erb: true }

  # not important for this example, but must be set to something
  c.hook_into :webmock
  c.cassette_library_dir = 'cassettes'
end
```

## cassettes get default values from configured `default_cassette_options`

_Given_ a file named "default_cassette_options.rb" with:

```ruby
require 'vcr_setup.rb'

VCR.use_cassette('example') do
  puts "Record Mode: #{VCR.current_cassette.record_mode}"
  puts "ERB: #{VCR.current_cassette.erb}"
end
```

_When_ I run `ruby default_cassette_options.rb`

_Then_ the output should contain:

```
Record Mode: new_episodes
ERB: true
```

## `:match_requests_on` defaults to `[:method, :uri]` when it has not been set

_Given_ a file named "default_cassette_options.rb" with:

```ruby
require 'vcr_setup.rb'

VCR.use_cassette('example') do
  puts "Match Requests On: #{VCR.current_cassette.match_requests_on.inspect}"
end
```

_When_ I run `ruby default_cassette_options.rb`

_Then_ the output should contain "Match Requests On: [:method, :uri]".

## `:record` defaults to `:once` when it has not been set

_Given_ a file named "default_record_mode.rb" with:

```ruby
require 'vcr'

VCR.configure do |c|
  # not important for this example, but must be set to something
  c.hook_into :webmock
  c.cassette_library_dir = 'cassettes'
end

VCR.use_cassette('example') do
  puts "Record mode: #{VCR.current_cassette.record_mode.inspect}"
end
```

_When_ I run `ruby default_record_mode.rb`

_Then_ the output should contain "Record mode: :once".

## `:record_on_error` defaults to `true` when it has not been set

_Given_ a file named "default_record_on_error.rb" with:

```ruby
require 'vcr'

VCR.configure do |c|
  # not important for this example, but must be set to something
  c.hook_into :webmock
  c.cassette_library_dir = 'cassettes'
end

VCR.use_cassette('example') do
  puts "Record on error: #{VCR.current_cassette.record_on_error}"
end
```

_When_ I run `ruby default_record_on_error.rb`

_Then_ the output should contain "Record on error: true".

## `:drop_unused_requests` defaults to `false` when it has not been set

_Given_ a file named "default_drop_unused_requests.rb" with:

```ruby
require 'vcr'

VCR.configure do |c|
  # not important for this example, but must be set to something
  c.hook_into :webmock
  c.cassette_library_dir = 'cassettes'
end

VCR.use_cassette('example') do
  puts "Drop unused requests: #{VCR.current_cassette.drop_unused_requests}"
end
```

_When_ I run `ruby default_drop_unused_requests.rb`

_Then_ the output should contain "Drop unused requests: false".

## cassettes can set their own options

_Given_ a file named "default_cassette_options.rb" with:

```ruby
require 'vcr_setup.rb'

VCR.use_cassette('example', re_record_interval: 10000) do
  puts "Re-record Interval: #{VCR.current_cassette.re_record_interval}"
end
```

_When_ I run `ruby default_cassette_options.rb`

_Then_ the output should contain "Re-record Interval: 10000".

## cassettes can override default options

_Given_ a file named "default_cassette_options.rb" with:

```ruby
require 'vcr_setup.rb'

VCR.use_cassette('example', record: :none, erb: false) do
  puts "Record Mode: #{VCR.current_cassette.record_mode}"
  puts "ERB: #{VCR.current_cassette.erb}"
end
```

_When_ I run `ruby default_cassette_options.rb`

_Then_ the output should contain:

```
Record Mode: none
ERB: false
```
