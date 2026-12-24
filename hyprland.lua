-- EVA-NERV v4 "IREUL": crisp 2px NERV amber frames, 0px corners,
-- translucent terminals revealing the centered Episode 13 MAGI stage.
-- Zero drop shadows and zero blur for integrated-GPU & battery efficiency.
local active_border_color = "rgba(ff8c00ff)"
local inactive_border_color = "rgba(4d2200cc)"

hl.config({
  general = {
    border_size = 2,
    gaps_in = 6,
    gaps_out = 8,
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },

  decoration = {
    rounding = 0,
    dim_inactive = true,
    dim_strength = 0.06,
    blur = {
      enabled = false,
    },
    shadow = {
      enabled = false,
    },
  },
})

-- Theme-scoped terminal translucency (even TUIs that paint backgrounds show MAGI through!)
o.window({ tag = "terminal" }, { opacity = "0.85 0.78 override" })
