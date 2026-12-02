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

    def find(entry_name)
      entries = select(entry_name)

      # TODO: Check that we've selected the "correct" entry
      # in this order (i.e. loose files, then reverse alphabetical*):
      # ["loose_file.w3d", "C&C_MAP.mix", "Always3.dat", "Always2.dat", "Always.dat"]
      return entries&.last
    end

    def select(entry_name)
      @entries.find { |k, v| k == entry_name.upcase }&.last
    end

    def find_proxy(pivot_name)
      w3d_name = format("%s.W3D", pivot_name.split("~", 2).first)

      find(w3d_name)
    end

    def select_proxy(pivot_name)
      w3d_name = format("%s.W3D", pivot_name.split("~", 2).first)

      select(w3d_name)
    end
  end
end
