"""Silent MPRIS fixture for the isolated Sway test. No media is played."""
import dbus
import dbus.service
from dbus.mainloop.glib import DBusGMainLoop
from gi.repository import GLib
from pathlib import Path

DBusGMainLoop(set_as_default=True)
api = "org.mpris.MediaPlayer2"
player = api + ".Player"
props = "org.freedesktop.DBus.Properties"
bus = dbus.SessionBus()
name = dbus.service.BusName(api + ".PopTest", bus)
art = Path("assets/images/bg-sakura.jpg").resolve().as_uri()

class Mock(dbus.service.Object):
    mode = "paused"

    @dbus.service.method(props, in_signature="s", out_signature="a{sv}")
    def GetAll(self, interface):
        if interface == api:
            return dict(Identity="PopTest", CanQuit=False, CanRaise=False, HasTrackList=False,
                        SupportedUriSchemes=dbus.Array([], signature='s'),
                        SupportedMimeTypes=dbus.Array([], signature='s'))
        md = {"xesam:title": "Spectrum test", "mpris:length": dbus.Int64(240000000), "mpris:trackid": dbus.ObjectPath("/track/1"),
              "xesam:artist": dbus.Array(["Fixture"], signature="s")}
        if self.mode != "missing":
            md["mpris:artUrl"] = art
        return dict(PlaybackStatus="Paused" if self.mode == "paused" else "Playing",
                    Metadata=dbus.Dictionary(md, signature="sv"), CanControl=True, CanPlay=True,
                    CanPause=True, CanSeek=True, CanGoNext=False, CanGoPrevious=False,
                    Rate=1.0, MinimumRate=1.0, MaximumRate=1.0, Position=dbus.Int64(82000000))

    @dbus.service.method(props, in_signature="ss", out_signature="v")
    def Get(self, interface, key):
        return self.GetAll(interface)[key]

    @dbus.service.signal(props, signature="sa{sv}as")
    def PropertiesChanged(self, interface, changed, invalidated):
        pass

    @dbus.service.method(player, in_signature="ox", out_signature="")
    def SetPosition(self, track, value):
        (Path.home() / "seek").write_text(str(value))

    @dbus.service.method(player, in_signature="", out_signature="")
    def Pause(self):
        (Path.home() / "toggle").touch()

    @dbus.service.method(player, in_signature="", out_signature="")
    def PlayPause(self):
        (Path.home() / "toggle").touch()

    @dbus.service.method(player, in_signature="x", out_signature="")
    def Seek(self, value):
        (Path.home() / "seek").write_text(str(value))

    def poll(self):
        mode = (Path.home() / "mode").read_text().strip()
        if mode and mode != self.mode:
            self.mode = mode
            self.PropertiesChanged(player, self.GetAll(player), [])
        return True

fixture = Mock(bus, "/org/mpris/MediaPlayer2")
GLib.timeout_add(60, fixture.poll)
GLib.MainLoop().run()
