# frozen_string_literal: true

require_relative "westwood_lib/version"

require_relative "westwood_lib/ww_mix"
require_relative "westwood_lib/ww_chunk_file"
require_relative "westwood_lib/ww_w3d"
require_relative "westwood_lib/ww_w3d/ww_mesh"
require_relative "westwood_lib/ww_translatedb"

require_relative "westwood_lib/tools/ww_mix_index"

index = WestwoodLib::WWMixIndex.new(path: "/run/media/cyberarm/Storage/W3DHub/games/a-path-beyond/Game/data/")
pp index.entries.size
strings = index.entries.find { |k, v| k.include?("STRINGS.TDB") }&.last&.last
if strings
  strings.read

  File.binwrite("strings.tdb", strings.blob)

  db = WestwoodLib::WWTranslateDB.new(io: StringIO.new(strings.blob))
  pp db
  db.load
end

#
# file = WestwoodLib::WWW3D.new(io: StringIO.new(File.binread("/run/media/cyberarm/Storage/W3DHub/games/a-path-beyond/LevelEdit/Always_Props/bfence.w3d")))
# file.load
