require_relative "ww_chunk_file"

module WestwoodLib
  class WWTranslateDB < WWChunkFile
    LANG_ID_ENGLISH = 0
    LANG_ID_FRENCH = 1
    LANG_ID_GERMAN = 2
    LANG_ID_SPANISH = 3
    LANG_ID_CHINESE = 4
    LANG_ID_JAPANESE = 5
    LANG_ID_KOREAN = 6

    CHUNK_ID_VARIABLES = 0x07141200
    CHUNK_ID_OBJECTS = 0x07141201
    CHUNK_ID_CATEGORIES = 0x07141202

    def initialize(io:)
      @io = io

      @categories = []
      @objects = []
      @variables = []
    end

    def load
      chunk = read_chunk_header
      pp chunk
      @io.rewind
      micro_chunk = read_micro_chunk_header
      pp micro_chunk

      while (@io.pos < @io.size)
        micro_chunk = read_micro_chunk_header
        # pp micro_chunk

        case micro_chunk.chunk_type
        when CHUNK_ID_CATEGORIES
          parse_categories(micro_chunk)
        when CHUNK_ID_OBJECTS
          parse_objects(micro_chunk)
        when CHUNK_ID_VARIABLES
          parse_variables(micro_chunk)
        end

        @io.pos = micro_chunk.chunk_end
      end

      true
    end

    def parse_categories(micro_chunk)
      pp micro_chunk
    end

    def parse_objects(micro_chunk)
      pp micro_chunk
    end

    def parse_variables(micro_chunk)
      pp micro_chunk
    end
  end
end
