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
# whole-hole map shown first on longer holes ("" if none)
HOLES = [
    {
        "id": "sawgrass17",
        "title": "TPC Sawgrass",
        "hole": 17,
        "course": "TPC|SAWGRASS",
        "nickname": "ISLAND|GREEN",
        "place": "FLORIDA",
        "par": 3,
        "yards": 141,
        "w": 24,
        "h": 32,
        "path": [[12.0, 28.0], [12.0, 6]],
        "water": [[22, 24], [21, 23], [15, 6], [10, 17], [16, 24], [20, 23], [15, 18], [11, 23], [7, 9], [7, 17], [22, 4], [19, 22], [23, 11], [22, 20], [10, 25], [11, 17], [14, 25], [16, 11], [20, 1], [13, 14], [10, 2], [19, 2], [17, 22], [14, 7], [10, 13], [16, 6], [10, 10], [9, 19], [12, 19], [8, 7]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAGFBMVEX////Y/9Cl8HAvnkQcb+DoIioKNRIFIAkFDt1HAAAAu0lEQVR42lWPzY3CUAyEPw/kuIpz4B5RAbuVhCaojxYoIBIVRFQA5ozI24PzA748fW/Go7GdmGeQwAEcYxREPw5D8APC+L3CQIAoUHPhRirY/c14mxQi85RPO4Mvf1sA9rOteS4dRJQPyDpsEtJWWhDUH7aSSjbgK+B1XsFYFSvVe4F1Y7Jd12i+63Qz+HSm9i0KnDPQooNoohP9n4HEo+HVE8UJQewqwAKEE8euouTZbnXVAbigEI4bxD97ATjcvq5tKgAAAABJRU5ErkJggg==",
        "map": "",
    },
    {
        "id": "pebble7",
        "title": "Pebble Beach",
        "hole": 7,
        "course": "PEBBLE|BEACH",
        "nickname": "",
        "place": "CALIFORNIA",
        "par": 3,
        "yards": 106,
        "w": 24,
        "h": 32,
        "path": [[12.0, 28.0], [12.0, 6]],
        "water": [[1, 1], [13, 31], [16, 9], [19, 10], [20, 13], [22, 12], [22, 18], [21, 5], [19, 30], [17, 22], [16, 20], [0, 0], [21, 28], [20, 26], [17, 7], [21, 24], [19, 29], [20, 19], [22, 10], [16, 14], [20, 24]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAALVBMVEX/////6K3Y/9Cl8HB9fX0cb+AjaS/oIipuX0tfWjxXSjoXWSsPRx0KNRIFIAlY3zB2AAABEklEQVR42j3QMUtbcRiF8V/eexOM6XDTbrrkE4hIHdrJpVuhFySu6gcQHDMqOLiZVQqSXSjZs3TqJvgFhCB0vv8lKtZ4OyQ6PpzDw+E0+jQ3etNYH5Njo7XpPkPItls/mtu7ENlWtl9/TqaI8rWUxl/1EH/7KvGyc4c4rKvkGIgq8W34xS2iArMxBGgPywU8DUxm5b8FnDgt+A2x0h6KzgTkx5coUrwJHuuGDuTtOkGCuEjoKiAS1MsEumm5jYF9S3gaOHksFrXsfuUs/360E3+QnyPVPkHcPI+0H94FzxrTve4mIhvxSpUh1rQYrb7V+qWDByXy5l45gY/IzTpcF/Mri+O7hZ+9ORqT1odi/usG/AeaYE92st3nVQAAAABJRU5ErkJggg==",
        "map": "",
    },
    {
        "id": "standrews17",
        "title": "St Andrews Old Course",
        "hole": 17,
        "course": "ST ANDREWS|OLD COURSE",
        "nickname": "ROAD HOLE",
        "place": "SCOTLAND",
        "par": 4,
        "yards": 495,
        "w": 30,
        "h": 86,
        "path": [[16.2, 82.0], [13.0, 42.4], [16.0, 8]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAAB4AAABWBAMAAAAqFTuQAAAAKlBMVEX////Y/9D/6K2l8HAvnkR9fX0jaS+aWkgnRhoKNRLoIioFIAkEJAwEGAok/WeQAAACyklEQVR42lXUsYtcVRQG8N+evNl9aWTLFLJcHihWsn/CFiGkHAIp7KYIi1hIymARHmKxNsHOYDWk0EBSDFZBQUZEUIhgKQrDZQQtN4XI25nhxuK+TbC7557vHr7zfeeevevgvWenHecE8HTW4fzw4koHys/PT5TD+GfMnw8DEa/w/u3BtRHfDt8/P2HMT6YvX/wIcsB0EocXQ1akwETCyTyvcwldrXD8tkREQHa4txpKMkQiJfYOo8+ZyMimlOWjdJRjyrSSaokUBSXBbpD7eOvdP8mfkcz6JPLkw+86d1nLtKEsrUwo2qGI4LqLTx2wm4U40q0cfF676UXtaK2QbIWEVGrrx0LWyVsc5SWRWFVhsiuGWI8CTnlz8osYXyrkvj0L9Qx+K+LlqOqis0whUAVbaftB7LFSkogdSqNbJeuslPTT+9c+jvNVrANbuU+Ph+aKYmWB5Zo+3iC51M+jCOPFUzM0hVwJ39h57T9i/r946dL/BJN2U+MnX6/Tll1tquGirDG9ubnELwqWeU7VCyZR6zUZscCGO1EC28LOjLivSdgyvfk7ZfNRk7Fg+U7i0dkw8jtoEzb6Mf5AmbM/tHXe5JroZ1FgUi2YtSJR8q1l4MZD12JNpNLCN1T/JlE1ykNby5U6EZf6TG3mtb54UQGbL9DTHH/7SsHToW8jM0lOVLjxO2Am7/ej3slfdzIbpan0G7G07Puz5rU/Zs4q/kIaqo/3msT2IPJJcJQf7jd/jODM5mE7i8XY1Jzsfgn4isbp6b7oAq4Sik4e64cyoE0jvxKWQbmcj0W5V2+F6Lq0RV82rEIiVgusKV1MM65vH38i6UNMyirTPdkN93olh7tKxrMzSqQoP9y+vVvyoHRCiWPZrVSXVd0nAX/bjMS6o6QIWUuEkBdWThIli19TwANzImliZYv4bvdlFZrEVTHfl9V9A2U2Kyn5DyOCJJxTTtHLAAAAAElFTkSuQmCC",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAKlBMVEX/////6K2l8HAvnkSaWkhuX0tXSjonRhocb+AKNRLoIioFIAkEJAwEGApuTdBlAAABGElEQVR42iXOMUrDABTH4V/+Tau9QCcJj9RFp+IJil6gSx1FB3GTHMHJOZuIS3B0EA8gXqDg4iIO4ZFBHOtkSdtXh17g40tO5tB7bGbdCdE5msN6MDrcfz5okst3gKfN73xGcjlcvrD5/ACWGk6ncNEB6KZrupNBuwJAC/wUGxGAzsi0DN4U4amcve4PCrnJLVMuWmHIoI6FehSQAi5iDIGI8DCuKCThDqQUBiJ3qxwgkF8brf0BCtnE4abql3iTvoLTAzCEMFIHHBGZc25QGwI/ZlVAHghTDSWEEA0AJYAsaKHviK1DlY5hu7bbbUfK4bukCqchuYfOunroQzQybGMt7iET5vG1uxOZQLUbSLkAyZzqrsCJ+AclOXSbOQn4vwAAAABJRU5ErkJggg==",
    },
    {
        "id": "cypress16",
        "title": "Cypress Point",
        "hole": 16,
        "course": "CYPRESS|POINT",
        "nickname": "",
        "place": "CALIFORNIA",
        "par": 3,
        "yards": 233,
        "w": 26,
        "h": 46,
        "path": [[13.0, 42.0], [13.0, 8]],
        "water": [[18, 42], [21, 38], [24, 16], [25, 42], [19, 22], [13, 35], [23, 20], [7, 31], [25, 28], [6, 4], [15, 30], [21, 40], [25, 20], [2, 0], [9, 32], [9, 30], [13, 36], [18, 22], [19, 31], [23, 32], [20, 28], [24, 20], [19, 33], [23, 27], [22, 19], [20, 25], [14, 35], [16, 21], [5, 5], [15, 34], [12, 29], [8, 36], [16, 20], [25, 30], [17, 25], [16, 37], [15, 38], [23, 21]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAAAuBAMAAADEjxRGAAAAJFBMVEX/////6K3Y/9Cl8HAvnkQcb+DoIipuX0tXSjoPRx0KNRIFIAnp+8oWAAABbklEQVR42k3QsW7TUBTG8f+51xEsrc8tZaXGjB3q0oUFdeoeBq88A2PZOnblCTqwtQO8ABIPQEpRh2wmGyqi+DpLIqL4dHCCM/70nfNJ50jJYEg64dmP+wl+n3bxKILFMTgABZKs6FTJ/BTz0/yFA5jA/B0F5gCLj18xg25S+PfrFkHFAQcC38/x0dxR5mmhPVMKknzPRY9v+XP7Wlw99To7gw83IaZ+vv98Z/f325OR1nNxXF3UH0dyHSLUDhZXsE0drAkOgHNSolrd6TORresq+BygHAtjuOuytLuqdQCDpelfAJ8D3mT2c30DqLX812IX7cUnjRuiebJSOYQ3xzEDSJCnJenXsARIBiqBEXUFkAz5pg1U3Z4sFVsBpxNpwgo4MButQEJj6wScWKCXBeuVULORKbKhiGW9wtHmZG2HO73ANUXfIjDNy3zdwsvCnx72n/DHpADIJRqxptq6AZwAvOfAZYBcds9TviD6AMMqfVCOQJhiAAAAAElFTkSuQmCC",
        "map": "",
    },
    {
        "id": "troon8",
        "title": "Royal Troon",
        "hole": 8,
        "course": "ROYAL|TROON",
        "nickname": "POSTAGE|STAMP",
        "place": "SCOTLAND",
        "par": 3,
        "yards": 123,
        "w": 24,
        "h": 32,
        "path": [[12.0, 28.0], [12.0, 7]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAJFBMVEX////Y/9D/6K2l8HAvnkRfWjwjaS8XWSsKNRLoIioFIAkEGAqExhR6AAAA4UlEQVR42iXPsY0TARAF0Od/K9BlHDmr0VbgElwSdRCRk1EHAQkVXL6MtgGcniWPCa6AF7zTN2uTebo/rplBjfuZcJTG60lS04q6nzvTkR+/quOcTbld//w0rzL24naTeqQ50L+nLZj6dH7hy0TRD44cn6NZ8jK1TiLKRaa302LqXWZ/SnS4MO4ZmWwgYbbZCZNiZzFIFzaXS5Fq9PahmqXJrLtWsjEa1Z3m7Tu0yggRyRHm+esY60ywqoqOUE2vaoSOLtq2YDhGpsMmb8NYl6y7+ej9MKKox18dvVL63+PqPycScMLfF0eDAAAAAElFTkSuQmCC",
        "map": "",
    },
    {
        "id": "oakmont3",
        "title": "Oakmont",
        "hole": 3,
        "course": "OAKMONT",
        "nickname": "CHURCH|PEWS",
        "place": "PENN.",
        "par": 4,
        "yards": 462,
        "w": 27,
        "h": 129,
        "path": [[13.0, 125.0], [13.5, 59.2], [13.0, 8]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABsAAACBBAMAAADDB9xDAAAAIVBMVEX/////6K3Y/9Cl8HAvnkQjaS8XWSsKNRLoIioFIAkEGAobzC/VAAADmUlEQVR42k2VvasdVRTFf7PmvCFYyDzSJA8cN1PYWHjNJY2FVQrLkEbR5mLg/Qu2DwT/AQvlovKIZZoUFpaCTZoLF0X8QIbtKCSFMVP5cfXusTgz92aKYc7H3uestddeU7wH5grMxeKRACegN6KoEyLsE+BW24EI+BnAAhBqMAB3GKQABzCDWoEb7G/jblsE+FcA4CPKXzwAKOZhOc3KmKdaRpKjHUBSZyWCqAAIfESCcOC1S/gFxbSZHQKhqFYAlQUkwjydgq2cwyHga2NEwtf3FlBxYQUJjAC2F5WgfGcYbr4aj9HJhy/qqnqIxmBvu8yGZTxeGSjwzEa10ohooAX4Bg9EDx3AgpiomxAhFIZeyEyIWigDPFEEKAfmww0ZZgA33OmQ425Ag2iHI0AFXcbrgMKMel4tA3qRZvqhjyM5QRv5KtPTIbb648heYBqJY/VcDPNyuBBqAVhfQpggAtiDYS7CBbACHGUeoLpwMwRZZdbjIJBDvmJvYvfxemKOxhMs95OSrEew2QLs1uYN5fL58uzLa6Qv+Hox7IVtNkCseNcg4Uu2sK/OAyHYbAC23OvDEp8vybn+Djyx31ACi/UKkSgXbIFddVmtULHPsS+9zUqWdkvYAj9dXiE8sZm0Xr11uaL87cbZ2eNr8OSNT8s7vxenwN0tnDzkA7+eysVMc+VQnALvPwBuNq6/0hL2DtC4OeXTR48e3/kBeI66flLcgn0JsDTnenEKLJle/6Ql7HPFAkgbuPJy5k5BWsK3uYBtJ9Lm0J6d9aQJEJj3HFflBOh8xWqSDiCq80lYLqGpnoQ1EUcVgee+9zzq5XpGdREWHBoF07OpFh4RlkR/yIWriTgmRz7dWVgrS7PCLRxck+hwx0BIi4kMN6SgBG6Hgp4UBMt9CQH2vWQYJQ5Gx8EIhcNCuGHQzmzI5dBhGW8QtBgebpNldTMHksJCKN9fEeYEkS1Y4BgY9JRTd4s+QxGtQSjMYETqXNCAQ4EaCLU9Du0C9Yjw2V8UNJnswAYEriZD+rXOHerQZvo1mUZH+CtT34eBTEU9aK5peEAtI/j3PhglkFxzvXKWaLATDBaMQ8L8sFjUwpEfFCNkDcSsPYXnH8okapmDtTAAKZuMwwIYssncnvbWmlHYlNmwrIxxYCg+msphVxnqP7P/cB+HegrMccM4HDxWDHUxot0lu7UIqxlqEnTisxqghvLHu0/H1797k+EMxv/+BxoIiYI99bVNAAAAAElFTkSuQmCC",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAHlBMVEX/////6K2l8HAvnkQcb+AKNRIEJAzoIioFIAkEGAqytKEzAAAA9UlEQVR42i3QMW4TQRQA0Df/O1IqvFYkKiIiOoqVNvgCKXIWzsORXNFZGokLUNJ5XCL8MzQpX/va9zlktYenZbYg08ai2Rkcz88PGPE5Zf27MO3zY5l/3n5+vb/et6hMm9rPRYWq7DHaFYHSPkEPYHda1Ns7EuN3OEoep/nhS2RXnGh332KF01NDi450wxBqUzAXkbobtCEq2ewmRJb8AeaM1VavL4lDi751yTNzxtY3q8c+tRZdZr/DxQzOq7K1wxTo2I/ZWhxlprwubYw4W6vUMsYyd1m/srJZOESx4jIQSb/91RbsWHUW71V4MZm70nnFWNp/t25i1SPSEYMAAAAASUVORK5CYII=",
    },
    {
        "id": "carnoustie18",
        "title": "Carnoustie",
        "hole": 18,
        "course": "CARNOUSTIE",
        "nickname": "HOME",
        "place": "SCOTLAND",
        "par": 4,
        "yards": 499,
        "w": 29,
        "h": 85,
        "path": [[13.0, 81.0], [15.8, 43.2], [13.0, 8]],
        "water": [[22, 49], [19, 70], [13, 53], [21, 40], [26, 58], [4, 30], [7, 17], [11, 83], [5, 23], [16, 14], [6, 37], [22, 50]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAAB0AAABVBAMAAABHtvI9AAAALVBMVEX////Y/9D/6K2l8HAvnkR9fX0cb+CaWkhfWjwjaS8XWSsKNRLoIioFIAkEGApYs9jcAAAC30lEQVR42j2Tv4tcVRTHP/e7b3eYBOQtFkECz+MDK5sl/hnB5CEsKWwGmxQWvjbddpJuCCwSbIJdWIhjsWyh/0JwSCGkcDiM2AjJvBS6mR32XIs7Y3k5997v93x/pK8mCvj8eg7cuXosFAAgeHdARSjES2hwP0IQxC0QDvRCQP+YcJSHQYSA1RQpPsm1AJGvHxHwxyES0ZDoaUMMKDDI8CSsMacCZ83e21sOQAXIErixmXJVAeGBjf329w/iHxWuh+o3p/dCSBKjKePbF70pqCLQ+knbnXaugAq0Pj/W8+PCVBB06++OsUbEIGEzmzJl4U2AguU+PQJz40gIHDAcx0WzxiCWJgMqOZ2PoHEc/lcTb8FAMAMhAi0NiVFLELgIR0EsylIRgARF0uLJdgSQVwOIHwWwlkEOlFJBDGc1GMoZds/zK5QSbcAIqHmLYLMoF1KCuaATwfohbU0gcoH/jMVejWkHf9l//CYlBEez7YZQo8v3325st3Og8dPp4NaD2DNRXT7kYNYBTfogv0MwPikZOjv7+U5dPX1py03zGjbH+miBfsOjL4IHoDerFb6F+2uGGBgwg6K/cg4+nXoxCQQDLuD0hXMXJbYRX38jw1TXOceW7RxXqreis/9TBtmrrRO0wEz+xSHcBcave0D8CTDq6S/m0AkDRmfjR+t7gFVyaOmes38f8PQLK1KNXnQr+PVvQQ0QX2bYy0glJGoMAqpwCAjPAJNipe0c3VrrhgbYDOWczUtEDhAkUtGC+orCr0zT+aTUOAMGN7uDZzIr3zrpXLuaE+jDmzRCjsCwCDqP0h8cxMUKEO3O+oArhLcgQ5v7ac6JYFETv38ds4EjQ2pIhy2xeQCcuEKGFjC7Lvy1cALUwREyNSB0IwDnPZojiH9Lq3BBRAvsg2mCsiC48QOwCJ5pS3fWJ7ADxACw2V/CsNXTpNmsAZZQkXE2+zgQTFQD0NHmXZ8HcTZhUTr+H0agQmDH+ea0AAAAAElFTkSuQmCC",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAIVBMVEX/////6K3ZwIovnkQcb+BuX0tXSjoKNRLoIioFIAkEGArj0qOlAAABCklEQVR42gXBQYoTQRQA0Fe/O+40FXWbpshWkMDgfk7gGbyYIC6FQY/gBSLNZG0o4gVqXLgwdrXvpS9aBv++nkLLDYzuR7ltT8P+VxFDrGtO/jT5+X2O1PC9LVoVdvD59DEiRi3z6vW7WxfRsrY39OGhT2NGPT7rjo8ltDUjbFxj3SZnvetvfkRKwCE2S6xYfFKn6S4SPih6VaI1a5v/Ph6iGjNpMNwuXEeWOThSarSmTNbzrIqcI2oSSojW+sVx917tYrtVbO5+hhBPT66l81aPyFs9HGZMIVFdBtQRun2p0QUcfEOUcU2/y8VQTeqYvJjjhkrQdMcCYX3JWYWxrR0xVUTeVZbpWoT/iIhueo9581gAAAAASUVORK5CYII=",
    },
    {
        "id": "scottsdale16",
        "title": "TPC Scottsdale",
        "hole": 16,
        "course": "TPC|SCOTTSDALE",
        "nickname": "THE|COLISEUM",
        "place": "ARIZONA",
        "par": 3,
        "yards": 163,
        "w": 26,
        "h": 37,
        "path": [[13.0, 33.0], [13.0, 8]],
        "water": [[1, 35], [0, 36]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAAAlCAMAAABruAmEAAAAOVBMVEX////Y/9Cl8HD/6K3JzNbywU5fqOiKj6B9fX0vnkTgVk9aYHIcb+AjaS8PRx3oIioKNRIFIAkEGAqZckdcAAABiklEQVR42l3T27LbMAgFUCfmIkPqgv//Y7tBUnpav2Qmy2wQSo57PpFC5GRO936OJUrETErO5P9Qqsj6htz5ByXe1p1jrP1WNoUoWlzX1eYu/WURJvAseU9UlkURbBag9/v4XaaC9ARFhBNFNJ1FplwFR4JMDHSCZiSjc4wDkmISM3GRbUIgJ+jcpII8EBKVvarO87pmM9BYRAyq8efZjLIJ5oJe8ZcEISNRlaiyKo6WSHW0Hk8HMvOmOmaYIu/p4c0tfj7qm8KN6yOzIbGCHM8kMVrvl2awYIqnFpWi3G+vohAfsyrTiWfFiiQFJaoyiP8bg0d2IEhlJmGTNb0w8va5JFezusNUa/p8PoFfyjcse6dolUUf57moF54+pz5VdYOoVr2pGvgkmNoMvEGJROMnm5At1uO9Xj1gmi5CL9GSXL3wg+3AXyDxXm/3Qvlw+ZI7barhB/F3wl5vFtWgY5A968g3bnmNEU1iPUaRkKzAJmJa1H+p7x1XnlRgNt2Ee4214YF7QE0+fwCXMS5uITf8/wAAAABJRU5ErkJggg==",
        "map": "",
    },
    {
        "id": "portrush16",
        "title": "Royal Portrush",
        "hole": 16,
        "course": "ROYAL|PORTRUSH",
        "nickname": "CALAMITY|CORNER",
        "place": "N. IRELAND",
        "par": 3,
        "yards": 236,
        "w": 26,
        "h": 47,
        "path": [[13.0, 43.0], [13.0, 8]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAAAvBAMAAAAP08fjAAAAJ1BMVEX////Y/9D/6K2l8HAvnkR9fX0jaS8XWSsKNRLoIiobKhAGDAQFIAmhOYAlAAABaklEQVR42lXQsWpUQRjF8d/M/TAGm7ulIBJDKklnYbPFEPYBtBAsfAgfwkI7H8HeIjZ2GkfY0vURwgYsbGSTRhMY91rczaoDUxz+33znnEkvi8riQVGjRalY7JRKi/SE7vfOIWXexMNm0R1i3uTuSDz7yezuqSPdLNqp9vH9jdi7kAt8+vHUWj/JWonGGxLdgW/txK98/96ETEMXIEPhUU7XKtJtIyug2euRq39OLkHZvJDnjapIkFsJXmwm05cP4OisR7evLHE2uTn61WA0kAnjRQ7TFtFGFU3Vtqwoxh7oDixhsnvdqJRtTjO1KsvzUdXAvGxYa6K0k2H7E636r7utA7GW+90x2ei9aSu2oeXQaAyrDStYs1qd5/i73zCyV2IJebWaVl5P15ssx2XmqjpdVBnHb5/vRDG0r7k3nLtlWgfkxPCuXY1786ynoKREt58uL9PjO5ble0oR0+H4AlHTRJ76nPpKU/gDpNx76Pt+X0MAAAAASUVORK5CYII=",
        "map": "",
    },
    {
        "id": "harbour18",
        "title": "Harbour Town",
        "hole": 18,
        "course": "HARBOUR|TOWN",
        "nickname": "",
        "place": "S.CAROLINA",
        "par": 4,
        "yards": 478,
        "w": 31,
        "h": 85,
        "path": [[13.0, 81.0], [17.2, 37.6], [13.0, 8]],
        "water": [[18, 61], [3, 35], [5, 82], [3, 1], [6, 9], [8, 50], [8, 33], [16, 58], [11, 20], [6, 29], [2, 52], [3, 77], [6, 64], [13, 25], [10, 70], [0, 8], [15, 53], [11, 13], [16, 62], [0, 33], [4, 78], [14, 61], [16, 47], [17, 67], [8, 66], [8, 70], [7, 37], [3, 50], [12, 58], [0, 29], [11, 84], [7, 78], [10, 61], [3, 39], [3, 79], [10, 22], [14, 53], [15, 66], [4, 2], [10, 26]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAAB8AAABVBAMAAABDQyIAAAAALVBMVEX////Y/9D/6K2l8HAvnkR9fX0cb+CaWkjoIipfWjwXWSsPRx0KNRIFIAkEGApFjmNoAAACR0lEQVR42l2UvW4TQRSFv5k4XgdH7DVNKCl4ABAvQENHYYmSxpURomBTBQkJRqLBFZsuCY3pEBTxI+QReALklgbfRQh21yJDsX+z3ma0Z8899+fcWTMHmAuZl49R8vKdBYhQjckoMAwAPJKpAHgdADDZYBTQXAYAZmO8F50eSfrCViExZGYoHLD3ANi79/jmXcCMuG8BzF+5ApmIInUIODK/xmMBONhT8CBUdQCSG6+3Fjy3ACWna7zhJ2gVsry+xsUItSjlGJcrW74ntcb5cnYH3jB6bWvRLyNccXB+Kk0W/gAshk8aRrkkFyilAbgBpEALAApRB3yqzxbw9dlmyQFO+NUyZpVITxTVHUBk0wEC8uPDJGmBFBTjO8YIoDD0soD2GSnSAvOkZlSVDmc54I5OfA3MXlW8zSS1AMO8DpyAdUDiumqtA7LmbQ121M0iQkisq/oAMJyDzek/tp4ugN+SOtv/Xoh1AIsGqG1Y+rTqoNEoL84cYHy7Y5SfHXg4btsvR2Ag1dBKT7tSQAGYaRH44jA5pGFhvmc2QLL/zHaMJUBgZeVU3AvJQQcdowRSdttf9fbjzJltyHCKZxky3kY7O1bQB26/d0xDQCn6DANmPwCGMSTMwhCDR8PS/e59gWDpAGS3sIxJFgKPcjZ+V6MIpv4VklBjyyECD203q8u03+2hRNoZ9XTKpQHTMKIpoIhvAA9jk6NwNahHMV55kkWr4TEmLjQ69r/rf9DKe9XUxW3a8coIUXCzL4iBf9frtrClKrDm2380icOJdwS9EAAAAABJRU5ErkJggg==",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAGFBMVEX/////6K0vnkQcb+DoIioKNRIFIAkEGAp5xi3JAAAA10lEQVR42k2PsW3EQAwEh9QFjnxU6sSnDh5wAzK+cZXwFQhSAW/x4ciAJTq408PMFlzOLuUDQIeyT1yVOgLpUcUl6NKYuzeA9P1jg780W8EDaWKyHvMEwHp3LKxutAJTuzEjOHM2EPkXSpwCwttGPeKRG+BOiLE9bYH3rShIWEOv3EIqbQRDHFFIE0AYrjACyBpkrXCJENBu/D37iH5uAN0FZ1Z6gN2OrxmFCcCB9ikKNnsiAIrko5PEDijZj3fRqFxnWYtKAvaFV4ZQZwQObhRRcwAWFP4Aym5Ijt+Ffz4AAAAASUVORK5CYII=",
    },
    {
        "id": "kiawah17",
        "title": "Kiawah Ocean Course",
        "hole": 17,
        "course": "KIAWAH|OCEAN",
        "nickname": "",
        "place": "S.CAROLINA",
        "par": 3,
        "yards": 223,
        "w": 26,
        "h": 47,
        "path": [[13.0, 43.0], [13.0, 8]],
        "water": [[12, 25], [9, 33], [5, 31], [10, 26], [7, 29], [3, 38], [9, 25], [8, 29], [15, 15], [12, 16], [9, 28], [15, 12], [17, 7], [14, 10], [9, 29], [5, 37], [8, 36], [8, 23], [13, 18], [10, 31], [2, 35], [12, 34], [13, 11]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAAAvBAMAAAAP08fjAAAAJ1BMVEX/////6K3ZwIrY/9Cl8HAvnkQcb+BfWjwjaS8XWSsKNRLoIioFIAlywWuwAAABTUlEQVR42k3QsWpUYRAF4G+HH8VGVysLWYbrC0TsZREfImUKwTZd2u2iXZ4jtZXVfQNtbZZhbYUsgrDC+q/F3Zicag7nMOfMzK5v+o8TyCIOBEMqGUH1tCazemw5qVQ2FcINSo5d13g5VH6MOcRT2/Xi+88zI+IrNlxBxqv5PH+fI6iwmdejQ6PLofmL5TZRwms+eIYMQbiazVFdpO4zyBSVEqjK2TXsR9pZCZFhxL5C08sRPSKS/ZFmdIzQ6JG3xiUVNQyTMYKI9SS2vjCEoR+tZR19Pc1vyV0QUxi1inAPsdBHtEg7cYyLXlOD/71Ohf0IbzKKMHq/JGqxI16wSaYKUZqCWk3RnTbFxrTzjB1iJEYbt5ov2mUfVmjLsS39+WYN7cE7ceniztkvHk5LRIfzT3caWB3ZYXt3LdsbPJ9YenLg4vjGMvPrcZ6Cf7o4fJi/jiUQAAAAAElFTkSuQmCC",
        "map": "",
    },
    {
        "id": "whistling17",
        "title": "Whistling Straits",
        "hole": 17,
        "course": "WHISTLING|STRAITS",
        "nickname": "PINCHED|NERVE",
        "place": "WISCONSIN",
        "par": 3,
        "yards": 223,
        "w": 26,
        "h": 46,
        "path": [[13.0, 42.0], [13.0, 8]],
        "water": [[3, 4], [5, 8], [0, 42], [5, 12], [2, 19], [0, 43], [4, 31], [4, 2], [3, 21], [3, 0], [1, 35], [5, 25], [1, 9], [5, 7], [0, 38], [0, 27], [2, 29], [6, 10], [4, 12], [5, 28], [5, 26], [0, 5]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAAAuBAMAAADEjxRGAAAAJ1BMVEX/////6K3Y/9Cl8HAvnkQcb+BfWjwXWSsPRx0KNRLoIioFIAkEGApjhUQCAAABdUlEQVR42j3RP2sUYRAG8N/OreRIkeSsUh2vJ1YhH0EQK0tB7FNZiiBIQJQ1hYSAYKd26ezEj2ElaW1k0EYLw2KRbKHvWuxh+cw88/xhmvts3ESoJQNW0UWt0myPdmu8XSm9wCjOlVWeCTTlWXT52b6Ab08/DEY3zgLqx8u3yP0Ad70+3OnrpLLLeGw0C1QvZ3+GxuQQP061OmHaHbhXThf7fYtHdywuclOOAXM+qZpFwOEmc5RAf/wEimyxo3t8hRQtdMMlqC3i0Pvvf5tYTh3wq+lq5tohFwMEzoeTF3RrlC6G3rBGcdzZ3lREYGneNct5qrM9rrrV6ks/MQuhTxGTiuWSrtb1LvO/ZhYl4vhofZeibJ1Wq5Y2ydondZ26VoxT6lCm4fSHyAil6SfmMmIL2xPK5avdo3Rt7f5FPheTSsG8U8eWSDYO4HpQldWo78gg5NeT5p1ODR6WFaOhK1O/6s3Og7mccqZsFhTBWVgpP39L/wAKyo3u/pFh4wAAAABJRU5ErkJggg==",
        "map": "",
    },
    {
        "id": "nberwick15",
        "title": "North Berwick",
        "hole": 15,
        "course": "NORTH|BERWICK",
        "nickname": "REDAN",
        "place": "SCOTLAND",
        "par": 3,
        "yards": 189,
        "w": 26,
        "h": 41,
        "path": [[13.0, 37.0], [13.0, 8]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAAApBAMAAADZiiT+AAAALVBMVEX////Y/9Cl8HD/6K3ZwIovnkR9fX2aWkhfWjwjaS8XWSsPRx3oIioKNRIFIAl+Hbp6AAABQ0lEQVR42k3QwWpTURDG8d+ZewkBAz1xIa70Un2AaH2APkWXEhTEpUtXEnwMV8WV+BRdFyp5AJX7Ak0OpWgIJMfFTYuzG+ab//fNpO8pO07jv65q0orjvOo9I2nak/QL+qdI7VV6mfdL1WxJK6z6L6M3MjVkvd3luVu09myX+/eO2IUC5sopgW4043cuhJqCsCkIKm8ZG7rk8YJNnwmOPBidzL4pBBfqR3xqCHZ8xedhjz0wE+gfDp11kJQ5Ok0O95W9avsOo9djuUhDlm68WZSUa7wYROOFWkQlHWLQWqfpPSigRycNlJsnh1GN7k6gyiHfeadU2iZNZwcdYdaAJVI73U2zH+xJNdY3tewHm7oNnp8WuO6350G5HSjXBJOf/dnZAAryCnM0ghL4A+/iAx4NYWhJJv9dVCsXJPrDzyaXTJN/JZZmgCEuL4EAAAAASUVORK5CYII=",
        "map": "",
    },
    {
        "id": "riviera10",
        "title": "Riviera",
        "hole": 10,
        "course": "RIVIERA",
        "nickname": "",
        "place": "CALIFORNIA",
        "par": 4,
        "yards": 315,
        "w": 33,
        "h": 58,
        "path": [[19.4, 54.0], [13.0, 20.9], [19.0, 8]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAACEAAAA6BAMAAADM2y0EAAAAJFBMVEX/////6K3Y/9Cl8HAvnkRfWjwjaS8XWSsPRx3oIioKNRIFIAmZZ4QBAAAB8klEQVR42lWTvY7TUBCFv7mOsoSCjBvq8AYW4QEoeAA6SkyzqZBSUW9J6W2QNlXa5SmQoE2UDqpdb4WEhDwWIkuijYfi2vm5jaXjc2bOnDtXPi+AJBNXQ3DWgYxknAGGuoP2SF44MjQ1TBwsgKs6gqKuQE8cA5Pa1TBlHW5FEcGVNwpmBNxSd1L/dPEOgJ6pVTK0arv64w/fXkLQJQxrmI+a4ssDEBrupB6y9aSEnkIPcACaAa+0pgyVORiIMpmYC6FlPCWZM4AdASFNSX/RnQBQUb1fYYMCSoKoVHAPyGXkKK4pCRkMRQ6q+RjcnCYitq/a5gNsARQBCIv4jRTBCQm7m7s5gN1PvISg+8EUBCM0wAiAn9PoJ5Zm0fWKfh4DOXCNQxi1hj4wjcZCjILs/jsD0g4xGBRrLvndIQpbuIr/IieH61lrK3QTbK9maHmMANR7P+UZAOKAhr1X8MYOqpzTu4inLw4SkUajqjxwrA9MT1Sac2ZPAG2Rkj5vWQGrFpFaz2lYxk0A2FG3DbN9d0fLzdeDittHGDiMO6ThouHviecfRYm9Rg5Is4QRN3o01yxG8Pw0McZYdoqw3x/gHIJAqaGyQ6Fn0FjAq2pTUHTcMgAUm80G5kf55H2LUc+Jb4d+7hP6eVxQ+egGVHFtgH//AdgxykoWRtfIAAAAAElFTkSuQmCC",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAGFBMVEX/////6K2l8HAvnkQPRx3oIioKNRIFIAkXLRTPAAAAw0lEQVR42k3QwU3DQBCF4W8n4cymA5QKIrkMLtBE6koJ0AENILkBjBtAXq5E7HKwHXz859d7M5p0Jn83slIDpcnKNzEgK1k7CINc/IzJNAYKfX+fq2BIDoqSBVqa0uNFL5DaNTxVs/HiLmf2kI+UxaQvsnGGD1xfzQCXdoPKMxGQDW6mhHOlLpnjm9XsaDZtxhXGk9PWJHYL7LpfdAE1GWnTbD7pScs5g5PabtVis4duA3Wqe3jXYZh/0K2xh//QnFknf6sIQ4ZSxrfnAAAAAElFTkSuQmCC",
    },
    {
        "id": "turnberry9",
        "title": "Turnberry Ailsa",
        "hole": 9,
        "course": "TURNBERRY|AILSA",
        "nickname": "",
        "place": "SCOTLAND",
        "par": 3,
        "yards": 248,
        "w": 26,
        "h": 50,
        "path": [[13.0, 46.0], [13.0, 8]],
        "water": [[0, 46], [8, 42], [1, 37], [0, 23], [5, 32], [2, 42], [1, 16], [5, 37], [6, 21], [7, 49], [4, 35], [3, 30], [0, 27], [3, 44], [2, 35], [1, 40], [11, 26], [11, 30], [9, 33], [9, 43], [6, 48], [0, 16], [8, 31], [9, 44], [9, 41], [3, 42], [0, 17], [7, 48], [9, 39], [4, 22], [5, 46], [6, 24], [0, 25]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAAAyCAMAAAB1azunAAAAM1BMVEX////Y/9D/6K2l8HDZwIp9fX0vnkQcb+BuX0tXSjojaS8XWSvoIionRhoPRx0KNRIFIAkY0qm9AAABO0lEQVR42p3T27KDIAwFUBSERE6C//+1J9yiIL6UaWdqlztGLgbpOA5mJqY25Dcl+RgBKtJJbzIHlEtS07sMYr2mR8mWAtAy3ntqHuN5GuxlfBlVWOQ00OLyt7Xmz9fQmYmUrJB9UntWS9laMReM0mG3XWJ235tFNoAt5/dcUnskNiIIGsvt62wEROwv4P1IAaC3wgvCDwpKYjxS71Gnn5WKOufuSecHBTdQsU6TDSSGY+ymR6P0bCML6kzPBRGeLzGmIH+XVIv+Qtql0DVR6Msju34mvA/AKwXAGdOK8spwWqSwVORlh1UWhKChF+En1f7WqVIwyZaPcabc+nXFcvTmRwmlVM/Xut4HpSXJLCUZvGijEpdp5JkKvDcbbZsIuhch8rYx3wfDDNNHspKujaEg5A3sdAyEEG5x/2DVMnnglJ0bAAAAAElFTkSuQmCC",
        "map": "",
    },
    {
        "id": "rmelbourne6",
        "title": "Royal Melbourne West",
        "hole": 6,
        "course": "ROYAL|MELBOURNE",
        "nickname": "",
        "place": "AUSTRALIA",
        "par": 4,
        "yards": 428,
        "w": 43,
        "h": 71,
        "path": [[29.1, 67.0], [13.0, 35.5], [29.0, 8]],
        "water": [[31, 39], [35, 57], [33, 39], [34, 52], [37, 60], [29, 48], [33, 37], [33, 41], [31, 31], [31, 43], [29, 55], [32, 33], [32, 43], [34, 53], [36, 61], [35, 58], [30, 30], [28, 34], [36, 57]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAACsAAABHBAMAAABsRaPSAAAAJ1BMVEX/////6K3Y/9Cl8HAvnkQcb+BfWjwjaS8XWSsKNRLoIioFIAkEJAztxUQwAAADCklEQVR42lWUP4gkRRTGf/2q1x1WkB5EEITxMSeYeFJrB5desIHhBWYmC4KmkwgmwoDJGjm5yeaXDBhqcJlyMGzdxd7cu7lMXKZB1BmHqjao7pnZDpqur19979/3XvHjLRR1BQCxMQD3gSQAyyjOBCAiY46eSKrHCkGWAH7/wy2SKQh0L4CgcWyYaAlQ9PA39ckjqOOvIkfUf/Pn51DjVOIR7D7hh7kDqmNjQtN/3YGpXLH59raHO6I2PoMwXd0GyuZgm2AYrxQjCIDL8G9TD1ND7nBHgHDk8n4XXw1MWfVwLmCYdy6SZLgGYAdwhUBCgCLsqU8g3U3n+Ryg9g5tG9mnlAC+A7zRCPAWQNgBVxA8onuSqMCgC+XVvoLB5jCFCEH3LiOd8XNghRcoFAKPu2v3IGVuiwsekzn+uwbIckF2fVeeAJjPcJqTrZ+yBZUgBrX2xiiAJZV0kOAGrvOXZZ3Mj9o8A6EEu1EAFm/2nUmIptiTTNkCjBIIuLQDWPQsWbGd3CJn2uMgrO91p39edNwiSMs6l5BBZ51GuZcoMLi6ft1dWyllA80O8GLuELz0k7Mb7QuQDKmoXnNUTCbWrht5NcSfAMxHMStQGpB6z5dzPSUCkobDrNKddnXNLhXPo876GibxGSAYHTnCpFeBgAbyOTXQzYeorqKr34GTcXaaBCiN8TJ497XJEkoutM9ySQtv5zG5UOO840YD+CQoEJ0AEsR0GcGBvoTff5l97EFiwpQFkWSJj56wdQZlDRi6QPLU5PUiEefBlNFoP6wgIeBAbHNpbGcAMw+iHmpGbbOZovE07w9EFJBVcwpqcqjgTbxZjHbw1eaSFB7C1oFAk1iptS2TDyf9RizzzEfgy9aOO99KICYDvGh5AbPzfle94VuKwqUXf9WXvU4SDTVnVY2OK6qeW+3lufvi08FPGM6XbF0lgJECLi8yPYitgQg/z4HvDfewzCQtEPw+0gcPUPfZBrYD3j8D4L3yj3cBKYuqoW0qM3D3wylxnYx/y7xd10UFcb0GFkNJ+j8IfC4xOueaHgAAAABJRU5ErkJggg==",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAHlBMVEX/////6K2l8HAvnkQcb+AKNRLoIioFIAkEJAwEGAor1pEZAAABFklEQVR42i3QTS6sURRG4VXvOUKDROjIRWXT1JATpSeS787gJganawhiBDUAxYnS0CnZPl0/FYnbcnZpsEbwZA3Ox8SICal8ZSkCGNHmjMVv+zPIoD1g+437U0E4cDkdlTshgMasMswRMrje/GwTqSdm0AcwlIlEI3fIcwyAN854dbJ2eW6+RG1I4K06zbCQOzzCourZZFAAiObiiJsfBCZuAO8AXBQgM/4CCTAMsnGo98oGAA6asA8BYEnwOP0nWMMRqC1Z+5sAGWG3YvFSqOqN9eH4Z0o6mLP1cHK1+v9pZZHLnGmpHSQQ3re0kxYdmBKhul4igwuItkypHZYpd8P+NrCJuUjhEexc4KTjlT/Lc/gwNPgGqbRzy2csFAYAAAAASUVORK5CYII=",
    },
    {
        "id": "gnational18",
        "title": "Le Golf National",
        "hole": 18,
        "course": "LE GOLF|NATIONAL",
        "nickname": "",
        "place": "FRANCE",
        "par": 4,
        "yards": 471,
        "w": 27,
        "h": 84,
        "path": [[13.0, 80.0], [13.1, 39.1], [13.0, 8]],
        "water": [[7, 31], [8, 29], [4, 6], [15, 5], [1, 31], [8, 31], [6, 28], [17, 10], [9, 26], [5, 54], [4, 37], [1, 23], [4, 49], [2, 32], [5, 41], [6, 17], [4, 34], [0, 25], [2, 6], [16, 11], [10, 15], [10, 12], [4, 36], [5, 26], [5, 5], [4, 30], [2, 26], [5, 33], [7, 15], [9, 50], [15, 4], [3, 40], [14, 22], [9, 27], [11, 24], [6, 13]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABsAAABUBAMAAACB9FHfAAAAJ1BMVEX////Y/9D/6K2l8HAvnkQcb+BfWjwjaS8XWSsKNRLoIioFIAkEJAy8hHEIAAACaUlEQVR42kXUsY8bZRAF8J/nNrlIaRwkKqLTaAHRmoQuEhiJhu56Gjq6KBWkpAwNoj0RIUqkFORPcE0RWVQpwExMGYkzDQc6+zuKXfu2WO1ovjfz3rz5dnKGXDdkuQjcfdqEXGNyFidP6eYQb0bftsy3ixCyovnR1c/n29SyMmqr21yd1w9UE9uFB+webnvU0W3diza5+OXvjzfcDeZsUKiOS+EoMimdj55PpueRCuL8OfoEvTA+3TOxEpjCa89OCEPdDtHrphtTXGIlg8keLitG6Bh317kb6iLcGb8FYj6kto88FI5uj0enL99ytT2wGmjuw+67Y/IQPtAcTXMIu/PnoIbwMzy6xhY35KiEBcr93bX8U3HIctx75dcxu9G+GFqMr09PX812bci+5j0zyzzgCypjxiXH/7ETYijdxJJWcTUK+3ZGzEYazaMNbblndawijAJFfrNrLYW5Oa2+IvZ6B6HtelZNHxG6YeRYiVWGzuIUIYfDc++e0tQ4um3dOJVIccfCQqh7sobKWxy1WO9dWDQDOmx9su8dA+fPJcvQROKmiExSrLGK1cm0kmXXOnyo/rRCpPnB/z9EuQlmSgrZgnx78DWU9++rcfW6aNc7uLwVJ0OVDfJKrCOXKktEzURrhdppzVJgdlg6QS7NrN0LH4h+sDb91TTdStbmd80bVEYqu0F8EUXW3nKR4920LC1jTZ8RQ6+KE5omqCTWVPmy7SgZjX+/9sSSVNHv+clKk+/9c4vHT8a/yva3W8FPCa26oh3uhOjfSfLxOKLYvSiKFMnkrLeS1a+yuOisUCpxNIuUkbJVBf4He+7wAmNJSEwAAAAASUVORK5CYII=",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAHlBMVEX/////6K2l8HAvnkQcb+AKNRLoIioFIAkEJAwEGAor1pEZAAAA+ElEQVR42iXDQWpTURgG0JPvZSxJFIRWk5vXsVA34KhbcL9uQMkCSvwTQQShferAFux9DnrgLD6inTtaBc5dtLMwZUtXfcxo3n79uRFjDRf5++Ph7vb13E7b6CuzJ0plvGZ6tcNWjof9GjVYiaatPVsq0OSPiDANT92Y1r01x5V6EU3hXTVS57YwjdQ/odDNfErrrLw5dOYEfA8MF7DZ/dqv7x/T0mL61o+fJ8Plrub2OPNgEeGUKzOW7UhbDVhcp0I54OVmmT72Ik/vV1+W3THtMPR9kUavsSUYLtFOd/O99jtEbaF66JSGFsjzyo3oiY64+RC9F/wHj2RoGbp70ukAAAAASUVORK5CYII=",
    },
    {
        "id": "pebble18",
        "title": "Pebble Beach",
        "hole": 18,
        "course": "PEBBLE|BEACH",
        "nickname": "",
        "place": "CALIFORNIA",
        "par": 5,
        "yards": 543,
        "w": 40,
        "h": 88,
        "path": [[13.0, 84.0], [26.7, 50.0], [22.2, 21.7], [13.0, 8]],
        "water": [[4, 68], [9, 45], [10, 55], [1, 32], [2, 74], [1, 69], [7, 82], [4, 48], [0, 58], [4, 39], [11, 67], [16, 37], [6, 16], [10, 25], [12, 14], [16, 67], [2, 51], [14, 74], [16, 55], [6, 11], [1, 57], [16, 63], [13, 35], [10, 60], [12, 54], [5, 80], [2, 68], [2, 41], [0, 63], [2, 30], [10, 51], [2, 70], [8, 25], [17, 50], [12, 43], [2, 21], [1, 71], [15, 27], [0, 86], [7, 15]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAACgAAABYCAMAAACwAkWeAAAAM1BMVEX/////6K3Y/9Cl8HAvnkR9fX0cb+CaWkjoIipuX0tXSjojaS8XWSsPRx0KNRIFIAkEGArJ+ShPAAAC3ElEQVR42o3XiXLjIAwAUJMEsiLF0v9/7ergtGUnnmk7nb4KJAHBGwBk+eJvZX5iJKK3PPwzEm7VgbikT5WJ/2qUkP9LoTB1CkzyDzFRZYxx4xAZUgLoocRoYBk1Rv1GClUNV0r9hWOhIpmuwgS5uhAskQFlWOow5axu+xcsZYtsOfPo/A8VJthLeD63EsokB3x3mFIQ+CxeSCnSDFk+Q4UjJGKUcg6YdpY1mymk9CUizZBjvl6hd7CF5LZI3jNUKc+SDhFqC2e4T7KHlCLSAaYzJHLhErJXSJoTV8ghiweRjnAKGefuHLLmTo6QcQpJax2r7CHLSOd9hm3wCerOOUEOWWWFOksP9pBtkrLHTsnY2GGGuiJPdZRdsUzS6u1FzOBA9CK2Uhqk2sJzxKnmsTWGF+X7FsZeHGeOKa9QG+PNUepTpmyI9BDwIu5l6rb2GekH2Lb294h1x55hwiPUkA4sZVrkCt1FcYBtG97BUUh39XA2E8zQTtIfoPXwFpYIYO6NHpwK2aEbMR+htPsLzIB0WUeYh870G4y5tibeQD7Pf4NBILRmO7CN/KrQlu495LQRL44UHnrAIHNE+g6LLIdriK9x4hNaY7w906EWkiX5LYS+ehTawN7qySu08nirB2BAThvvYOkuyOUHLwreYVBImri7HqEvCiskfYFBYZMexBOkb1ALqZXEm17Xy4Xe+dzOlAO8SmaFOkdE/A4Jr5bZAmvSV1CpBUSsF5oLOG7EeHni7jPMEtHfrnkJ2I5HJ+s8RZTDjC4+C3M+BNRJOotiglED2olygnz36MxOcDv1jpDv+OOiqUcZ2oF7gvXNIsonjEwR2wfXCqGObBeZGOtp4hxSkPeHTU8fJe5pxu4xkt5zJnIXBcBwI7CNvq0znGHPKR4+NMtDA8qe+ju8VfHXBB8Pc5/P398q9cWk7nlQJ/DDTykulDe4LInUgKG9MBygvOrV1zONF1z4H0Htc1OF8oynAAAAAElFTkSuQmCC",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAIVBMVEX/////6K0vnkQcb+BuX0voIipXSjoPRx0KNRIFIAkEGApXUGGVAAAA3klEQVR42k2OMU7EMBBFnz1WhCg2pqICVgsHAK1ERbEF4gb0ORpH4AgUtJHSUrCio0J2kNAiLY4pxslmGuvp/fkec28He/4AtFzK1WCH73x8FFefwZ4FSC9veK4Ry+73Z9ndgTm1ALw6oBcFNh3ZRwsge8BQF/OcIqBwATXEYvYYOCmAMMUgEUeoEPzcTLE/EnkEo69C5on+sOPyrAATyQqOHR4zthFnF1T1BI6mP5hH8YBjmrBV4/GkbYkty88A4vmKCy2QGyAFNYv3tmpAL1iF24Y2dLVZgyRg/WE3/+C2Pejv7wJ/AAAAAElFTkSuQmCC",
    },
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
        flight = int(clamp(leg * 0.4, 12, 20))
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
        # Longer holes open with the whole hole, then fly down it
        whole = at(MAP_X, 0, render.Image(src = base64.decode(h["map"])))
        for i in range(16):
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
    # The camera follows the ball, looking a little ahead of it
    cam_x = int(clamp(x - MAP_W // 2 + 0.5, 0, h["w"] - MAP_W))
    cam_y = int(clamp(y - 22 + 0.5, 0, h["h"] - MAP_H))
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
