"""Check the Finder layout in the actual read-only disk image."""
import sys
from ds_store import DSStore

with DSStore.open(sys.argv[1], "r") as store:
    view = store["."]["icvp"]
    assert view["backgroundType"] == 2 and view["backgroundImageAlias"]
    assert view["iconSize"] == 112
    assert store["AoAo.app"]["Iloc"] == (145, 145)
    assert store["Applications"]["Iloc"] == (455, 145)
    assert "{600, 360}" in store["."]["bwsp"]["WindowBounds"]
