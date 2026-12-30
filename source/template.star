"""
Applet: Famous Golf Holes
Summary: Flyovers of famous holes
Description: Fly over 18 of the most famous golf holes in the world, drawn from real course maps.
Author: Will

Hole shapes are drawn from real map outlines: (c) OpenStreetMap contributors (ODbL),
via the Overture Maps Foundation. Yardages are from tournament or club scorecards.
"""

load("encoding/base64.star", "base64")
load("math.star", "math")
load("render.star", "render")
load("schema.star", "schema")
load("time.star", "time")

FONT = "CG-pixel-3x5-mono"
BAR = "#006747"
YELLOW = "#fce300"
WHITE = "#fff"
TEAL = "#4ec9b0"
SPARKLE = "#7fb4ff"

FRAME_MS = 100
MAX_FRAMES = 150  # Tronbyt cuts animations off at 15 seconds
MAP_X = 40  # the hole is drawn in the right-hand 24 columns
MAP_W = 24
MAP_H = 32

# id, hole, course, nickname, place, par, yards,
# image (base64 PNG), width, height, ball path in pixels, water pixels that glint,
# whole-hole map shown first
HOLES = [
#HOLES#
]

GROUPS = [
    ("rotate", "All 18 holes"),
    ("par3", "Par 3s"),
    ("long", "Par 4s and 5s"),
    ("usa", "United States"),
    ("uk", "Scotland and Northern Ireland"),
]

def in_group(h, group):
    if group == "par3":
        return h["par"] == 3
    if group == "long":
        return h["par"] > 3
    if group == "uk":
        return h["place"] in ("SCOTLAND", "N. IRELAND")
    if group == "usa":
        return h["place"] not in ("SCOTLAND", "N. IRELAND", "FRANCE", "AUSTRALIA")

    # Versions before the checkboxes saved a single hole here
    return h["id"] == group

def chosen(config):
    # A group plays its holes plus any checked ones. With all 18 as the group,
    # checking holes narrows it to just those.
    group = config.get("hole", "rotate")
    picked = [h for h in HOLES if config.bool("pick_" + h["id"], False) or (group != "rotate" and in_group(h, group))]
    return picked or HOLES

def main(config):
    count = int(config.get("count", "1"))
    pool = chosen(config)

    # Move on to the next holes every five minutes
    start = time.now().unix // 300 * count
    holes = [pool[(start + i) % len(pool)] for i in range(min(count, len(pool)))]

    frames = []
    for h in holes:
        more = hole_frames(h)
        if frames and len(frames) + len(more) > MAX_FRAMES:
            # Two long holes don't fit in one turn
            break
        frames.extend(more)
    return render.Root(
        show_full_animation = True,
        delay = FRAME_MS,
        child = render.Animation(children = frames),
    )

def at(x, y, child):
    return render.Padding(pad = (x, y, 0, 0), child = child)

def dot(x, y, color):
    # One pixel in the map window, or nothing if it is off screen
    if x < 0 or x >= MAP_W or y < 0 or y >= MAP_H:
        return None
    return at(MAP_X + x, y, render.Box(width = 1, height = 1, color = color))

def clamp(value, low, high):
    return max(low, min(high, value))

def shots(h):
    # Ball position and height for each frame, as (x, y, height, yards left)
    path = h["path"]
    legs = [math.sqrt(math.pow(path[i + 1][0] - path[i][0], 2) + math.pow(path[i + 1][1] - path[i][1], 2)) for i in range(len(path) - 1)]
    total = 0
    for leg in legs:
        total += leg

    states = [(path[0][0], path[0][1], 0, h["yards"])] * 6
    done = 0
    for i, leg in enumerate(legs):
        a, b = path[i], path[i + 1]
        flight = int(clamp(leg * 0.4, 12, 26))
        peak = clamp(leg / 7, 2, 5)
        roll = 4
        for f in range(1, flight + roll + 1):
            if f <= flight:
                t = 0.9 * f / flight
                height = peak * 4 * (f / flight) * (1 - f / flight)
            else:
                t = 0.9 + 0.1 * (f - flight) / roll
                height = 0
            left = int(h["yards"] * (1 - (done + leg * t) / total) + 0.5)
            states.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, height, left))
        done += leg
        if i < len(legs) - 1:
            states.extend([states[-1]] * 5)
    return states

