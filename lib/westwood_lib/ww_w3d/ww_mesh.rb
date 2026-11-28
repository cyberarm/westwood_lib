require "stringio"

require_relative "../ww_w3d"

module WestwoodLib
  # Loader for .w3d files
  # See: https://github.com/w3dhub/OpenW3D/blob/main/Code/ww3d2/w3d_file.h
  class WWW3D
    class WWMesh
      def initialize(io:, chunk:)
        @io = io
        @chunk = chunk

        @header = MeshHeader.new
        @material_info = MaterialInfo.new
        @triangles = []
        @vertices = []
        @vertex_normals = []
        @vertex_shade_indices = []
        @vertex_materials = []

        load

        pp @header
      end

      def load
        while (@io.pos < @chunk.chunk_end)
          micro_chunk = @io.read_chunk_header
          pp W3D_CHUNK_ENUMS[micro_chunk.chunk_type] || micro_chunk.chunk_type

          case micro_chunk.chunk_type
          when W3D_CHUNK_MESH_HEADER3
            parse_header
          when W3D_CHUNK_VERTICES
            parse_vertices(micro_chunk)
          when W3D_CHUNK_VERTEX_NORMALS
            parse_vertex_normals(micro_chunk)
          when W3D_CHUNK_TRIANGLES
            parse_triangles(micro_chunk)
          when W3D_CHUNK_VERTEX_SHADE_INDICES
            parse_vertex_shade_indices(micro_chunk)
          when W3D_CHUNK_MATERIAL_INFO
            parse_material_info(micro_chunk)
          when W3D_CHUNK_VERTEX_MATERIALS
            parse_vertex_materials(micro_chunk)
          when W3D_CHUNK_SHADERS
            parse_shaders(micro_chunk)
          when W3D_CHUNK_TEXTURES
            parse_textures(micro_chunk)
          when W3D_CHUNK_MATERIAL_PASS
            parse_material_pass(micro_chunk)
          when W3D_CHUNK_AABTREE
            parse_chunk_aab_tree(micro_chunk)
          end

          @io.pos = micro_chunk.chunk_end
        end

        true
      end

      def parse_header
        @header.version = @io.read_uint32
        @header.attributes = @io.read_uint32
        @header.mesh_name = @io.read_fixed_string(16)
        @header.container_name = @io.read_fixed_string(16)
        @header.triangle_count = @io.read_uint32
        @header.vertice_count = @io.read_uint32
        @header.material_count = @io.read_uint32
        @header.damage_stages_count = @io.read_uint32
        @header.sort_level = @io.read_int32
        @header.prelit_version = @io.read_uint32
        @header._reserved = @io.read_uint32
        @header.vertex_channels = @io.read_uint32
        @header.face_channels = @io.read_uint32
        @header.min_corner = @io.read_vector3f
        @header.max_corner = @io.read_vector3f
        @header.sphere_center = @io.read_vector3f
        @header.sphere_radius = @io.read_float

        raise "Nope." unless @header._reserved.zero?
      end

      def parse_vertices(micro_chunk)
        while(@io.pos < micro_chunk.chunk_end)
          @vertices << @io.read_vector3f
        end
      end

      def parse_vertex_normals(micro_chunk)
        while(@io.pos < micro_chunk.chunk_end)
          @vertex_normals << @io.read_vector3f
        end
      end

      def parse_triangles(micro_chunk)
        while(@io.pos < micro_chunk.chunk_end)
          @triangles << Triangle.new(
            @io.read_uint32,
            @io.read_uint32,
            @io.read_uint32,
            0, # @io.read_uint32, color_id isn't used?
            @io.read_uint32,
            @io.read_vector3f,
            @io.read_float,
          )
        end
      end

      def parse_vertex_shade_indices(micro_chunk)
        while(@io.pos < micro_chunk.chunk_end)
          @vertex_shade_indices << @io.read_vector3f
        end
      end

      def parse_material_info(micro_chunk)
        @material_info = MaterialInfo.new(
          @io.read_uint32,
          @io.read_uint32,
          @io.read_uint32,
          @io.read_uint32
        )
      end

      def parse_vertex_materials(micro_chunk)
        while(@io.pos < micro_chunk.chunk_end)
          chunk = @io.read_chunk_header

          case chunk.chunk_type
          when W3D_CHUNK_VERTEX_MATERIAL
            inner_chunk = @io.read_chunk_header
            pp W3D_CHUNK_ENUMS[inner_chunk.chunk_type]

            case inner_chunk.chunk_type
            when W3D_CHUNK_VERTEX_MATERIAL_NAME
              pp @io.read_string
            end
          end

          @io.pos = chunk.chunk_end
        end
      end

      def parse_shaders(micro_chunk)
        # pp micro_chunk
      end

      def parse_textures(micro_chunk)
        # pp micro_chunk
      end

      def parse_material_pass(micro_chunk)
        # pp micro_chunk
      end

      def parse_chunk_aab_tree(micro_chunk)
        # pp micro_chunk
      end
    end
  end
end
