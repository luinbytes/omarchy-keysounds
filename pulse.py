#!/usr/bin/env python3
"""Anonymous key pulses for lu.keysounds.

Prints "d" when any keyboard key goes down and "u" when one comes up. Which
key it was is never printed, stored or sent anywhere: the event code is used
only to tell a keyboard key from a mouse or gamepad button, then dropped.
"""
import ctypes, fcntl, os, select, struct, sys

DIR = "/dev/input"
EVENT = struct.Struct("llHHi")  # struct input_event: timeval, type, code, value
EV_KEY = 1
BUTTONS = range(0x100, 0x160)  # mouse, joystick, gamepad, stylus
EVIOCGBIT_0 = 0x80044520  # which event types the device has (4 bytes)
IN_ATTRIB, IN_CREATE = 0x4, 0x100

libc = ctypes.CDLL(None, use_errno=True)
libc.prctl(1, 15)  # PR_SET_PDEATHSIG, SIGTERM: go when the shell goes

devices = {}  # fd -> name
denied = False


def say(word):
    try:
        os.write(1, word + b"\n")
    except OSError:
        sys.exit(0)


def scan():
    """Open every device with keys that isn't open yet."""
    global denied
    opened = set(devices.values())
    blocked = False
    for name in os.listdir(DIR):
        if not name.startswith("event") or name in opened:
            continue
        try:
            fd = os.open(os.path.join(DIR, name), os.O_RDONLY | os.O_NONBLOCK)
        except PermissionError:
            blocked = True
            continue
        except OSError:
            continue
        try:
            types = fcntl.ioctl(fd, EVIOCGBIT_0, bytes(4))
        except OSError:
            types = bytes(4)
        if types[0] >> EV_KEY & 1:
            devices[fd] = name
            poller.register(fd, select.POLLIN)
        else:
            os.close(fd)
    if (blocked and not devices) != denied:
        denied = not denied
        say(b"denied" if denied else b"ok")


def drop(fd):
    poller.unregister(fd)
    os.close(fd)
    del devices[fd]


poller = select.poll()
watch = libc.inotify_init1(os.O_NONBLOCK)
# IN_ATTRIB too: udev grants access a moment after the node appears.
libc.inotify_add_watch(watch, DIR.encode(), IN_CREATE | IN_ATTRIB)
poller.register(watch, select.POLLIN)
scan()

while True:
    for fd, flags in poller.poll():
        if fd == watch:
            os.read(watch, 4096)
            scan()
            continue
        try:
            data = os.read(fd, EVENT.size * 64)
        except BlockingIOError:
            continue
        except OSError:  # unplugged
            drop(fd)
            continue
        for _, _, kind, code, value in EVENT.iter_unpack(data[: len(data) // EVENT.size * EVENT.size]):
            if kind == EV_KEY and value < 2 and code not in BUTTONS:  # 2 is auto-repeat
                say(b"d" if value else b"u")
