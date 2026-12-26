"""A local file drag source for the isolated Sway test."""
import gi
from pathlib import Path
gi.require_version("Gtk", "3.0")
from gi.repository import Gtk, Gdk
win = Gtk.Window(title="DragFixture")
win.set_default_size(120,100)
win.set_decorated(False)
box = Gtk.EventBox()
win.add(box)
box.connect("drag-begin",lambda *a:print("drag begin",flush=True))
box.connect("drag-end",lambda *a:print("drag end",flush=True))
box.drag_source_set(Gdk.ModifierType.BUTTON1_MASK, [], Gdk.DragAction.COPY)
box.drag_source_add_uri_targets()
def transfer(widget, context, data, info, time):
    print("sending",flush=True)
    data.set_uris([Path("assets/images/bg-sakura.jpg").resolve().as_uri()])
box.connect("drag-data-get", transfer)
win.show_all()
Gtk.main()
