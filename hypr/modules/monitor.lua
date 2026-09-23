hl.monitor({
  output = "DP-2",
  mode = "highrr",
  position = "0x0",
  scale = "1.0",
  bitdepth = 10,
  cm = "hdr",
  sdrbrightness = 0.5,
  sdrsaturation = 1.0,
  sdr_min_luminance = 0.0,
  sdr_max_luminance = 456,
  min_luminance = 0.0,
  max_luminance = 456,
  max_avg_luminance = 254,
  vrr = 2,
})

hl.monitor({
  output = "HDMI-A-1",
  mode = "preferred",
  position = "0x0",
  scale = "1.0",
  mirror = "DP-2",
})

-- HDMI-A-1 is the remote KVM mirror. Keep the normal numbered workspaces on
-- the actual desktop output so none are stranded on the mirror after it reconnects.
for i = 1, 10 do
  hl.workspace_rule({ workspace = tostring(i), monitor = "DP-2" })
end
