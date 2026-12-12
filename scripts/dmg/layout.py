import os

files = [defines["app"]]
symlinks = {"Applications": "/Applications"}
icon_locations = {"AoAo.app": (145, 145), "Applications": (455, 145)}
icon = os.path.join(defines["app"], "Contents", "Resources", "AoAo.icns")
background = os.path.abspath("build/installer.png")
window_rect = ((180, 160), (600, 360))
icon_size = 112
text_size = 14
format = "UDZO"
filesystem = "HFS+"
size = "64M"
