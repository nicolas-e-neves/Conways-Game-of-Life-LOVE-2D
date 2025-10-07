local life = {}
life.__index = life


function life.count(grid, x, y)
   local alive = 0
   
   for countX = x - 1, x + 1, 1 do
      for countY = y - 1, y + 1, 1 do
         local newX = ((countX - 1) % grid.columns) + 1
         local newY = ((countY - 1) % grid.rows) + 1
         
         alive = alive + grid[newX][newY]
      end
   end
   alive = alive - grid[x][y]

   return alive
end


function life.next(grid)
   local nextGen = gridModule.new(grid.columns, grid.rows)
   
   for x = 1, grid.columns, 1 do
      for y = 1, grid.rows, 1 do
         local nextValue = 0
         local count = life.count(grid, x, y)

         if grid[x][y] >= 0.5 then --> alive
            if count == 2 or count == 3 then
               nextValue = 1
            end
         else                      --> dead
            if count == 3 then
               nextValue = 1
            end
         end

         nextGen[x][y] = nextValue
      end
   end

   return nextGen
end


return life