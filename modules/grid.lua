local grid = {}
grid.__index = grid


function grid.new(columns, rows, value)
   local self = setmetatable({}, grid)
   self.columns = columns
   self.rows = rows
   grid.updateCellSize(self)

   for x = 1, columns, 1 do
      self[x] = {}

      for y = 1, rows, 1 do
         self[x][y] = value or 0
      end
   end

   return self
end


function grid:updateCellSize()
   local lastSizeX = self.sizeX
   local lastSizeY = self.sizeY

   self.sizeX = WINDOW_X / (self.columns - 1)
   self.sizeY = WINDOW_Y / (self.rows - 1)

   if lastSizeX ~= self.sizeX or lastSizeY ~= self.sizeY then
      love.graphics.setFont(love.graphics.newFont(math.min(self.sizeX, self.sizeY) * 0.5))
   end
end


function grid:fillValue(value)
   for x = 1, self.columns, 1 do
      for y = 1, self.rows, 1 do
         self[x][y] = value
      end
   end
end


function grid:fillRandom(values)
   for x = 1, self.columns, 1 do
      for y = 1, self.rows, 1 do
         if values then
            self[x][y] = values[math.random(1, #values)]
         else
            self[x][y] = math.random()
         end
      end
   end
end


function grid:interpolate(oldGrid, newGrid, t)
   local interpolated = grid.new(self.columns, self.rows)

   for x = 1, self.columns, 1 do
      for y = 1, self.rows, 1 do
         local a = oldGrid[x][y]
         local b = newGrid[x][y]
         interpolated[x][y] = a + (b - a) * t 
      end
   end

   return interpolated
end


function calculateColor(color1, color2, t)
   local color = {}
   color[1] = lerp(color1[1], color2[1], t)
   color[2] = lerp(color1[2], color2[2], t)
   color[3] = lerp(color1[3], color2[3], t)
   return color
end


function grid:screenToGrid(screenX, screenY)
   local gridX = math.max(math.ceil(screenX / self.sizeX + 0.5), 1)
   local gridY = math.max(math.ceil(screenY / self.sizeY + 0.5), 1)

   return gridX, gridY
end


function grid:gridToScreen(x, y)
   local screenX = (x - 1.5) * self.sizeX
   local screenY = (y - 1.5) * self.sizeY

   return screenX, screenY
end


function grid:drawCell(x, y, color, outlineThickness, outlineColor)
   local screenX, screenY = self:gridToScreen(x, y)

   if outlineThickness and outlineColor then
      local lineWidth = lerp(self.sizeX * outlineThickness, self.sizeY * outlineThickness, 0.5)
      love.graphics.setLineWidth(lineWidth)
      love.graphics.setColor(outlineColor)
      love.graphics.rectangle(
         "line",
         screenX + outlineThickness / 2,
         screenY + outlineThickness / 2,
         self.sizeX   - outlineThickness / 2,
         self.sizeY   - outlineThickness / 2
      )
   end

   if not color then return end
   love.graphics.setColor(color)
   love.graphics.rectangle(
      "fill",
      screenX,
      screenY,
      self.sizeX,
      self.sizeY
   )
end


function grid:drawCount(x, y, color1, color2)
   local screenX, screenY = self:gridToScreen(x, y)

   local value = f(self[x][y])
   local count = life.count(self, x, y)

   local textScale = lerp(0.5, 1, count / 8)

   love.graphics.setColor(calculateColor(color1, color2, 1 - value))
   love.graphics.printf(
      tostring(math.floor(count + 0.5)),
      screenX + self.sizeX *  0.5 - textScale * self.sizeX * 0.17,
      screenY + self.sizeY * 0.48 - textScale * self.sizeY * 0.25,
      self.sizeX,
      "left",
      0,
      textScale,
      textScale
   )
end


function grid:draw(color1, color2)
   for x = 1, self.columns, 1 do
      for y = 1, self.rows, 1 do
         local screenX, screenY = self:gridToScreen(x, y)
         local value = self[x][y]

         if value > 0 then
            color1 = color1 or {0,0,0}
            color2 = color2 or {0,0,0}
            local color = calculateColor(color1, color2, value)
            self:drawCell(x, y, color)
         end

         if settings.showCount then
            self:drawCount(x, y, color1, color2)
         end
      end
   end
end


return grid