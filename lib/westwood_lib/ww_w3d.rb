require "stringio"

require_relative "ww_chunk_file"

module WestwoodLib
  # Loader for .w3d files
  # See: https://github.com/w3dhub/OpenW3D/blob/main/Code/ww3d2/w3d_file.h
  class WWW3D < WWChunkFile
    W3D_NAME_LENGTH = 16

    W3D_CHUNK_MESH = 0x00000000
    W3D_CHUNK_VERTICES = 0x00000002
    W3D_CHUNK_VERTEX_NORMALS = 0x00000003
    W3D_CHUNK_MESH_USER_TEXT = 0x0000000C
    W3D_CHUNK_VERTEX_INFLUENCES = 0x0000000E
    W3D_CHUNK_VERTEX_INFLUENCES_EXTENDED = 0x00000C03
    W3D_CHUNK_MESH_HEADER3 = 0x0000001F
    W3D_CHUNK_TRIANGLES = 0x00000020
    W3D_CHUNK_VERTEX_SHADE_INDICES = 0x00000022

    W3D_CHUNK_PRELIT_UNLIT = 0x00000023
    W3D_CHUNK_PRELIT_VERTEX = 0x00000024
    W3D_CHUNK_PRELIT_LIGHTMAP_MULTI_PASS = 0x00000025
    W3D_CHUNK_PRELIT_LIGHTMAP_MULTI_TEXTURE = 0x00000026

    W3D_CHUNK_MATERIAL_INFO = 0x00000028

    W3D_CHUNK_SHADERS = 0x00000029

    W3D_CHUNK_VERTEX_MATERIALS = 0x0000002A
    W3D_CHUNK_VERTEX_MATERIAL = 0x0000002B
    W3D_CHUNK_VERTEX_MATERIAL_NAME = 0x0000002C
    W3D_CHUNK_VERTEX_MATERIAL_INFO = 0x0000002D
    W3D_CHUNK_VERTEX_MAPPER_ARGS0 = 0x0000002E
    W3D_CHUNK_VERTEX_MAPPER_ARGS1 = 0x0000002F

    W3D_CHUNK_TEXTURES = 0x00000030
    W3D_CHUNK_TEXTURE = 0x00000031
    W3D_CHUNK_TEXTURE_NAME = 0x00000032
    W3D_CHUNK_TEXTURE_INFO = 0x00000033

    W3D_CHUNK_MATERIAL_PASS = 0x00000038
    W3D_CHUNK_VERTEX_MATERIAL_IDS = 0x00000039
    W3D_CHUNK_SHADER_IDS = 0x0000003A
    W3D_CHUNK_DCG = 0x0000003B
    W3D_CHUNK_DIG = 0x0000003C
    W3D_CHUNK_SCG = 0x0000003E
    W3D_CHUNK_FXSHADER_IDS = 0x0000003F

    W3D_CHUNK_TEXTURE_STAGE = 0x00000048
    W3D_CHUNK_TEXTURE_IDS = 0x00000049
    W3D_CHUNK_STAGE_TEXCOORDS = 0x0000004A
    W3D_CHUNK_PER_FACE_TEXCOORD_IDS = 0x0000004

    W3D_CHUNK_FX_SHADERS = 0x00000050
    W3D_CHUNK_FX_SHADER = 0x00000051
    W3D_CHUNK_FX_SHADER_INFO = 0x00000052
    W3D_CHUNK_FX_SHADER_CONSTANT = 0x00000053

    W3D_CHUNK_DEFORM = 0x00000058
    W3D_CHUNK_DEFORM_SET = 0x00000059
    W3D_CHUNK_DEFORM_KEYFRAME = 0x0000005A
    W3D_CHUNK_DEFORM_DATA = 0x0000005B

    W3D_CHUNK_TANGENTS = 0x00000060
    W3D_CHUNK_BINORMALS = 0x00000061

    W3D_CHUNK_PS2_SHADERS = 0x00000080

    W3D_CHUNK_AABTREE = 0x00000090
    W3D_CHUNK_AABTREE_HEADER = 0x00000091
    W3D_CHUNK_AABTREE_POLYINDICES = 0x00000092
    W3D_CHUNK_AABTREE_NODES = 0x00000093

    W3D_CHUNK_HIERARCHY = 0x00000100
    W3D_CHUNK_HIERARCHY_HEADER = 0x00000101
    W3D_CHUNK_PIVOTS = 0x00000102
    W3D_CHUNK_PIVOT_FIXUPS = 0x00000103

    W3D_CHUNK_ANIMATION = 0x00000200
    W3D_CHUNK_ANIMATION_HEADER = 0x00000201
    W3D_CHUNK_ANIMATION_CHANNEL = 0x00000202
    W3D_CHUNK_BIT_CHANNEL = 0x00000203

    W3D_CHUNK_COMPRESSED_ANIMATION = 0x00000280
    W3D_CHUNK_COMPRESSED_ANIMATION_HEADER = 0x00000281
    W3D_CHUNK_COMPRESSED_ANIMATION_CHANNEL = 0x00000282
    W3D_CHUNK_COMPRESSED_BIT_CHANNEL = 0x00000283

    W3D_CHUNK_MORPH_ANIMATION = 0x000002C0
    W3D_CHUNK_MORPHANIM_HEADER = 0x000002C1
    W3D_CHUNK_MORPHANIM_CHANNEL = 0x000002C2
    W3D_CHUNK_MORPHANIM_POSENAME = 0x000002C3
    W3D_CHUNK_MORPHANIM_KEYDATA = 0x000002C4
    W3D_CHUNK_MORPHANIM_PIVOTCHANNELDATA = 0x000002C5

    W3D_CHUNK_HMODEL = 0x00000300
    W3D_CHUNK_HMODEL_HEADER = 0x00000301
    W3D_CHUNK_NODE = 0x00000302
    W3D_CHUNK_COLLISION_NODE = 0x00000303
    W3D_CHUNK_SKIN_NODE = 0x00000304
    OBSOLETE_W3D_CHUNK_HMODEL_AUX_DATA = 0x00000305
    OBSOLETE_W3D_CHUNK_SHADOW_NODE = 0x00000306

    W3D_CHUNK_LODMODEL = 0x00000400
    W3D_CHUNK_LODMODEL_HEADER = 0x00000401
    W3D_CHUNK_LOD = 0x00000402

    W3D_CHUNK_COLLECTION = 0x00000420
    W3D_CHUNK_COLLECTION_HEADER = 0x00000421
    W3D_CHUNK_COLLECTION_OBJ_NAME = 0x00000422
    W3D_CHUNK_PLACEHOLDER = 0x00000423
    W3D_CHUNK_TRANSFORM_NODE = 0x00000424

    W3D_CHUNK_POINTS = 0x00000440

    W3D_CHUNK_LIGHT = 0x00000460
    W3D_CHUNK_LIGHT_INFO = 0x00000461
    W3D_CHUNK_SPOT_LIGHT_INFO = 0x00000462
    W3D_CHUNK_NEAR_ATTENUATION = 0x00000463
    W3D_CHUNK_FAR_ATTENUATION = 0x00000464
    W3D_CHUNK_SPOT_LIGHT_INFO_5_0 = 0x00000465
    W3D_CHUNK_PULSE = 0x00000466

    W3D_CHUNK_EMITTER = 0x00000500
    W3D_CHUNK_EMITTER_HEADER = 0x00000501
    W3D_CHUNK_EMITTER_USER_DATA = 0x00000502
    W3D_CHUNK_EMITTER_INFO = 0x00000503
    W3D_CHUNK_EMITTER_INFOV2 = 0x00000504
    W3D_CHUNK_EMITTER_PROPS = 0x00000505
    OBSOLETE_W3D_CHUNK_EMITTER_COLOR_KEYFRAME = 0x00000506
    OBSOLETE_W3D_CHUNK_EMITTER_OPACITY_KEYFRAME = 0x00000507
    OBSOLETE_W3D_CHUNK_EMITTER_SIZE_KEYFRAME = 0x00000508
    W3D_CHUNK_EMITTER_LINE_PROPERTIES = 0x00000509
    W3D_CHUNK_EMITTER_ROTATION_KEYFRAMES = 0x0000050a
    W3D_CHUNK_EMITTER_FRAME_KEYFRAMES = 0x0000050b
    W3D_CHUNK_EMITTER_BLUR_TIME_KEYFRAMES = 0x0000050c
    W3D_CHUNK_EMITTER_EXTRA_INFO = 0x0000050d

    W3D_CHUNK_AGGREGATE = 0x00000600
    W3D_CHUNK_AGGREGATE_HEADER = 0x00000601
    W3D_CHUNK_AGGREGATE_INFO = 0x00000602
    W3D_CHUNK_TEXTURE_REPLACER_INFO = 0x00000603
    W3D_CHUNK_AGGREGATE_CLASS_INFO = 0x00000604

    W3D_CHUNK_HLOD = 0x00000700
    W3D_CHUNK_HLOD_HEADER = 0x00000701
    W3D_CHUNK_HLOD_LOD_ARRAY = 0x00000702
    W3D_CHUNK_HLOD_SUB_OBJECT_ARRAY_HEADER = 0x00000703
    W3D_CHUNK_HLOD_SUB_OBJECT = 0x00000704
    W3D_CHUNK_HLOD_AGGREGATE_ARRAY = 0x00000705
    W3D_CHUNK_HLOD_PROXY_ARRAY = 0x00000706
    W3D_CHUNK_HLOD_LIGHT_ARRAY = 0x00000707

    W3D_CHUNK_BOX = 0x00000740
    W3D_CHUNK_SPHERE = 0x00000741
    W3D_CHUNK_RING = 0x00000742

    W3D_CHUNK_NULL_OBJECT = 0x00000750

    W3D_CHUNK_LIGHTSCAPE = 0x00000800
    W3D_CHUNK_LIGHTSCAPE_LIGHT = 0x00000801
    W3D_CHUNK_LIGHT_TRANSFORM = 0x00000802

    W3D_CHUNK_DAZZLE = 0x00000900
    W3D_CHUNK_DAZZLE_NAME = 0x00000901
    W3D_CHUNK_DAZZLE_TYPENAME = 0x00000902

    W3D_CHUNK_SOUNDROBJ = 0x00000A00
    W3D_CHUNK_SOUNDROBJ_HEADER = 0x00000A01
    W3D_CHUNK_SOUNDROBJ_DEFINITION = 0x00000A01

    W3D_CHUNK_SECONDARY_VERTICES = 0x00000C00
    W3D_CHUNK_SECONDARY_VERTEX_NORMALS = 0x00000C01

    # generate "enums" from constants
    W3D_CHUNK_ENUMS = constants.select { |sym| sym.to_s.start_with?("W3D_CHUNK_") }.map { |sym| [const_get(sym), sym] }.to_h

    HierarchyHeader = Struct.new(
      :version, # uint32_t
      :name, # string[W3D_NAME_LENGTH]
      :pivot_count, # uint32_t
      :center, # vector3f
    )

    MeshHeader = Struct.new(
      :version, # uint32_t
      :attributes, # uint32_t
      :mesh_name, # string
      :container_name, # string
      :triangle_count, # uint32_t
      :vertice_count, # uint32_t
      :material_count, # uint32_t
      :damage_stages_count, # uint32_t
      :sort_level, # int32_t
      :prelit_version, # uint32_t
      :_reserved, # uint32_t
      :vertex_channels, # uint32_t
      :face_channels, # uint32_t
      :min_corner, # vector3f
      :max_corner, # vector3f
      :sphere_center, # vector3f
      :sphere_radius # float
    )

    TextureCoordinate = Struct.new(
      :u, # float
      :v # float
    )

    # RGB color struct has a padding byte so just use RGBA and set A to nil there
    RGBA = Struct.new(
      :r, # uint8_t
      :g, # uint8_t
      :b, # uint8_t
      :a # uint8_t
    )

    VertexMaterial = Struct.new(
      :name, # OPTIONAL string (loaded separately in W3D_CHUNK_VERTEX_MATERIAL_NAME)
      :attributes, # uint32_t
      :ambient, # RGB
      :diffuse, # RGB
      :specular, # RGB
      :emissive, # RGB
      :shininess, # float
      :opacity, # float
      :translucency # float
    )

    MaterialInfo = Struct.new(
      :pass_count, # uint32_t
      :vertex_material_count, # uint32_t
      :shader_count, # uint32_t
      :texture_count # uint32_t
    )

    Shader = Struct.new(
      :depth_compare, # uint8_t
      :_depth_mask, # uint8_t : OBSOLETE
      :color_mask, # uint8_t
      :destination_blend, # uint8_t
      :_fog_function, # uint8_t : OBSOLETE
      :primary_gradient, # uint8_t
      :secondary_gradient, # uint8_t
      :source_blend, # uint8_t
      :texturing, # uint8_t
      :detail_color_function, # uint8_t
      :detail_alpha_function, # uint8_t
      :_shader_preset, # uint8_t : OBSOLETE
      :alpha_test, # uint8_t
      :post_detail_color_function, # uint8_t
      :post_detail_alpha_function, # uint8_t
      :_reserved # uint8_t
    )

    TextureInfo = Struct.new(
      :name, # string
      :attributes, # uint16_t : OPTIONAL
      :animation_type, # uint16_t : OPTIONAL
      :frame_count, # uint32_t : OPTIONAL
      :frame_rate, # float : OPTIONAL
    )

    Triangle = Struct.new(
      :vertex_id, # uint32_t
      :vertex_normal_id, # uint32_t
      :texture_coordinate_id, # uint32_t
      :attributes, # uint32_t
      :normal, # vector3f
      :distance # float
    )

    AABBTreeHeader = Struct.new(
      :node_count, # uint32_t
      :poly_count, # uint32_t
      :_reserved, # uint32_t (uint32_t padding[6])
      :_reserved1, # uint32_t
      :_reserved2, # uint32_t
      :_reserved3, # uint32_t
      :_reserved4, # uint32_t
      :_reserved5, # uint32_t
    )

    AABBTreeNode = Struct.new(
      :min, # vector3f
      :max, # vector3f
      :front_or_poly_zero, # uint32_t
      :back_or_poly_count, # uint32_t
    )

    Pivot = Struct.new(
      :name, # string[W3D_NAME_LENGTH]
      :parent_idx, # uint32_t
      :translation, # vector3f
      :euler_angles, # vector3f
      :rotation, # vector4f (Quaternion)
      :is_proxy, # helper
    )

    attr_reader :hierarchy_header, :pivots, :meshes

    def initialize(io:)
      super

      @hierarchy_header = nil
      @meshes = []
      @pivots = []
    end

    def load
      each_chunk do |chunk|
        pp W3D_CHUNK_ENUMS[chunk.id]

        case chunk.id
        when W3D_CHUNK_HIERARCHY
          parse_hierarchy
        when W3D_CHUNK_MESH
          @meshes << WWMesh.new(io: self, chunk: chunk)
        when W3D_CHUNK_HLOD
          nil
        end
      end

      true
    end

    def parse_hierarchy
      header = HierarchyHeader.new

      open_chunk do
        raise "Expected W3D_CHUNK_HIERARCHY_HEADER chunk" unless current_chunk_id == W3D_CHUNK_HIERARCHY_HEADER

        header.version = read_uint32
        header.name = read_fixed_string(W3D_NAME_LENGTH)
        header.pivot_count = read_uint32
        header.center = read_vector3f

        @hierarchy_header = header
      end

      while(open_chunk)
        case current_chunk_id
        when W3D_CHUNK_PIVOTS
          header.pivot_count.times do
            pivot = Pivot.new
            pivot.name = read_fixed_string(W3D_NAME_LENGTH)
            pivot.parent_idx = read_uint32
            pivot.translation = read_vector3f
            pivot.euler_angles = read_vector3f
            pivot.rotation = read_vector4f

            pivot.is_proxy = pivot.name.include?("~")

            @pivots << pivot
          end
        end

        close_chunk
      end
    end
  end
end
