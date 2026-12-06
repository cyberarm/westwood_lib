# WestwoodLib

A library for working with Westwood's file formats used in Command & Conquer: Renegade.

## Installation

Install the gem and add to the application's Gemfile by executing:

```bash
bundle add westwood_lib
```

If bundler is not being used to manage dependencies, install the gem by executing:

```bash
gem install westwood_lib
```

## Usage

### WWMix
Read and write to westwood's MIX1 archive format
```ruby
require "westwood_lib"

mix = WestwoodLib::WWMix.new(path: "/path/to/file.mix")
mix.load

pp mix.entries
```

### WWTranslateDB
Read contents of "strings.tdb"
```ruby
require "westwood_lib"

File.open("/path/to/strings.tdb") do |io|
  db = WestwoodLib::WWTranslateDB.new(io: io)
  db.load

  pp db.categories
```

### WWW3D
Load contents of .w3d files (meshes, pivots, etc.)
```ruby
require "westwood_lib"

File.open("/path/to/file.w3d") do |io|
  w3d = WestwoodLib::WWW3D.new(io: io)
  w3d.load

  pp w3d.meshes.count
end
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake test` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`. To release a new version, update the version number in `version.rb`, and then run `bundle exec rake release`, which will create a git tag for the version, push git commits and the created tag, and push the `.gem` file to [rubygems.org](https://rubygems.org).

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/cyberarm/westwood_lib.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