def hole_frames(h):
    picture = render.Image(src = base64.decode(h["image"]))
    states = shots(h)
    frames = []

    if h["map"]:
        # Open with the whole hole, then fly down it
        whole = at(MAP_X, 0, render.Image(src = base64.decode(h["map"])))
        for i in range(14):
            frames.append(render.Stack(children = [whole, panel(h, i, None)]))

    trail = []
    for i, (x, y, height, left) in enumerate(states):
        frames.append(scene(h, picture, x, y, height, trail, len(frames), left))
        trail = (trail + [(x, y - height)])[-3:] if height > 0 else []
    x, y, _, _ = states[-1]
    for i in range(20):
        # Holed out: the ball drops after a moment
        frames.append(scene(h, picture, x, y, 0 if i < 3 else -1, [], len(frames), 0))
    return frames

def scene(h, picture, x, y, height, trail, tick, left):
    # Settle with the green in the middle of the view
    near = 1 - clamp(left / h["yards"] * 2, 0, 1) if h["par"] == 3 else 0

    # The camera follows the ball, looking a little ahead of it
    cam_x = int(clamp(x - MAP_W // 2 + 0.5, 0, h["w"] - MAP_W))
    cam_y = int(clamp(y - 22 + 6 * near + 0.5, 0, h["h"] - MAP_H))
    children = [
        render.Padding(pad = (MAP_X - cam_x, -cam_y, 0, 0), child = picture),
    ]

    # Sunlight on the water
    water = h["water"]
    for i in range(len(water)):
        if (tick // 3 + i * 5) % 12 == 0:
            children.append(dot(water[i][0] - cam_x, water[i][1] - cam_y, SPARKLE))

    if height > 0.7:
        children.append(dot(int(x) - cam_x, int(y) - cam_y, "#02100a"))
    for tx, ty in trail:
        children.append(dot(int(tx) - cam_x, int(ty) - cam_y, "#b9c9c0"))
    if height >= 0:
        children.append(dot(int(x) - cam_x, int(y - height) - cam_y, WHITE))
    children.append(panel(h, tick, left if h["par"] > 3 else None))
    return render.Stack(children = [c for c in children if c != None])

def panel(h, tick, left):
    # Course name and the hole's nickname take turns
    nickname = h["nickname"] != "" and tick // 20 % 2 == 1
    lines = (h["nickname"] if nickname else h["course"]).split("|")
    top = 7 if len(lines) > 1 else 10
    text = [at(1, top + 6 * i, render.Text(line, color = WHITE if nickname else YELLOW, font = FONT)) for i, line in enumerate(lines)]

    last = h["place"]
    if left != None and left > 0 and left < h["yards"]:
        last = "%dY LEFT" % left
    return render.Stack(children = [
        render.Box(width = MAP_X, height = MAP_H, color = "#000"),
        render.Box(width = MAP_X, height = 5, color = BAR, child = render.Text("HOLE %d" % h["hole"], color = WHITE, font = FONT)),
        at(1, 20, render.Text("PAR %d %dY" % (h["par"], h["yards"]), color = WHITE, font = FONT)),
        at(1, 26, render.Text(last, color = TEAL, font = FONT)),
    ] + text)

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Dropdown(
                id = "hole",
                name = "Holes",
                desc = "Pick a group, then check any extra holes below. To play only the holes you check, leave this on All 18 holes.",
                icon = "golfBallTee",
                default = "rotate",
                options = [schema.Option(display = name, value = value) for value, name in GROUPS],
            ),
            schema.Dropdown(
                id = "count",
                name = "Holes per turn",
                desc = "How many holes to play each time the app comes up",
                icon = "listOl",
                default = "1",
                options = [
                    schema.Option(display = "1 hole", value = "1"),
                    schema.Option(display = "2 holes, if they fit", value = "2"),
                ],
            ),
        ] + [
            schema.Toggle(
                id = "pick_" + h["id"],
                name = "%s, hole %d" % (h["title"], h["hole"]),
                desc = "Par %d, %d yards" % (h["par"], h["yards"]),
                icon = "golfBallTee",
                default = False,
            )
            for h in sorted(HOLES, key = lambda h: h["title"])
        ],
    )
