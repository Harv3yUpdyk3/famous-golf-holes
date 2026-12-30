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
    {
        "id": "sawgrass17",
        "title": "TPC Sawgrass",
        "hole": 17,
        "course": "TPC|SAWGRASS",
        "nickname": "ISLAND|GREEN",
        "place": "FLORIDA",
        "par": 3,
        "yards": 141,
        "w": 27,
        "h": 74,
        "path": [[13.0, 70.0], [13.0, 18]],
        "water": [[21, 42], [13, 53], [18, 11], [0, 39], [6, 47], [25, 39], [14, 56], [15, 56], [20, 48], [23, 11], [17, 56], [24, 45], [6, 14], [22, 39], [1, 44], [4, 12], [26, 52], [22, 31], [22, 41], [14, 62], [7, 20], [18, 14], [18, 51], [4, 48], [13, 60], [24, 24], [17, 27], [10, 23], [15, 26], [22, 24], [13, 9], [20, 12], [9, 42], [5, 38], [14, 29], [12, 56], [20, 10], [6, 63], [18, 32], [5, 61]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABsAAABKBAMAAAC4KDI0AAAAG1BMVEX////Y/9D/6K2l8HAvnkQcb+DoIioKNRIFIAkAo9fhAAABYElEQVR42o2TPVLjQBCFv2mBvERuEULA7G68AQcArqKMlIyzwFm4wlZtQEaV0RY5blfx68JqAo1tjYoynuzr1+9Nz0gTLlmv8CYASkgFQcFwIOAI1tUVDyBBu9aAuqq4WeUTmAbDrNg74OWe6XSmAX0W/tIAtI1jCPzrstr/gBxXf1L2AigOeXr90fGs+hBYeBqpdQTQ1E2DAHg7SenSlRfHTToCBAfaFWIshxGy9TUWEAEkpvrOWo1wdpp71/siUR5S1H6WILbFvivUHGc5jnPMkmPmFZXHvmjD5L43aHHYw9luNlU7GLLZ6iZXGDepxV1fbqXImz3H+SAqbkreuz3qJw+HnA+8cfsTfYe6UbX+J8u1zBuzZgGB/SX+hFAxOgE5KAHed+D91+T3FaN6bOm/vbkBd1NDargGmGswRUbLIBtjiNeUiakQyvOL7vFX3ft1q4HSpjhCIJQ11KpB+QQYhWi/owdiPQAAAABJRU5ErkJggg==",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAGFBMVEX////Y/9Cl8HAvnkQcb+DoIioKNRIFIAkFDt1HAAAAu0lEQVR42lWPzY3CUAyEPw/kuIpz4B5RAbuVhCaojxYoIBIVRFQA5ozI24PzA748fW/Go7GdmGeQwAEcYxREPw5D8APC+L3CQIAoUHPhRirY/c14mxQi85RPO4Mvf1sA9rOteS4dRJQPyDpsEtJWWhDUH7aSSjbgK+B1XsFYFSvVe4F1Y7Jd12i+63Qz+HSm9i0KnDPQooNoohP9n4HEo+HVE8UJQewqwAKEE8euouTZbnXVAbigEI4bxD97ATjcvq5tKgAAAABJRU5ErkJggg==",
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
        "w": 26,
        "h": 68,
        "path": [[13.0, 64.0], [13.0, 18]],
        "water": [[20, 42], [23, 52], [22, 26], [13, 1], [24, 25], [25, 12], [3, 0], [22, 44], [15, 0], [21, 49], [24, 55], [25, 30], [21, 34], [25, 21], [25, 37], [23, 30], [23, 22], [25, 38], [25, 33], [25, 48], [1, 4], [25, 43], [23, 20], [23, 31]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAABEBAMAAABt4Dh6AAAAJ1BMVEX////Y/9D/6K2l8HB9fX0vnkQcb+BuX0tXSjoPRx3oIioKNRIFIAk+PZ6SAAAB3ElEQVR42nXTMY8URxAF4K+LMWsReHskB2S3BonYEuRcYPJLkMUfIESTHSEZugQmQELOcEqEU/4D4hySoPkDeHslJLNimSaY2bt14I76Vb3qrnr9Oj10sML/o4ZfNlW7TjVv/glRpFxauSyFnGvd1DWp5Ghr+eGkJnVT5ZCbu5/v3c2Wksifj6Xc/HZPW1M4zr69b9U7t4k7+PD0fSGflKCMvXGQyl81EkO32P47VEtR/WTR9Z5SNJzj0XVyO4aPePtKp6yHZsRucHbr2hExzMMMdZcO5uvbUeDshSsepDXBFq7qUhH04GVdTrp0VmyVCfWOPaASdLqrD3FOsDjFYlLwzQm2Pans1e1xhPh688bUS8qEaqVjUdFINVbD6VQS8zVkhJT5FZtCeF7kcvF+iRJYTnV5in9C2JbcWk3HxAllDXXuLOUEhWaOkmZPZEh1RiVPLe0nSow/75mbOlIQbyjV3HZwJqUDn/XLepmznUYoxP379AfM323rf/05XNZ1nsGGYJxUd7xnfrVXEJ0nVtKEhsW7L4+zurr0RCEExn0gX+QGqU7Mj0iq9iJXNWmT/pjRlSO7v9ONUzzm2p/qu2ZxSU3l8I9V0c3bV9JuOed+fC0514C3pS278+I7IKKngga/qdoAAAAASUVORK5CYII=",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAALVBMVEX/////6K3Y/9Cl8HB9fX0cb+AjaS/oIipuX0tfWjxXSjoXWSsPRx0KNRIFIAlY3zB2AAABEklEQVR42j3QMUtbcRiF8V/eexOM6XDTbrrkE4hIHdrJpVuhFySu6gcQHDMqOLiZVQqSXSjZs3TqJvgFhCB0vv8lKtZ4OyQ6PpzDw+E0+jQ3etNYH5Njo7XpPkPItls/mtu7ENlWtl9/TqaI8rWUxl/1EH/7KvGyc4c4rKvkGIgq8W34xS2iArMxBGgPywU8DUxm5b8FnDgt+A2x0h6KzgTkx5coUrwJHuuGDuTtOkGCuEjoKiAS1MsEumm5jYF9S3gaOHksFrXsfuUs/360E3+QnyPVPkHcPI+0H94FzxrTve4mIhvxSpUh1rQYrb7V+qWDByXy5l45gY/IzTpcF/Mri+O7hZ+9ORqT1odi/usG/AeaYE92st3nVQAAAABJRU5ErkJggg==",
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
        "w": 27,
        "h": 92,
        "path": [[13.0, 88.0], [13.0, 18]],
        "water": [[25, 40], [18, 61], [13, 81], [20, 40], [7, 63], [26, 47], [15, 78], [12, 76], [11, 59], [21, 43], [5, 66], [13, 74], [24, 34], [14, 74], [22, 71], [7, 72], [18, 67], [23, 73], [0, 13], [17, 76], [1, 68], [23, 71], [26, 66], [25, 33], [0, 12], [13, 71], [26, 91], [24, 78], [18, 47], [8, 68], [3, 66], [11, 62], [20, 90], [6, 63], [26, 36], [25, 91], [23, 40], [24, 77], [4, 81], [22, 47]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABsAAABcBAMAAABtp9OyAAAAJFBMVEX////Y/9D/6K2l8HAvnkQcb+DoIipuX0tXSjoPRx0KNRIFIAlqpmANAAACY0lEQVR42tWUu3JcRRCGv+6drVUCp0dUEa9FQLqSCMgIiMiWgNyPIJModchGqHgCYhSghCLyI6xq/QCyjl0UBJQ9faQCvCXtaYIzq0tCTmdf9WWm++8Z+QlpHArsBn+rUYkgt8mpxGYl7xOEAyBiHSqVsEsaNKhm+y5oKxX96nAPfUdmDdBhggYyZbFY0+Mx09fLS5/ACRig20osWiBtEIfJ0ZoAFCvw7RRYuJFGYH7mp2MQ0HD8ptzu/XnE947u51rqVzBS4SN+hiVw5CjbS3IMKM0UB5iTsZQLwAhZTH7gLy3WYkN0KSvN3p0AjFn7xrXw6RrAOLYVatvKO3kjJPT5RHL5+Gs7p9lJn5XP3/wyh3wb4PqqvDn76oTd29dkSJwyPpnkeBmEo6ewBs4bELMETGCDk6N7nwB4JjEIlQCO7QKxcFsrcIN31hQBvx+sFPo2AYg1LoGshlzOw6RQVRjzBR4imwHn5og0tAMKK6EIw7ljlgRW+po7BTOnrfgOE7d+W7nBY5g1CW5+yxSkrUhfBIaFUuBsv7H84R1y9UTq6g0NanB97xU6u/cSGwtm94iL6R3yMoozreeO9cCWnSugc5g3vJCgB9L4G57wYlgJUGTXl9kzuQVS5naVw1zeAqQLxzwk+qEjkXDhg1XNdYPoK6FRqK0PwQ3dxZ1QiS5e3RFqzQNCOX9AjPJD6pVH9v/A6WPU/wyW2SOMq4eYJD65OJCSN6vBC4ddfLl3fQCgh1iJ667+acoMmP1+NMsDjoqN/nlOFRQO4Q+43KqPxQ4/Di9KDdz47q3ZVt94iiTvpsC/Ghf9DDWi3/8AAAAASUVORK5CYII=",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAJFBMVEX/////6K3Y/9Cl8HAvnkQcb+DoIipuX0tXSjoPRx0KNRIFIAnp+8oWAAABEUlEQVR42kWOwUoCURiFv/vfEXJhXqVtaANRSw16gbZt2vgCQav20dJ6nETxCYL2BdLembFFBGFzR4gMmflbONriwPk4h8MxPehh6j4fgQBj6jETsALkGhMV0BKgMBAKYUMApstb3w1JBcDLd18dyAlgyO8sxtnT5tmvHb4/H3fiqt35PFj8PB3dv0UsA1aDynlxM8uNugBYjauJB5fZEOD6w0RZVQWAfWoUOOldAJmbwPRLGgBJCpAEtIFmDoDggdGiBFe54tIBYB500ZpPimSdoI+z3QSAAKnpfO0Ro1B6RKFgA6XKGg23BTW2+1+rp3G4hYy9zuFr+QBAdbhZw/S1XSbOeJe6F09kBmrUeQBqf8YBYmF764ePAAAAAElFTkSuQmCC",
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
        "w": 26,
        "h": 66,
        "path": [[13.0, 62.0], [13.0, 18]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAABCBAMAAAC7udtnAAAAG1BMVEX////Y/9D/6K2l8HAvnkQKNRLoIioFIAkEGAo8NLs2AAABiElEQVR42k3S3W3dRhCG4YefWICc2wTEhAUERtKCWzDcXEpJC4GBFEAPTgE5pwGNckFK0V4tsLPvfj+7fLM1GfzxfR03DPL4LdeuGKJAp/x4SqTUGOaxfLUfLsxTaImN5DWMmb3VbHICj2gtZDoGJjLZh2CPyRzK4Agjr9/v2EV4ud8f93IIe+6Pl9/9g5jjBR4vUYEHf/Nvye59defw5un19Nc8GR6ieXZqkWCBojKlfIL50ckt7Xic1Mxsi1o+PVPC7QxQEybPYGctt1kuMUn3XEy2K+tztlddbyGxuno5L9paqXM0e5/BYkmO/X3OxJG3EiMyRv+KSTKw9/n6SMpRn/mpV0bTGOuFq/SwUpnWGax1u83bL/D08zKwLK/yul6Sh0yipJz1THRtTW+G5Jc/+93dOn3FzpxJ0n2jpFdXqrrCFyb/FxZmalMdalJ06y2qa+uLtXz1YeV0V3ERFD3GXlE6TewjWo3UOPTybT5SplT5671c/eHMrn0hp84DSQ1bTqczTfo/yta2jJz8NdwAAAAASUVORK5CYII=",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAJFBMVEX////Y/9D/6K2l8HAvnkRfWjwjaS8XWSsKNRLoIioFIAkEGAqExhR6AAAA4UlEQVR42iXPsY0TARAF0Od/K9BlHDmr0VbgElwSdRCRk1EHAQkVXL6MtgGcniWPCa6AF7zTN2uTebo/rplBjfuZcJTG60lS04q6nzvTkR+/quOcTbld//w0rzL24naTeqQ50L+nLZj6dH7hy0TRD44cn6NZ8jK1TiLKRaa302LqXWZ/SnS4MO4ZmWwgYbbZCZNiZzFIFzaXS5Fq9PahmqXJrLtWsjEa1Z3m7Tu0yggRyRHm+esY60ywqoqOUE2vaoSOLtq2YDhGpsMmb8NYl6y7+ej9MKKox18dvVL63+PqPycScMLfF0eDAAAAAElFTkSuQmCC",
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
        "image": "iVBORw0KGgoAAAANSUhEUgAAABsAAACBBAMAAADDB9xDAAAAIVBMVEX/////6K3Y/9Cl8HAvnkQjaS8XWSsKNRLoIioFIAkEGAobzC/VAAADmElEQVR42k2UvaskVRDFf336vmYxkH5ssvvAtujAxMBxh00MjDYwXBZE0WRwYf8F0wXBf8BAGVQea7jJBgaGgonJwKCIH0hTtsLbwHU78mN0qg1u98y7QcO9dW91nVOnTvEumCswF4sLAU5Ab0RRJ0TYx8CttgMR8DOABSDUYOxfxx0GKcABzKBW4AY8xN22CPAvAcBHxKVVzNtyOpAxH7WMJEc7gKTOSgRRARD4iAThwCvn8AuK6TI7BEJRrQAqC0iEeToFWzkcy/C1MSLh6wcLqLhvBQmMALb3K0H59jDcfDkeo5MPntdV9RCNwd52mQ2DR4BXBgo8s1GtNCIaaAG+wQPRQwewICbqJkQIhaHnMhOiFsoATxQByg/zzw0ZZgA33OmQ425Ag2iHI0AFXcbrgMKMeo6WAb1IM/3Qx5GcoI1cyrQ6xFZ/HNkLTCNx7J6LYQ6HC6EWgPU5hAkigD0Y5iJcACvAUeYBqvtuhgADsB4HgRxyib2J3UfriTkaT7DcT0qyHsFmC7BbmzeUy2fLsy+ukT7nq8WwF7bZALHiHYOEL9nCvroXCMFmA7DlQR+W+GxJzvV34In9hhJYrFeIRLlgC+yq82qFin1++8JbrGRpt4Qt8NP5FcITm0nr1ZvnK8rfbpydPb4GT177pLzze3EK3N3Cyde879dTuZhprhyKU+C9R8DNxvVXWsLeARo3p3x6cfH4zg/AM9T1k+IW7EuApTnXi1NgyfT5Jy1hnzsWQNrAlRczdwrSEr7NDWw7kTaH8eysJ02AwLznGJUToHsrVpN0AFHdm4TlEpr6SVgTcdkKPM+9510v1yXVRVhwGBRMl1MtPCIsif6QC1cTcclm5FPNwlpZmhVu4eCaRIc7BkJaTGS4IQUlcDsU9KQgWO5LCLDvJcMocTA6DkYoHBbCDYN2ZkMuhw7LeIOgxfBwmyyrmzmQFBZCuX5FmBNEtmCBY2DQU07TLfoMRbQGoTCDEalzQQMOBWog1PY4tAvUI8Jnf1HQZLIDGxC4mgzp1zpPqEOb6ddkGh3hL01zHwYyFfWguafhAbWM4N+HYJRAcs39ylmiwU4wWDAOCfNDsKiFIz8oRsgaiFl7CufRsd0hc7AWBiBlk3FYAEM2mdvT3VozCpsyG5aVMQ4MxYdTO+wqQ/1n9h8e4lBPD/O7YRwOHiuGuhjR7pzdWoTVDDUJOvFpDVBD+ePdp+Or373BcAbjf/8DVkSJgr7RThQAAAAASUVORK5CYII=",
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
        "h": 76,
        "path": [[13.0, 72.0], [13.0, 18]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAABMBAMAAACBs7oXAAAALVBMVEX////Y/9Cl8HD/6K3JzNbywU5fqOiKj6AvnkRaYHLgVk/oIioPRx0KNRIFIAldLiThAAADLklEQVR42jWRTW9UZRiGr/c570wr05nzHqmNiREGq26QztAP4lfsCHRjlJkWMSQGnejGP+HCP6D/oM7ChQkoIyREqcgUiQsjzSESYlpCD7QaPwrznjnTUufruJjx2V25k/tK7kfdJTZxQP8EV9nQG5B2w0yAMraf2TiAOMwCiBADxKEBYsECX658qzzIqjuW9qehMz8ylAe1FbQCez2VWPvgUREd8FkjM7f2XDv+rmiFf49+2Lg6jRe5n6D5YoveyCLm1hvVWK1evnhiw6Bf3rSXd6W9fGbdtCqdZM2XvFx91mm2Ki2+f3+99LN+Yi/ZFr2pj3WpeUAerixTAdqdifVI3/gjA/CRwekWpFG2lCE+RffmFZk/XyIJVOi6RSfaaaW+3lV0p+799Zu8l7UkAOilPfn1/vFEqb+KMynrZaAMoNNfSaYewCVI0nG0jKlsod0uJ1PVxGRafsn4wKUyxFsFmW8GOgGU6GxWdXA/SwFIlDpPHZJnXv3/CYmLt+QsJTQA7V5OTslN08/UQk3MXaMGWFVONNx5iSM+MGuH9L7ck2ABbaZCnbswlCcB+nX8rL52Zg/GHofso7W86OhzFeJ5HjLnS/dKNo4Bwt6NF+TphgUFxHa2omeiMYOqA8najK7hW0DFtNY9eeXhvEHhgjNZdxzbKezC8K5pNm/reGEsBKyyhlBO/vCNi8FA08ROMnrsRROyi9m5vSMPUgVwAdvzN6R4tAYYoHesp0d7Bgu4we65UX02PI1XhwAVtWW86FNXALr9jmw8PliF7tiabBEoXDDo+qYcPu/FngU5MPJWW3JmVkFzOra9qqOdBtSbBabTP+n9Ujk5KIkab67og+eG8gM2MzpZHEYBEEcTetV/29gUgF4RMWXXwhJg9t6RY3XfeNtzS4yEfk5XFrBAaUm5+6fEyfhQYLukHrwW6e7iaRSwHcc/Whl3DW4NKLGnq/8O7UA+Ojmunz+00/fVOr1YVq/5FlLVFDa6LlHaw/y+/e4FEitFmQhyypbYdmnXFyV/oooBMCorevnekbjfqmYO69Hcn32BdSpdOaizUGMEk87vE+35kKJG2Pgn+A8/qU5kBat+LwAAAABJRU5ErkJggg==",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgCAMAAAA/gEgKAAAAPFBMVEX////Y/9Cl8HD/6K3JzNbywU5fqOiKj6B9fX0vnkQcb+DgVk9fWjxaYHIjaS8PRx3oIioKNRIFIAkEGAoblIXcAAABSklEQVR42lWS0XaEMAhEUyXESNkU/P9/7QB2u/IQz+EyAwm2VWG+HmGtvm5xCk57gMgP0k7qD2BmkR/Sh5alHa3yJqRzm4tJy+INtM9taz9T5F9h5lBwgDm71IwAlkG671vbphY4Crgb84Rkm0QFrj8FLPZ97vuI5u4Abtlj9DUj0spCkUZuA4kAQrgtWpQCwWoWgHoUHheAp0I7KuYyoig73JvdPdhSK5rgulo52RjZLC2jxRvAO6U8SnAD9841xSD/BOkdZKmWIppnqeY0a8WqDgx1tfM8c9ycBvvickpw5qLMvhAxdoG1gngf5gHwPT5BKHwBaMe1r2heq3URDyu8MsdMULwgwSqJs4cRH6kAeJ0nNgOLAK4Q+K0AWNhHgOhVAoAzgHO/AWcaF/yO/Ko3iotypmOqAqKSjyzdb0XmsedOIowfOOsRv1v5KK4g74eUAAAAAElFTkSuQmCC",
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
        "h": 91,
        "path": [[13.0, 87.0], [13.0, 18]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAABbBAMAAACfYIg0AAAAJ1BMVEX////Y/9D/6K2l8HAvnkR9fX0jaS8XWSsKNRLoIiobKhAGDAQFIAmhOYAlAAACUklEQVR42k2TsWoVYRCFv392IEEL78XGSi6SwjKQIoWrDOEWPkB8BWu7NBa3TAohhQ/iA2xgkC1sAnmCsELASrKV5OLcXYv/3zW32rOzZ87MOXPTueHA28vjwFQd0PpLFeBSG2jsOERBHQi7qiDUBFjb1Q0YdSNgze6GT+o4qtFeX3NEAJbOuYYj8q9a/voPTKA6LgCXw6PDMAVDQSqgDaMl1ihA1J9R0wYBiM14H4Rl5OPvj72ZI2YKPeAY6Ryasd9V6RROxGiKNHTVQXTwMEp6giwEB6hyXbBpLlYI6/z4ItfaDUCqEVBoSXCqDCQh2LBcWgQgqHm2bsVCCJ/VEchb8b2gKG8SUirBChBipi2QTM95IOCAhRRUBiWBQqgp00Y475nYGhCY3gJoAK05rwBElTLqAiQwZjeyXjuh9SObkCYwIueBQOszUYz60ZeOoyikyYWaJvMUwB9NXZwpyGbbEMCMsMJT2gBfZb3wAIMx62FoO0y8datReAINmdeXnmj+UyBWisI430SbxxFvDbTGoEcsXJnkqwMYoNN3P0n7ghkY4SU/R70YI9rqtAEoAbi6lFQUAh1IIEZE5LsqvsxdqtcDDHA3LtjuS21zr/G+Ouiss5d3Q/Usu6S4RtmBaCBAu9xTQclJCRrbizB8mLtdorG+zRdibC+Dpsv36bAFPbldyZxyNAxSo3vT9Xr1/OHP7s0PbKDDBOApewGYpzNgCbBuGKUHjAulUZKMfMO31IAh9H9hD1cLRRg/YPA1nEYFepxsaQiMKOBlMwjOgLqNf16n7aNCirBdAAAAAElFTkSuQmCC",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAJ1BMVEX////Y/9D/6K2l8HAvnkR9fX0jaS8XWSsKNRLoIiobKhAGDAQFIAmhOYAlAAABCElEQVR42kXQsUpcURjE8d85+8maVNcykGrZwkJwYSHVKqdIkcdJlyIvkMLCB1I4ha2wkMLOSKrAhnhJp57cm+Im2s2fmWFg0pei8ufrRzWCiu2nC1qmELNKjOFya3W9bhC2a9v1+1bz22/5ZF6sNid1sYo+6lFVPj9KqZNvFBf2cudJHEUN6nfImlZSTROYZp+B3L3Ah/9OQQMpPxeQS1AmHbPlwJ30huE4B0UUqLlRbeq/DtShJ5kdDhDdvvEw/xShDHAVYzRqhpbtRHE63vcEWj23MPbygfveg1tIZ3a8nvv1e7nJrXXjbkrLRRLz86JTZ8s4/dEfvLt7tU/WrtLi5YNWpgX+AjaWVx15BmwqAAAAAElFTkSuQmCC",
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
        "h": 90,
        "path": [[13.0, 86.0], [13.0, 18]],
        "water": [[9, 53], [7, 42], [16, 40], [6, 53], [10, 56], [5, 40], [13, 51], [25, 33], [23, 32], [17, 42], [22, 32], [19, 19], [7, 41], [15, 52], [9, 36], [2, 48], [15, 50], [17, 53], [12, 26], [23, 21], [17, 26], [4, 52], [14, 52], [9, 34], [19, 48], [8, 58], [2, 56], [15, 47], [14, 45], [23, 20], [9, 38], [9, 43], [17, 50], [20, 16], [21, 43], [21, 36], [11, 59], [12, 32], [19, 15], [3, 58]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAABaBAMAAABUPFuRAAAAJ1BMVEX////Y/9D/6K3ZwIql8HAvnkQcb+DoIipfWjwjaS8XWSsKNRIFIAlRtHIQAAAB+0lEQVR42nWUPW4UQRCFv6rtsfASTDUSnAFnK3EHUtuBiTeC1Edw6JCUiJXIIBnOgbiGZeFgahJAO0hF0D2zsxZ01E/1897rqRq5XW0AMAdRNmQDECwUrMfAwxxdATggDgqehwwEiAJ99BgIoYLV3BCRb858RN2AShGKm+GGEYKCO+L42BlqYATQjR9JLsB+59mABO3ArgcYUcLbdfx55ZQYvq98XQKxgO8KkAy/W09ikhvXp2dFjiiDsSeVmObwD5uq/Fz7atQAFEOAXLrg707PeGYApsCvahBX5P1KcuVTi08bZEKLZyl183HNANspswdOugK+KmznUCi8eDtWNKrh0jEz2KKpMjBbJ9HKjwUaoltkLk6jxBf+HbtQG5cMC0eN6UEIeFrkXZLigAJ9OoOToy5xxHdhSyS+QM2xsnikc4EuHntgNbE3L/l/HZCPUK+LlnLINHIsv6bjeriHka7soQMabHDU/Pms2tSp7ocj9ihIJgc2KBZliZAhEi5AE9V7bicxZKV/KGWeCa3PbFjPfepG4NxgANMRaOy1E9i1AlzeVeHpCogydr9RMeGENSICKe62wA6CG9QA1kKUmVjvYBdgAgmzz9J6WRIFJ/xN+asojvGTLdyUHfNqsMyuCUg8AZRgaCFKnUO4IXIz7YrsiRZAw4WA3T3AXz8SsIvi5qRYAAAAAElFTkSuQmCC",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAKlBMVEX////Y/9D/6K2l8HDZwIovnkQcb+BfWjwjaS8XWSsKNRLoIioFIAkEJAyIROK7AAAA9klEQVR42jXOMYoUURRG4W/uvAnMegEil2oQTBR0Ax1MMpmJuSbuwNzYVdRCDAYXIBMYGRSXBuMxEYbq8ZXBa+PD/59z8fHa/fIG0UWzuWLKToTsL9NCZnRFpXKsi5+/v9/vx0So3eV0+vAtEdxZ+mnt/G13Xkf/TMmKkP1h9x4lusr9nkRDnVCsEdLVDmmOroKBIlN/CrFqJXrRdIJnbsEsJuCQK7Go/3shp6GbCcf+yHgPvW7HMcFju9b7IDImh5wRaV4XWWfC19NxhVbT4fmftzegWdriyci4fBebfPXp19mT2wgSga1efDkXKNsgGcQPNSP8AzZMXt6gOuEpAAAAAElFTkSuQmCC",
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
        "h": 88,
        "path": [[13.0, 84.0], [13.0, 18]],
        "water": [[0, 5], [0, 22]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAABYBAMAAAAZ9PqaAAAAJ1BMVEX/////6K3Y/9Cl8HAvnkRfWjwcb+AXWSsPRx0KNRLoIioFIAkEGAo2lLBzAAACtElEQVR42jWTMW8dVRCFv3veKtwmYZ8JyNV68gqEoMBVKgpH8DvQVoHSokCvvDLNo6F/UGBR5S9EAuEuFWBRWQi9TLYCpMhrkKyrxJql2GS60UjnjGa+kx4+/AU4OOetMG+YjCGeQeCI5ARKy1FIoMEI7DAIQXReEQ6IiT+hhMtuEMEtSoFuaCQgVo+mPRxCt6Ds/CqwACEVJrBZJYIyst8DCIAfxQlcrhb3D/49+ODJ329/dXZU/xJ74ZeMGWASYGfUJdQWETgApaRZ5Qi+/oIixEhJwE9r61jcf6N+dOfXSS8/eznm2a9dcBMVBLncA/iZkoQKfgSQ1ycNUTcAPNjvsyZyBdLdw0xpEmD/cPeB14x6KhcpkbGKJiilbSnmjxBkCtwcy1xKcGoN5F1PaAT/HDjTBnSbMvsFSFgpFZiAEAMUAzAQoVocPpZjgshwRCBzCVFoPiGiJz124yJfsoRpoZa+BxJM/3XCqoq1wNU3Ek7QMzG1dSf28w8U2ssrKyZcO0Ratl5cEIUvAQqk7X6f12yO9655fyfLlAxELp/SOFALbwKQHnvNtZT3fr+jqBIZyH6bgLRVrIFcxlYhMNi8wiN9F3aRQYG5KSBjhOG4wGFY4dhKDYBihz0dYkY5gIEAdUaAceOwahzABgBcAvAA4FoAMiy1UNQBMcjvtSKn7WrH65Jsh2FzF3Lh5pqfJAKcAEZHCGTQPQVkHXRunE8C4SY3X7UEyGesZxsxZ9RIGPNdTK72cDAZIA9oh87lOCGMq86RCQz9NuJryQM84sX31BxChuCUwzmNTjDB8DqNqxXQ5VoazNmR6P3VTIieEU4k6Cx4h4lNNDHIJZ7PW6+iI+I5MArtcDR9e8rhtkPCCIA/OJaCAV7QA/21oANIvItK2prDNKYPz0ltgwOLJc9SO9r/GEczlKqpv5oAAAAASUVORK5CYII=",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAJ1BMVEX/////6K3Y/9Cl8HAvnkQcb+BfWjwXWSsPRx0KNRLoIioFIAkEGApjhUQCAAAA80lEQVR42j2QsUrEQBCGv0yWu23EcFYihuVaXyKIr2ArESxslSusNHZ2tldYiM9x7+CVVjJgIVZGC4mFE4vdvfLjn+8fZopjYPH8VbE6CgLQlyBnKwRg9lNh2jwIgHkCTBoB4OZiZF07B9DvfRD+NDp009N1SYSX9oBRyIlfVpbhdnJefmbAd7azH8ED1G8pcYcEDRGGwuaQnWF2omyWXgMEB+CvfIegDoA7gqalDtCwKcBoJcSzmTueTDWCGq9pTKgN+giGCmyTnHAfKL+zw4Bt5epWoUgFv49L0g9MaOkMcQC1Ti8xTIAGeDcYBUCFXYTwD5AuSdzJXgAVAAAAAElFTkSuQmCC",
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
        "h": 75,
        "path": [[13.0, 71.0], [13.0, 18]],
        "water": [],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAABLBAMAAACctoqvAAAAIVBMVEX////Y/9D/6K2l8HAvnkR9fX0XWSsPRx3oIioKNRIFIAl0EXK/AAAB0klEQVR42m3SPW4cRxAF4K9rhgYUCOy9wWoFOBFgjCAod+DUABPlCn0LK9QVrIi5kk0c6ggkFspJji/gbQIOBK522sH8YAC7o37o6nqvXr30R3p+YHiEph1642k6N20PzX37c/ZFS2w3x1f/ZIX2ZaXc2xWIS8P9HX2G9u+xy/AoEXPLB5fEbredcOlEmu42CH04H3DUiPNwfz6cbw5bdDHVnSWawKEei31FQPH9l5M8oeXM6LO/yoi6DDebVWVxk0TQJA32VeTt0qMXJZDhimCnWzOcmgQnIkn2Y/EgqvpWl5PzxVhZTk3K+NwHmqv9/I9U/QoX77RJHb6CQyceqruZrovCoq0EmkVJ5NXoKdJms4Aa9VhiUl3XLnXEoKa5jRbVm9OfV/N885q2QlK5uDrtEer0cpq93o4TpNSullD/s5U5FF4Qk7WwSa1hrro8iuJ24i5ya6f/aRqoBLYHyHXF7nGzZq/H8W2kyIhFzEHObaaMLRXx2pI04phNUntCmY0YCOlyVtqnmJtgqJHrMmG9jd/SkvNSw+/ntRPf1r58eNb7tOzsk7una354z1Fbh//J9dM1RJ7YnsiizPm4RuRmyWrSlvUqgvLjCiU+vh9B/hcUdZg1ldxBqgAAAABJRU5ErkJggg==",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgBAMAAAD6cKULAAAAMFBMVEX////Y/9Cl8HD/6K3ZwIovnkR9fX2aWkhfWjwjaS8cb+AXWSsPRx3oIioKNRIFIAlLUl7nAAABEElEQVR42i3QrW4VURiF4Wd/e6BBtN2lqSKEoRiCmgSNqMCfSziXUIeuIcH1ErgEboCklvCTcSgOkyBwdB8BrTmzK4Zl35W8Kyt9rqmI9xdfpl6QT/t53fR0/fGfDXMiv+p8zMPB6BBiUuZPb8+2A1cBxtvDbCeo9hgToicMj+eGQOktiWR28ytfWkirjww3EyIz1t6DNBCtMONJ3ghVyeBUHBXaOclLcX1ltvf7fPGcqVwuntL8VxDVBnqJ0JuQtJ1IS6WlknWt6+9B29rk76vbF65tC8+DpyyLjuOfh2Z8866GUp9NaCOxrn54vWJHWCv8xRtBqSesKKWj2udDq9u2nLg/SuWn7j6MDsrXdHQHWC1Y38wwrI8AAAAASUVORK5CYII=",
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
        "h": 95,
        "path": [[13.0, 91.0], [13.0, 18]],
        "water": [[16, 57], [12, 67], [9, 60], [12, 56], [8, 51], [15, 57], [11, 84], [8, 55], [6, 79], [10, 49], [0, 75], [9, 84], [11, 56], [14, 69], [4, 81], [12, 68], [9, 58], [2, 83], [1, 67], [1, 65], [2, 87], [3, 51], [10, 48], [13, 76], [13, 61], [9, 75], [4, 77], [2, 58], [0, 86], [9, 50], [3, 59], [8, 76], [7, 79], [12, 51], [5, 52], [5, 44], [9, 67], [9, 76], [12, 69], [13, 57]],
        "image": "iVBORw0KGgoAAAANSUhEUgAAABoAAABfBAMAAAAE8coiAAAALVBMVEX////Y/9Cl8HD/6K3ZwIp9fX0vnkQcb+BuX0tXSjroIionRhoPRx0KNRIFIAmcuFeyAAACCUlEQVR42l2UsW7UQBCGv5lzTkLR4TUtzQEvcAUPcBI8QCoaCo6ngAfgAdJSIUSXKhJlUtwDIOSC9pRrkUI8VqSgXJIbivXaa9x9+md2Zv7ZtbxdiRM/CfKj6alCqUIHOJoEAFMaOlFADZMkoeD0mRpiDBBABdyqADiuAOy+BgSQ87I9AabvWgd12SUVlO7EnQNyJidwTrE8OAIFuGf/KdYDWAPru0TAx07rhrifVqCwYgkUNSFG1ij8NVC4eSji6IICjx4APmNBwXfHS1h+wUWB1bdfXZ0CuJnyGo7AFPCj4+QEgE+B074zyzV8lRMjjSmsADnrloUb0mluAK5bbuO2AIo/v9d8AKwEtCKL1Ys1HPcVHGJmrLcYVZ+Me1mMaMJBnfX5cjmrB5pjs4EkYHUisaZilmiOIG1y0MC6GRTaIFcuSdtfkK5CXA/t2DPZZuTR4J4eb4c8jDLL89Jyskm+BwPp8+JV7rWwH22s/GkDVQQf8hoC1pOE5xKGPCMMkT6+BUEGUtq8T56MIi1kJCNfSv6baHAisBg5kUcGY7hnWICBwjWkV4xYfOFZ7cz5AMz76nMZNIk/iKIvV4X4coBykp8iIFBqcpMS2SZtQWDfKEgFDWp+QQHIsxdvXs292XxXmHN9w3u4urxVaOEp+GW9pgAXOD20+hAKEIfDZmP33b/nwXwjsoZ/D3yptoME6ugAAAAASUVORK5CYII=",
        "map": "iVBORw0KGgoAAAANSUhEUgAAABgAAAAgCAMAAAA/gEgKAAAAOVBMVEX////Y/9D/6K2l8HDZwIp9fX0vnkQcb+CaWkhuX0sjaS8XWSvoIipXSjonRhoPRx0KNRIEJAwFIAlg6rgBAAAA5klEQVR42nWRAZOEIAiFvTSNOHjt/v8fe0Laads60zS+D5AHoQgRiajquupwQqky0bY2GQMQoXUFMALmYPE1GkOw6RysjpBf8ynuzA5Ets3lHMNv/e+7EVgGeUKOMWQHzPrSQN6VtbvEsHit+lVQ1VL8kbzEPPiQqpfiKcgdwHyUC+gFKmlAzo4HNw3Uk5LOs/on30Dz/wRIP7pqvXWQ7oC+gEKPb7hP4BloBzwDOTcM8A2QA/gG75XefK5wAqI4TN+Bu0G8YfGfzo+jD36c1Y8e9DhEqKTU1zJPN6WLTMDW2MlscCB/dt0fPrXq+XQAAAAASUVORK5CYII=",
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
