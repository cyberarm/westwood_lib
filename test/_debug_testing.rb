require_relative "../lib/westwood_lib"

# index = WestwoodLib::WWMixIndex.new(path: "/run/media/cyberarm/Mega Storage/SteamLibrary/steamapps/common/Command & Conquer Renegade/Data")
# # index = WestwoodLib::WWMixIndex.new(path: "/run/media/cyberarm/Storage/W3DHub/games/a-path-beyond/Game/data/")
# pp index.entries.size
# strings = index.entries.find { |k, v| k.include?("STRINGS.TDB") }&.last&.last
# if strings
#   strings.read
#   pp strings.blob.length
#
#   # File.binwrite("strings.tdb", strings.blob)
#
#   db = WestwoodLib::WWTranslateDB.new(io: StringIO.new(strings.blob))
#   pp db
#   db.load
# end


# file = WestwoodLib::WWW3D.new(io: StringIO.new(File.binread("/run/media/cyberarm/Storage/W3DHub/games/a-path-beyond/LevelEdit/Always_Props/bfence.w3d")))
# file.load

index = WestwoodLib::WWMixIndex.new(path: "/run/media/cyberarm/Mega Storage/SteamLibrary/steamapps/common/Command & Conquer Renegade/Data")
entry = index.entries.find { |k, v| k.include?("MP_WALLS.W3D") }&.last&.last
pp entry
entry.read
file = WestwoodLib::WWW3D.new(io: StringIO.new(entry.blob))
file.load
puts file.pivots.map(&:name)

puts file.pivots.count

file.pivots.select(&:is_proxy).each do |proxy|
  proxy_w3ds = index.select_proxy(proxy.name)
  if proxy_w3ds
    pp proxy_w3ds if proxy_w3ds.size > 1
  else
    puts format("\nFAILED TO FIND: %s.W3D, for proxy: %s\n\n", proxy.name.upcase.split("~").first, proxy.name)
  end
end
