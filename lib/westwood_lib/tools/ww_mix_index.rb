require_relative "../ww_mix"

module WestwoodLib
  # Index contents of all .mix and .dat files in the specified directory
  class WWMixIndex
    attr_reader :path, :entries

    def initialize(path:)
      @path = path
      @entries = {}

      Dir.glob("#{path}/*.*").each do |file|
        next unless File.extname(file.downcase) =~ /\.mix|\.dat/

        mix = WWMix.new(path: file)
        unless mix.load
          puts "Failed to load #{file}: #{mix.error_reason}"
          next
        end

        mix.entries.each do |entry|
          @entries[entry.name.upcase] ||= []
          @entries[entry.name.upcase] << entry
        end
      end

      @entries.freeze
    end
  end
end
