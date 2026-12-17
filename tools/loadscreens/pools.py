# Which wallpaper (number on the contact sheets) goes to which map pool; at most 16 per pool (LoadingScreenVariation.dbc).
DROP = {18, 47, 56}   # near-copies of 5, 44 and 45
POOLS = {
    0:   [6, 7, 11, 15, 16, 19, 20, 30, 34, 45, 51, 46, 55, 59, 39, 31],     # Eastern Kingdoms: farmland, coast, moors, ruins
    1:   [8, 58, 13, 29, 49, 1, 44, 5, 54, 17, 52, 37, 22, 33, 27, 24],      # Kalimdor: desert, canyon, jungle, coast
    530: [10, 63, 3, 50, 61, 4, 25, 53, 9, 28, 40, 1, 32, 43, 62, 23],      # Outland: fire, floating isles, crystals
    571: [2, 14, 35, 60, 41, 42, 12, 40, 57, 23, 26, 48, 21, 36, 39, 43],   # Northrend: snow, ice, night, north
    None: [21, 36, 38, 43, 53, 63, 42, 4, 9, 40, 24, 31, 33, 26, 59, 52],   # every other map (dungeons, raids, custom)
}
