require "stringio"

module WestwoodLib
  # Read Westwood's chunk based file formats
  class WWChunkFile
    Chunk = Struct.new(
      :chunk_type, # uint32_t
      :chunk_size, # uint32_t
      :chunk_end # added helper: uint32_t
    )

    def initialize(io:)
      @io = io
      @io_size = @io.size
    end

    def each_chunk(&block)
      @io.rewind
      io_size = @io.size

      while (@io.pos < io_size - 8)
        chunk = read_chunk_header

        block&.call(chunk)

        # Walk past chunk contents
        @io.pos = chunk.chunk_end
      end
    end

    def pos
      @io.pos
    end

    def pos=(n)
      @io.pos = n
    end

    def size
      @io_size
    end

    def read_chunk_header
      Chunk.new(
        read_uint32,
        chunk_size = (read_uint32 & 0x7FFFFFFF),
        @io.pos + chunk_size
      )
    end

    def read_micro_chunk_header
      Chunk.new(
        read_uint8,
        chunk_size = read_uint8,
        @io.pos + chunk_size
      )
    end

    def read_fixed_string(length)
      @io.read(length).unpack1("Z*").force_encoding("UTF-8")
    end

    # Search ahead for null byte then reset cursor and read string contents
    def read_string
      pos = @io.pos

      while (byte = @io.getbyte)
        break if byte.zero?

        raise "Unexpected EOL" unless byte
      end

      length = @io.pos - pos
      @io.pos = pos

      pp [length, pos]

      read_fixed_string(length - 1)
    end

    def read_uint8
      @io.getbyte
    end

    def read_int8
      @io.read(1).unpack1("c")
    end

    def read_uint16
      @io.read(1).unpack1("c")
    end

    def read_uint16
      @io.read(1).unpack1("S")
    end

    def read_int16
      @io.read(1).unpack1("s")
    end

    def read_uint32
      @io.read(4).unpack1("L<")
    end

    def read_int32
      @io.read(4).unpack1("l<")
    end

    def read_float
      @io.read(4).unpack("e")
    end

    def read_vector2f
      @io.read(8).unpack("e2")
    end

    def read_vector3f
      @io.read(12).unpack("e3")
    end

    def read_vector4f
      @io.read(16).unpack("e4")
    end
  end
end
