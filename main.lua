function love.load()
   windfield = require "libraries/windfield"
   anim8 = require "libraries/anim8"
   gridModule = require "modules/grid"
   life = require "modules.life"
   settings = require "modules.settings"
   marchingSquares = require "modules.marchingSquares"
   
   love.graphics.setFont(love.graphics.newFont(36))
   WINDOW_X, WINDOW_Y = 640, 360
   love.window.setTitle("Test")
   love.window.setMode(WINDOW_X, WINDOW_Y, {fullscreen = true})
   love.window.setIcon(love.image.newImageData("sprites/Mini DRENICO novo 40x40.png"))

   shader = love.graphics.newShader(require("shaders/shader"))

   holdingClick = false

   local scale = 4
   grid = gridModule.new(scale * 16 + 1, scale * 9 + 1, 0)
   newGrid = life.next(grid)
end


function love.update(dt)
   WINDOW_X, WINDOW_Y = love.window.getMode()
   grid:updateCellSize()

   if settings.playing then

      settings.wait = math.max(settings.wait - dt, 0)
      if settings.wait > 0 then
         return
      end

      settings.wait = settings.resetWait
      grid = newGrid
      newGrid = life.next(grid)

      return
   end

   local mouseX, mouseY = love.mouse.getX(), love.mouse.getY()
   local selectX, selectY = grid:screenToGrid(mouseX, mouseY)

   if not holdingClick then
      settings.brush = 1 - grid[selectX][selectY]
   end

   if love.mouse.isDown(1) then
      holdingClick = true
      grid[selectX][selectY] = settings.brush
      
   else holdingClick = false end
end


function f(t)
   --return 1 - (1 - t)^3     --> Cubic
   --return t                 --> Linear
   return 3 * t^2 - 2 * t^3 --> Smoothstep
end


function love.draw()
   love.graphics.setBackgroundColor(settings.colorDead)

   local mouseX, mouseY = love.mouse.getX(), love.mouse.getY()
   local selectX, selectY = grid:screenToGrid(mouseX, mouseY)
   
   local interpolated = grid
   if settings.interpolate then
      local t = f(1 - settings.wait / settings.resetWait)
      interpolated = grid:interpolate(grid, newGrid, t)
   end

   if settings.march then
      marchingSquares.draw(interpolated, settings.calculateAverage)
   else
      interpolated:draw(settings.colorDead, settings.colorAlive)
   end
   
   love.mouse.setVisible(false)
   if not settings.playing then
      --> Draw cursor as a square
      local brushColor = calculateColor(settings.colorDead, settings.colorAlive, settings.brush)
      local invertedGridColor = calculateColor(settings.colorDead, settings.colorAlive, 1 - grid[selectX][selectY])

      grid:drawCell(selectX, selectY, nil, 1/12, brushColor)

      --[
      --> Draw cursor as a circle
      love.graphics.setColor(invertedGridColor)
      love.graphics.circle("fill", mouseX, mouseY, 4)
      --love.graphics.setColor(fillColor)
      --love.graphics.circle("fill", mouseX, mouseY, 2)
      --]]
   end

end


function love.keypressed(key)
   local windowX, windowY = love.window.getMode()

   if key == "space" then
      settings.playing = not settings.playing
      settings.wait = settings.resetWait

      if not settings.playing then
         grid = newGrid
      end
      newGrid = life.next(grid)
      return
   end

   if key == "right" and not playing then
      grid = newGrid
      newGrid = life.next(grid)
      return
   end

   if key == "c" then
      settings.showCount = not settings.showCount
      return
   end

   if key == "m" then
      settings.march = not settings.march
      return
   end
   
   if key == "i" then
      settings.interpolate = not settings.interpolate
      return
   end

   if key == "a" then
      settings.calculateAverage = not settings.calculateAverage
      return
   end

   if key == "r" then
      settings.playing = false
      settings.wait = settings.resetWait
      grid:fillValue(0)
      newGrid:fillValue(0)
      return
   end
end


function love.wheelmoved(dx, dy)
   local t = settings.wait / settings.resetWait
   settings.resetWait = math.min(math.max(settings.resetWait + dy * settings.sensitivity, 0.01), settings.maxWait)
   settings.wait = settings.resetWait * t
end