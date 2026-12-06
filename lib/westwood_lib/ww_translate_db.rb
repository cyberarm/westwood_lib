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

    CHUNK_ID_TRANSLATE_DB = 0x00090000
    CHUNK_ID_TRANSLATE_OBJ =  0x00090001
    CHUNK_ID_TDBCATEGORY =  0x00090002
    CHUNK_ID_STRING_TWIDDLER =  0x00090003

    CHUNK_ID_VARIABLES = 0x07141200
    CHUNK_ID_OBJECTS = 0x07141201
    CHUNK_ID_CATEGORIES = 0x07141202

    SIMPLEFACTORY_CHUNK_ID_OBJ_POINTER = 0x00100100
    SIMPLEFACTORY_CHUNK_ID_OBJ_DATA = 0x00100101

    CATEGORY_CHUNK_ID_VARIABLES = 0x11221022
    CATEGORY_CHUNK_ID_BASE_CLASS = 0x11221023

    TRANSLATEOBJ_CHUNK_ID_VARIABLES = 0x06141108
    TRANSLATEOBJ_CHUNK_ID_BASE_CLASS = 0x06141109
    TRANSLATEOBJ_CHUNK_ID_ENGLISH_STRING = 0x0614110A
    TRANSLATEOBJ_CHUNK_ID_TRANSLATED_STRING = 0x0614110B

    STRINGTWIDDLER_CHUNK_ID_VARIABLES = 0x07310319
    STRINGTWIDDLER_CHUNK_ID_BASE_CLASS = 0x0731031A

    VAR_ID_ID = 1
    VAR_ID_NAME = 2

    VAR_ID_VERSION_NUMBER = 1
    VAR_ID_LANGUAGE_ID = 2

    VAR_ID_ID_DESC = 2
    VAR_ID_STRING = 3
    VAR_ID_ENGLISH_STRING = 4
    VAR_ID_SOUND_ID = 5
    VAR_ID_ANIMATION_NAME = 6
    VAR_ID_CATEGORY_ID = 7

    # generate "enums" from constants
    W3D_CHUNK_ENUMS = constants.select { |sym| sym.to_s.include?("CHUNK_ID_") }.map { |sym| [const_get(sym), sym] }.to_h
    W3D_LANGUAGE_ENUMS = constants.select { |sym| sym.to_s.start_with?("LANG_ID_") }.map { |sym| [const_get(sym), sym] }.to_h
    W3D_VARIABLE_ENUMS = constants.select { |sym| sym.to_s.start_with?("VAR_ID_") }.map { |sym| [const_get(sym), sym] }.to_h

    TranslateObject = Struct.new(
      :english_string, # string
      :id_description, # string
      :id, # uint32_t
      :sound_id, # uint32_t
      :category_id, # uint32_t
      :animation_name, # string
      :translated_strings # string[]
    )

    attr_reader :categories, :objects

    def initialize(io:)
      super

      @version_number = -1
      @language_id = -1

      @categories = []
      @objects = []
    end

    def load
      # Jump ahead of unknown non chunk data header?
      # @io.pos = 21

      open_chunk do
        raise "Unexpected chunk type: #{current_chunk_id}, expected: #{CHUNK_ID_TRANSLATE_DB}" unless current_chunk_id == CHUNK_ID_TRANSLATE_DB

        puts debug_chunk if WESTWOOD_LIB_DEBUG

        while (open_chunk)
          case current_chunk_id
          when CHUNK_ID_VARIABLES
            puts debug_chunk if WESTWOOD_LIB_DEBUG
            parse_variables
          when CHUNK_ID_OBJECTS
            puts debug_chunk if WESTWOOD_LIB_DEBUG
            parse_objects
          when CHUNK_ID_CATEGORIES
            puts debug_chunk if WESTWOOD_LIB_DEBUG
            parse_categories
          else
            puts "? #{debug_chunk.sub("  ", "")}" if WESTWOOD_LIB_DEBUG
          end

          close_chunk
        end
      end

      true
    end

    def parse_categories
      while (open_chunk)
        puts debug_chunk if WESTWOOD_LIB_DEBUG

        case current_chunk_id
        when CHUNK_ID_TDBCATEGORY
          while(open_chunk)
            case current_chunk_id
            when SIMPLEFACTORY_CHUNK_ID_OBJ_POINTER
            when SIMPLEFACTORY_CHUNK_ID_OBJ_DATA
              puts debug_chunk if WESTWOOD_LIB_DEBUG

              parse_category
            else
              puts "?++ #{debug_chunk.sub("    ", "")}" if WESTWOOD_LIB_DEBUG
            end

            close_chunk
          end
        else
          puts "?+ #{debug_chunk.sub("   ", "")}" if WESTWOOD_LIB_DEBUG
        end

        close_chunk
      end
    end

    def parse_category
      while(open_chunk)
        case current_chunk_id
        when CATEGORY_CHUNK_ID_BASE_CLASS
          puts debug_chunk if WESTWOOD_LIB_DEBUG
        when CATEGORY_CHUNK_ID_VARIABLES
          puts debug_chunk if WESTWOOD_LIB_DEBUG

          category_id = -1
          open_micro_chunk do
            puts debug_micro_chunk if WESTWOOD_LIB_DEBUG
            category_id = read_uint32
          end

          # category name
          open_micro_chunk do
            puts debug_micro_chunk if WESTWOOD_LIB_DEBUG
            category_name = read_fixed_string(current_micro_chunk_length)
            @categories[category_id] = category_name
          end
        else
          puts "?+++ #{debug_chunk.sub("     ", "")}" if WESTWOOD_LIB_DEBUG
        end

        close_chunk
      end
    end

    def parse_objects
      while(open_chunk)
        case current_chunk_id
        when CHUNK_ID_TRANSLATE_OBJ
          puts debug_chunk if WESTWOOD_LIB_DEBUG
          while(open_chunk)
            case current_chunk_id
            when SIMPLEFACTORY_CHUNK_ID_OBJ_POINTER
            when SIMPLEFACTORY_CHUNK_ID_OBJ_DATA
              puts debug_chunk if WESTWOOD_LIB_DEBUG
              parse_object
            else
              puts "?+++ #{debug_chunk.sub("     ", "")}" if WESTWOOD_LIB_DEBUG
            end

            close_chunk
          end
        else
          puts "?++ #{debug_chunk.sub("    ", "")}" if WESTWOOD_LIB_DEBUG
        end

        close_chunk
      end
    end

    def parse_object
      translate_object = TranslateObject.new
      translate_object.translated_strings ||= []

      while(open_chunk)
        case current_chunk_id
        when TRANSLATEOBJ_CHUNK_ID_BASE_CLASS
        when TRANSLATEOBJ_CHUNK_ID_VARIABLES
          puts debug_chunk if WESTWOOD_LIB_DEBUG
          while(open_micro_chunk)
            case current_micro_chunk_id
            when VAR_ID_ID
              puts debug_micro_chunk(W3D_VARIABLE_ENUMS) if WESTWOOD_LIB_DEBUG
              translate_object.id = read_uint32
            when VAR_ID_ID_DESC
              puts debug_micro_chunk(W3D_VARIABLE_ENUMS) if WESTWOOD_LIB_DEBUG
              translate_object.id_description = read_fixed_string(current_micro_chunk_length)
            when VAR_ID_ENGLISH_STRING
              puts debug_micro_chunk(W3D_VARIABLE_ENUMS) if WESTWOOD_LIB_DEBUG
              translate_object.english_string = read_fixed_string(current_micro_chunk_length)
            when VAR_ID_SOUND_ID
              puts debug_micro_chunk(W3D_VARIABLE_ENUMS) if WESTWOOD_LIB_DEBUG
              translate_object.sound_id = read_uint32
            when VAR_ID_ANIMATION_NAME
              puts debug_micro_chunk(W3D_VARIABLE_ENUMS) if WESTWOOD_LIB_DEBUG
              translate_object.animation_name = read_fixed_string(current_micro_chunk_length)
            when VAR_ID_CATEGORY_ID
              puts debug_micro_chunk(W3D_VARIABLE_ENUMS) if WESTWOOD_LIB_DEBUG
              translate_object.category_id = read_uint32
            else
              puts "?+++ #{debug_chunk(W3D_VARIABLE_ENUMS).sub("     ", "")}" if WESTWOOD_LIB_DEBUG
            end

            close_micro_chunk
          end
        when TRANSLATEOBJ_CHUNK_ID_ENGLISH_STRING
          puts debug_chunk if WESTWOOD_LIB_DEBUG
          translate_object.english_string = read_fixed_string(current_chunk_length)
        when TRANSLATEOBJ_CHUNK_ID_TRANSLATED_STRING
          puts debug_chunk if WESTWOOD_LIB_DEBUG
          translate_object.translated_strings << read_fixed_wide_string(current_chunk_length)
        else
          puts "?+++ #{debug_chunk.sub("     ", "")}" if WESTWOOD_LIB_DEBUG
        end

        close_chunk
      end

      @objects << translate_object
    end

    def parse_variables
      open_micro_chunk do
        puts debug_micro_chunk if WESTWOOD_LIB_DEBUG
        @version_number = read_uint32
      end

      open_micro_chunk do
        puts debug_micro_chunk if WESTWOOD_LIB_DEBUG
        @language_id = read_uint32
      end
    end
  end
end
