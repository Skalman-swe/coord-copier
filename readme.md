# Coord Copier

Coord Copier is a standalone in-game developer tool for FiveM
that allows you to read, visualize, and copy coordinates directly in-game

Built for mapping, targets, and all types of server development.


---

##  Features

- Clear circular target marker ("orb") using raycasting
- Stable hit detection on props, walls, benches, chairs, and more
* Copy coordinates in multiple formats
* Custom NUI menu with live coordinates, format previews, and ox_target box creation
* Toggle via command or keybind  (change in client.lua at bottom)


---

##  Requirements

- [ox_lib](https://github.com/overextended/ox_lib)
- [ox_target](https://github.com/overextended/ox_target)

---

## Installation

1. Place the script in:
   resources/coord_copier


2. Add to your `server.cfg`:
   
   ensure coord_copier


3. Start your server or run:
   
   ensure coord_copier


**Done!**
## How to use

### Open/Close
- Command: /cord

- Keybind: F6 (standard) Change in your keymappings.


---

## 🧭 Basic Functionality

* The target marker follows a camera raycast
* Works on props, objects, walls, and terrain
* Right-click (**RMB**) opens the NUI menu; press **ESC** to close it or choose **Stop tracking** to turn off the viewer
* Coordinates update in real time

---

## 📋 copy Coordinate Formats

You can copy coordinates directly to your clipboard in the following formats:

### • vec3
```lua
vec3(x, y, z)

• vec4

vec4(x, y, z, h)

• table

{ x = x, y = y, z = z, h = h }

• json

{ "x": x, "y": y, "z": z, "h": h }

• raw

x, y, z, h

All formats are copied fully formatted and ready to use.

