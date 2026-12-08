.pragma library

// Files are sounds/<id>-down-<n>.wav and sounds/<id>-up-<n>.wav. The osu! packs
// with one source sample carry it at three pitches (about 4.5% down, as is, up);
// keyswitch releases carry up-0 as is, then 4.5% down (up-1) and up (up-2).
var packs = [
  { id: "alpaca", name: "Alpaca", group: "switch", down: 5, up: 3 },
  { id: "bluealps", name: "Alps Blue", group: "switch", down: 5, up: 3 },
  { id: "buckling", name: "Buckling Spring", group: "switch", down: 5, up: 3 },
  { id: "mxblack", name: "Cherry MX Black", group: "switch", down: 5, up: 3 },
  { id: "mxblue", name: "Cherry MX Blue", group: "switch", down: 5, up: 3 },
  { id: "mxbrown", name: "Cherry MX Brown", group: "switch", down: 5, up: 3 },
  { id: "blackink", name: "Gateron Black Ink", group: "switch", down: 5, up: 3 },
  { id: "redink", name: "Gateron Red Ink", group: "switch", down: 5, up: 3 },
  { id: "holypanda", name: "Holy Panda", group: "switch", down: 5, up: 3 },
  { id: "boxnavy", name: "Kailh Box Navy", group: "switch", down: 5, up: 3 },
  { id: "cream", name: "NovelKeys Cream", group: "switch", down: 5, up: 3 },
  { id: "topre", name: "Topre", group: "switch", down: 5, up: 3 },
  { id: "turquoise", name: "Turquoise Tealios", group: "switch", down: 5, up: 3 },
  { id: "osu-bubble", name: "osu! Bubble", group: "osu", down: 3, up: 0 },
  { id: "osu-pop", name: "osu! Pop", group: "osu", down: 3, up: 0 },
  { id: "osu-tick", name: "osu! Tick", group: "osu", down: 3, up: 0 },
  { id: "osu-normal", name: "osu! Normal", group: "osu", down: 3, up: 0 },
  { id: "osu-soft", name: "osu! Soft", group: "osu", down: 3, up: 0 },
  { id: "osu-drum", name: "osu! Drum", group: "osu", down: 3, up: 0 },
  { id: "osu-click", name: "osu! Menu Click", group: "osu", down: 3, up: 0 },
  { id: "osu-typing", name: "osu! Typing", group: "osu", down: 4, up: 0 }
]

function find(id) {
  for (var i = 0; i < packs.length; i++) if (packs[i].id === id) return packs[i]
  return packs[5]
}

function inGroup(group) {
  return packs.filter(function(p) { return p.group === group })
}

// Voice file names for one direction. A pack with few samples repeats the whole
// set up to at least four voices, so a fast second hit doesn't cut off the tail
// of the first. Whole sets keep voice n and n+1 or n+2 on different samples.
function voices(id, direction) {
  var pack = find(id)
  var count = pack[direction]
  var files = []
  if (!count) return files
  for (var i = 0; i < count * Math.ceil(4 / count); i++) files.push(pack.id + "-" + direction + "-" + (i % count) + ".wav")
  return files
}
