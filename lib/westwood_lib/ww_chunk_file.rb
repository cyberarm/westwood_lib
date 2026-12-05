require "stringio"

module WestwoodLib
  # Read Westwood's chunk based file formats
  class WWChunkFile
    SIZEOF_CHUNK_HEADER = 8
    SIZEOF_MICROCHUNK_HEADER = 2

    W3D_CHUNK_ENUMS = {}

    Chunk = Struct.new(
      :id, # uint32_t
      :size, # uint32_t
      :chunk_end # added helper: uint32_t
    )

    def initialize(io:)
      @io = io
      @io_size = @io.size

      # keeps track of active chunks
      @chunks = []
      # keeps track of how much of a chunk has been read/written
      @chunk_position = []
      # index of active chunk
      @chunk_index = 0

      # chunk header for active micro chunk
      @micro_chunk = nil
      # keep track how much of a micro chunk has been read/written
      @micro_chunk_position = 0
    end

    # naive helper function
    def each_chunk(&block)
      while (open_chunk)
        block&.call(current_chunk)

        close_chunk
      end
    end

    # Mimic C API
    def open_chunk(&block)
      raise "A micro chunk is open! Cannot read next chunk until micro chunk is closed." if @micro_chunk

      # Return false if the parent chunk has been completely eaten and so there are no more subchunks to open.
      return false if @chunk_index > 0 && current_chunk_position == current_chunk_length

      # Return false if we're unable to read the required number of bytes for chunk header
      return false if @io_size - @io.pos < SIZEOF_CHUNK_HEADER

      @chunks[@chunk_index] = read_chunk_header

      @chunk_position[@chunk_index] = 0
      @chunk_index += 1

      if block_given?
        block.call

        close_chunk
      end

      true
    end

    def close_chunk
      raise "A micro chunk is open! Cannot close chunk until micro chunk is closed." if @micro_chunk

      current_size = current_chunk_length

      if (current_chunk_position < current_size)
        self.raw_pos = current_chunk.chunk_end
      end

      @chunk_index -= 1

      if @chunk_index.positive?
        self.current_chunk_position += current_size + SIZEOF_CHUNK_HEADER
      end

      true
    end

    def open_micro_chunk(&block)
      raise "A micro chunk is already open! Only one may be open at a time." if @micro_chunk

      return false unless readable?(SIZEOF_MICROCHUNK_HEADER)

      @micro_chunk = read_micro_chunk_header
      @micro_chunk_position = 0

      if block_given?
        block.call

        close_micro_chunk
      end

      true
    end

    def close_micro_chunk
      raise "No micro chunk currently open" unless @micro_chunk

      if current_micro_chunk_position < current_micro_chunk_length
        self.raw_pos = @micro_chunk.chunk_end

        # Update position in normal chunk
        if @chunk_index.positive?
          self.current_chunk_position += current_micro_chunk_length - current_micro_chunk_position
        end
      end

      @micro_chunk = nil
      @micro_chunk_position = 0

      true
    end

    # TODO: writing api
    def begin_chunk(id)
      raise NotImplementedError
    end

    # TODO: writing api
    def end_chunk
      raise NotImplementedError
    end

    # TODO: writing api
    def begin_micro_chunk(id)
      raise "micro chunk id value must not exceed 255 (uint8_t)" unless id <= 255

      raise NotImplementedError
    end

    # TODO: writing api
    def end_micro_chunk
      raise NotImplementedError
    end

    def current_chunk
      raise "No active chunk" unless @chunk_index >= 1

      @chunks[@chunk_index - 1]
    end

    def current_chunk_id
      raise "No active chunk" unless @chunk_index >= 1

      @chunks[@chunk_index - 1].id
    end

    def current_chunk_length
      raise "No active chunk" unless @chunk_index >= 1

      @chunks[@chunk_index - 1].size
    end

    def current_chunk_position
      raise "No active chunk" unless @chunk_index >= 1

      @chunk_position[@chunk_index - 1]
    end

    def current_chunk_position=(n)
      raise "No active chunk" unless @chunk_index >= 1

      @chunk_position[@chunk_index - 1] = n
    end

    def current_chunk_depth
      @chunk_index
    end

    def current_micro_chunk
      raise "No active micro chunk" unless @micro_chunk

      @micro_chunk
    end

    def current_micro_chunk_id
      raise "No active micro chunk" unless @micro_chunk

      @micro_chunk.id
    end

    def current_micro_chunk_length
      raise "No active micro chunk" unless @micro_chunk

      @micro_chunk.size
    end

    def current_micro_chunk_position
      raise "No active micro chunk" unless @micro_chunk

      @micro_chunk_position
    end

    def debug_chunk(enum_hash = self.class::W3D_CHUNK_ENUMS)
      data = [:chunk, enum_hash[current_chunk_id] || current_chunk_id, @chunk_index, current_chunk_position, current_chunk_length, @io.pos]
      format("%s%s", "  " * @chunk_index, data.join(", "))
    end

    def debug_micro_chunk(enum_hash = self.class::W3D_CHUNK_ENUMS)
      data = [:micro_chunk, enum_hash[current_micro_chunk_id] || current_micro_chunk_id, @chunk_index, current_micro_chunk_position, current_micro_chunk_length, @io.pos]
      format("%s%s", "  " * (@chunk_index + 1), data.join(", "))
    end

    def pos
      @io.pos
    end

    # bypass chunk and micro chunk boundry checks
    def raw_pos=(n)
      @io.pos = n
    end

    def pos=(n)
      @io.pos = n
    end

    def size
      @io_size
    end

    def read_chunk_header
      Chunk.new(
        raw_read_uint32,
        chunk_size = (raw_read_uint32 & 0x7FFFFFFF),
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

    # returns true if the current chunk or micro chunk can have `length` bytes read without exceeding its length.
    def readable?(length)
      return false unless @chunk_index >= 1

      if current_chunk_position + length > current_chunk_length
        return false
      end

      if @micro_chunk && current_micro_chunk_position + length > current_micro_chunk_length
        return false
      end

      if @io.pos + length > @io_size
        return false
      end

      true
    end

    def read(length)
      raise "No active chunk" unless @chunk_index >= 1

      # DEBUG
      # pp [current_chunk_position, current_chunk_length, length]

      if current_chunk_position + length > current_chunk_length
        raise "Requested read (#{length} bytes) would exceed current chunk size"
      end

      if @micro_chunk && current_micro_chunk_position + length > current_micro_chunk_length
        raise "Requested read (#{length} bytes) would exceed current micro chunk size"
      end

      if @io.pos + length > @io_size
        raise "Requested read (#{length} bytes) would exceed IO size"
      end

      self.current_chunk_position += length

      if @micro_chunk
        @micro_chunk_position += length
      end

      @io.read(length)
    end

    def read_fixed_string(length)
      @io.read(length).unpack1("Z*").force_encoding("UTF-8")
    end

    def read_fixed_wide_string(length)
      @io.read(length).unpack1("A*").force_encoding("UTF-16")
    end

    # Search ahead for null byte then reset cursor and read string contents
    def read_string
      pos = @io.pos

      while (byte = @io.getbyte)
        break if byte.zero?

        raise "Unexpected EOL" unless byte
      end

      string_length = @io.pos - pos

      # reset cursor to initial position
      @io.pos = pos

      read_fixed_string(string_length - 1)
    end

    def read_uint8
      read(1).unpack1("C")
    end

    def read_int8
      read(1).unpack1("c")
    end

    def read_uint16
      read(2).unpack1("S")
    end

    def read_int16
      read(2).unpack1("s")
    end

    # Read directly from IO without tracking read bytes
    def raw_read_uint32
      @io.read(4).unpack1("L<")
    end

    def read_uint32
      read(4).unpack1("L<")
    end

    def read_uint32_array(count)
      read(4 * count).unpack("L<#{count}")
    end

    def read_int32
      read(4).unpack1("l<")
    end

    def read_float
      read(4).unpack1("e")
    end

    def read_vector2f
      read(8).unpack("e2")
    end

    def read_vector3f
      read(12).unpack("e3")
    end

    def read_vector4f
      read(16).unpack("e4")
    end

    def read_vector4_uint8
      read(4).unpack("C4")
    end

    def read_rgb
      r, g, b, a = read_vector4_uint8

      WWW3D::RGBA.new(r, g, b, nil)
    end

    def read_rgba
      r, g, b, a = read_vector4_uint8

      WWW3D::RGBA.new(r, g, b, a)
    end
  end
end
