settings = {}

--> Brown
settings.colorDead = {40/255, 22/255, 13/255}
settings.colorAlive = {255/255, 200/255, 113/255}

--> Black & White
--settings.colorDead = {0,0,0}
--settings.colorAlive = {1,1,1}

settings.playing = false
settings.showCount = false
settings.calculateAverage = false
settings.march = true
settings.interpolate = true

settings.maxWait = 1
settings.resetWait = 0.5
settings.wait = settings.resetWait
settings.sensitivity = 0.025

settings.brush = 0

return settings