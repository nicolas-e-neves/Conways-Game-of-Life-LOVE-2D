marchingSquares = {}
marchingSquares.minDensity = 0.5
marchingSquares.patterns = {
   [0] = {},
   [1] = {0, 0, 0.5, 0, 0, 0.5},
   [2] = {0.5, 0, 1, 0, 1, 0.5},
   [3] = {0, 0, 1, 0, 1, 0.5, 0, 0.5},
   [4] = {0, 0.5, 0, 1, 0.5, 1},
   [5] = {0, 0, 0.5, 0, 0.5, 1, 0, 1},
   [6] = {0.5, 0, 1, 0, 1, 0.5, 0.5, 1, 0, 1, 0, 0.5},
   [7] = {0, 0, 1, 0, 1, 0.5, 0.5, 1, 0, 1},
   [8] = {1, 0.5, 1, 1, 0.5, 1},
   [9] = {0, 0, 0.5, 0, 1, 0.5, 1, 1, 0.5, 1, 0, 0.5},
   [10] = {0.5, 0, 1, 0, 1, 1, 0.5, 1},
   [11] = {0, 0, 1, 0, 1, 1, 0.5, 1, 0, 0.5},
   [12] = {0, 0.5, 1, 0.5, 1, 1, 0, 1},
   [13] = {0, 0, 0.5, 0, 1, 0.5, 1, 1, 0, 1},
   [14] = {0.5, 0, 1, 0, 1, 1, 0, 1, 0, 0.5},
   [15] = {0, 0, 1, 0, 1, 1, 0, 1}
}


function inverseLerp(a, b, r)
   return (b - r) / (b - a)
end

function lerp(a, b, t)
   return a + (b - a) * t
end


function marchingSquares.findPatternIndex(grid, values, calculateAverage)
   local patternIndex = nil
   local averageColor = calculateAverage and 0 or nil
   local zeros = 0
   local ones = 0

   for index, value in ipairs(values) do
      if calculateAverage then
         averageColor = averageColor + value / 4
      end
      if value <= 0 then
         zeros = zeros + 1
      elseif value >= marchingSquares.minDensity then
         ones = ones + 1
      end
   end
   if zeros >= 4 then
      patternIndex = 0
   elseif ones >= 4 then
      patternIndex = 15
   end

   if not patternIndex then
      patternIndex = 0
      for index, value in ipairs(values) do
         if value >= marchingSquares.minDensity then
            patternIndex = patternIndex + 2^(index - 1)
         end
      end
   end

   return patternIndex, averageColor
end


function marchingSquares.patternIndexToPixels(grid, squareX, squareY, patternIndex, interpolate)
   local windowX, windowY = love.window.getMode()
   interpolate = (interpolate == nil)
   
   local gridSizeX = windowX / (grid.columns - 1)
   local gridSizeY = windowY / (grid.rows - 1)

   local cornerX = (squareX - 1) * gridSizeX
   local cornerY = (squareY - 1) * gridSizeY

   local pattern = marchingSquares.patterns[patternIndex]
   local output = {}

   for index = 1, #pattern / 2, 1 do
      local xPercent = pattern[index * 2 - 1]
      local yPercent = pattern[index * 2]
      
      if interpolate and xPercent == 0.5 or yPercent == 0.5 then
         local lerpValues = {
            [1] = {grid[squareX + 1][squareY], grid[squareX][squareY]},
            [2] = {grid[squareX][squareY + 1], grid[squareX][squareY]},
            [4] = {grid[squareX + 1][squareY + 1], grid[squareX + 1][squareY]},
            [5] = {grid[squareX + 1][squareY + 1], grid[squareX][squareY + 1]}
         }
         local lerpIndex = 4 * yPercent + 2 * xPercent
         local abTable = lerpValues[lerpIndex]
      
         local a, b = unpack(abTable)
         local newPercent = inverseLerp(a, b, marchingSquares.minDensity)

         if xPercent == 0.5 then
            xPercent = newPercent
         else
            yPercent = newPercent
         end
      end

      local x = xPercent * gridSizeX + cornerX
      local y = yPercent * gridSizeY + cornerY
      table.insert(output, x)
      table.insert(output, y)
   end
   return output
   --return {patternIndex, patternIndex, patternIndex, patternIndex + 10, patternIndex + 10, patternIndex}
end


function marchingSquares.draw(grid, calculateAverage)
   calculateAverage = not not calculateAverage

   for x = 1, grid.columns do
      for y = 1, grid.rows do
         if x ~= grid.columns and y ~= grid.rows then
            local values = {
               grid[x][y],
               grid[x + 1][y],
               grid[x][y + 1],
               grid[x + 1][y + 1]
            }
            local patternIndex, averageColor = marchingSquares.findPatternIndex(grid, values, calculateAverage)
            local vertices = marchingSquares.patternIndexToPixels(grid, x, y, patternIndex)
            averageColor = averageColor or 1

            if #vertices > 0 then
               local color = calculateColor(settings.colorDead, settings.colorAlive, averageColor)
               love.graphics.setColor(color)
               love.graphics.setColor(color)
               love.graphics.polygon("fill", vertices)
            end
         end

         if settings.showCount then
            grid.drawCount(grid, x, y, settings.colorDead, settings.colorAlive)
         end
      end
   end
end




return marchingSquares