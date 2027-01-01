local x, y, angle, hits, tick, dead = 300, 300, 0, 0, 0, 0
local W, H

local function play(f)
  SKIN:Bang('Play', SKIN:GetVariable('CURRENTPATH') .. f)
end

function Initialize()
  math.randomseed(os.time())
  W = tonumber(SKIN:GetVariable('SCREENAREAWIDTH'))
  H = tonumber(SKIN:GetVariable('SCREENAREAHEIGHT'))
  x, y = math.random(100, W - 100), math.random(100, H - 100)
  angle = math.random() * 6.283
end

function Poke()
  if dead > 0 then return end
  hits = hits + 1
  if hits < 3 then
    play('squeak.wav')
  else
    play(math.random(2) == 1 and 'splat.wav' or 'splat2.wav')
    dead = 160 -- 8 seconds until a new one appears
    SKIN:Bang('!SetOption', 'Blood', 'X', math.floor(x - 80))
    SKIN:Bang('!SetOption', 'Blood', 'Y', math.floor(y - 80))
    SKIN:Bang('!UpdateMeter', 'Blood')
    SKIN:Bang('!ShowMeter', 'Blood')
    SKIN:Bang('!HideMeter', 'Bug')
    SKIN:Bang('!Redraw')
  end
end

function Update()
  if dead > 0 then
    dead = dead - 1
    if dead == 0 then
      hits = 0
      Initialize()
      SKIN:Bang('!HideMeter', 'Blood')
      SKIN:Bang('!ShowMeter', 'Bug')
    end
    return
  end
  tick = tick + 1
  angle = angle + (math.random() - 0.5) * 0.3
  x, y = x + math.cos(angle) * 3, y + math.sin(angle) * 3
  if x < 60 or x > W - 60 or y < 60 or y > H - 60 then
    angle = math.atan2(H / 2 - y, W / 2 - x)
  end
  SKIN:Bang('!SetOption', 'Bug', 'ImageName', SKIN:GetVariable('CURRENTPATH') .. 'bug' .. (math.floor(tick / 2) % 8) .. '.png')
  SKIN:Bang('!SetOption', 'Bug', 'ImageRotate', math.floor(math.deg(angle) + 90))
  SKIN:Bang('!SetOption', 'Bug', 'X', math.floor(x - 48))
  SKIN:Bang('!SetOption', 'Bug', 'Y', math.floor(y - 48))
  SKIN:Bang('!UpdateMeter', 'Bug')
  SKIN:Bang('!Redraw')
end
