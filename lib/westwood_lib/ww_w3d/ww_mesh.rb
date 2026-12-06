require "stringio"

require_relative "../ww_w3d"

module WestwoodLib
  # Loader for .w3d files
  # See: https://github.com/w3dhub/OpenW3D/blob/main/Code/ww3d2/w3d_file.h
  class WWW3D
    class WWMesh
      attr_reader :header, :material_info, :triangles, :vertices, :vertex_normals, :vertex_shade_indices,
                  :vertex_materials, :shaders, :textures, :material_passes

      # separated, see TODO
      attr_reader :aabb_header, :aabb_nodes, :aabb_polygon_indices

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
        @shaders = []
        @textures = []
        @material_passes = []

        # TODO: This should probably abstracted into its own AABBTree class
        @aabb_header = nil
        @aabb_nodes = []
        @aabb_polygon_indices = []

        load
      end

      def load
        while (@io.open_chunk)
          current_chunk = @io.current_chunk
          puts format "    :%s", W3D_CHUNK_ENUMS[current_chunk.id] || current_chunk.id if WESTWOOD_LIB_DEBUG

          case @io.current_chunk.id
          when W3D_CHUNK_MESH_HEADER3
            parse_header
          when W3D_CHUNK_VERTICES
            parse_vertices
          when W3D_CHUNK_VERTEX_NORMALS
            parse_vertex_normals
          when W3D_CHUNK_TRIANGLES
            parse_triangles
          when W3D_CHUNK_VERTEX_SHADE_INDICES
            parse_vertex_shade_indices
          when W3D_CHUNK_MATERIAL_INFO
            parse_material_info
          when W3D_CHUNK_VERTEX_MATERIALS
            parse_vertex_materials
          when W3D_CHUNK_SHADERS
            parse_shaders
          when W3D_CHUNK_TEXTURES
            parse_textures
          when W3D_CHUNK_MATERIAL_PASS # TODO
            parse_material_pass
          when W3D_CHUNK_AABTREE
            parse_chunk_aabb_tree
          end

          @io.close_chunk
        end

        true
      end

      def parse_header
        @header.version = @io.read_uint32
        @header.attributes = @io.read_uint32
        @header.mesh_name = @io.read_fixed_string(W3D_NAME_LENGTH)
        @header.container_name = @io.read_fixed_string(W3D_NAME_LENGTH)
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

      def parse_vertices
        @header.vertice_count.times do |i|
          @vertices << @io.read_vector3f
        end
      end

      def parse_vertex_normals
        @header.vertice_count.times do |i|
          @vertex_normals << @io.read_vector3f
        end
      end

      def parse_triangles
        @header.triangle_count.times do |i|
          @triangles << Triangle.new(
            @io.read_uint32_array(3),
            @io.read_uint32,
            @io.read_vector3f,
            @io.read_float,
          )
        end
      end

      def parse_vertex_shade_indices
        @header.vertice_count.times do |i|
          @vertex_shade_indices << @io.read_uint32
        end
      end

      def parse_material_info
        @material_info = MaterialInfo.new(
          @io.read_uint32,
          @io.read_uint32,
          @io.read_uint32,
          @io.read_uint32
        )
      end

      def parse_vertex_materials
        # loop through materials
        @header.material_count.times do
          @io.open_chunk do
            material = VertexMaterial.new

            # loop through material data
            while(@io.open_chunk)
              case @io.current_chunk_id
              when W3D_CHUNK_VERTEX_MATERIAL_NAME
                material.name = @io.read_string
              when W3D_CHUNK_VERTEX_MATERIAL_INFO
                material.attributes = @io.read_uint32
                material.ambient = @io.read_rgb
                material.diffuse = @io.read_rgb
                material.specular = @io.read_rgb
                material.emissive = @io.read_rgb
                material.shininess = @io.read_float
                material.opacity = @io.read_float
                material.translucency = @io.read_float

                @vertex_materials << material
              end

              @io.close_chunk
            end
          end
        end
      end

      def parse_shaders
        @material_info.shader_count.times do
          shader = WWW3D::Shader.new

          shader.depth_compare = @io.read_uint8
          shader._depth_mask = @io.read_uint8
          shader.color_mask = @io.read_uint8
          shader.destination_blend = @io.read_uint8
          shader._fog_function = @io.read_uint8
          shader.primary_gradient = @io.read_uint8
          shader.secondary_gradient = @io.read_uint8
          shader.source_blend = @io.read_uint8
          shader.texturing = @io.read_uint8
          shader.detail_color_function = @io.read_uint8
          shader.detail_alpha_function = @io.read_uint8
          shader._shader_preset = @io.read_uint8
          shader.alpha_test = @io.read_uint8
          shader.post_detail_color_function = @io.read_uint8
          shader.post_detail_alpha_function = @io.read_uint8
          shader._reserved = @io.read_uint8

          @shaders << shader
        end
      end

      def parse_textures
        @material_info.texture_count.times do
          @io.open_chunk do
            texture_info = WWW3D::TextureInfo.new

            while (@io.open_chunk)
              case @io.current_chunk_id
              when W3D_CHUNK_TEXTURE_NAME
                texture_info.name = @io.read_string

                @textures << texture_info
              when W3D_CHUNK_TEXTURE_INFO
                texture_info.attributes = @io.read_uint16
                texture_info.animation_type = @io.read_uint16
                texture_info.frame_count = @io.read_uint32
                texture_info.frame_rate = @io.read_float
              end

              @io.close_chunk
            end
          end
        end
      end

      # FIXME: ToDo. Materials are complicated :)
      def parse_material_pass
        current_texture_stage = 0

        while(@io.open_chunk)
          errored = false

          case @io.current_chunk_id
          when W3D_CHUNK_VERTEX_MATERIAL_IDS
          when W3D_CHUNK_SHADER_IDS
          when W3D_CHUNK_DCG
          when W3D_CHUNK_DIG
          when W3D_CHUNK_SCG
          when W3D_CHUNK_TEXTURE_STAGE
          end

          @io.close_chunk
        end
      end

      def parse_chunk_aabb_tree
        aabbtree_header = AABBTreeHeader.new

        # read header
        @io.open_chunk do
          aabbtree_header.node_count = @io.read_uint32
          aabbtree_header.poly_count = @io.read_uint32

          @aabbtree_header = aabbtree_header
        end

        while(@io.open_chunk)
          case @io.current_chunk_id
          when W3D_CHUNK_AABTREE_POLYINDICES
            @aabb_polygon_indices = @io.read_uint32_array(aabbtree_header.node_count)
          when W3D_CHUNK_AABTREE_NODES
            aabbtree_header.node_count.times do
              node = AABBTreeNode.new

              node.min = @io.read_vector3f
              node.max = @io.read_vector3f
              node.front_or_poly_zero = @io.read_uint32
              node.back_or_poly_count = @io.read_uint32

              @aabb_nodes << node
            end
          end

          @io.close_chunk
        end
      end
    end
  end
end
