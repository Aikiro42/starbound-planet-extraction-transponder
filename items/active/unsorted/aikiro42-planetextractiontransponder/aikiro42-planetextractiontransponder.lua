---@diagnostic disable: undefined-global, lowercase-global
function init()
  -- if player is on a planet/on the same planet,
  -- save a random number of planet coordinates (extractionPoint) into its state
  self.extractionCountdown = -1
  self.extractionTime = config.getParameter("extractionTime", 10)
  self.extractionDistance = config.getParameter("extractionDistance", 10)
  self.extractionPointCount = config.getParameter("extractionPointCount", 3)

  self.worldID = config.getParameter("worldID", -1)
  self.extractionPoints = config.getParameter("extractionPoints", {nil})

  if self.worldID == -1 and world.type() ~= "unknown" then
    self.worldID = player.worldId()
    self.extractionPoints = {nil}

    for _=1, self.extractionPointCount do
      table.insert(self.extractionPoints, generateExtractionPoint())
    end
    
  elseif world.type() == "unknown" then
    self.worldID = -1
  end
  
  activeItem.setInstanceValue("worldID", self.worldID)
  activeItem.setInstanceValue("extractionPoints", self.extractionPoints)

  sb.logInfo("Spawn Position: " .. sb.printJson(mcontroller.position(), 1))
  sb.logInfo("Extraction Points: " .. sb.printJson(self.extractionPoints, 1))
  
  self.prevSecond = -1

  self.pingSoundTime = 10
  self.pingSoundTimer = 10

  self.spawnExtractionTimer = 1

end

function update(dt)

  if self.worldID == -1 then return end

  if self.spawnExtractionTimer > 0 then
    self.spawnExtractionTimer = self.spawnExtractionTimer - dt
    if self.spawnExtractionTimer <= 0 then
      -- table.insert(self.extractionPoints, mcontroller.position())
      activeItem.setScriptedAnimationParameter("extractionPoints", self.extractionPoints)
      activeItem.setScriptedAnimationParameter("extractionDistance", self.extractionDistance)
    end
  end
  

  -- draw the arrows leading to each extraction point
  -- if the player is within X units of an extraction point,
  -- draw the extraction point area
  for _, extractionPoint in ipairs(self.extractionPoints) do
    world.debugLine(mcontroller.position(), extractionPoint, "magenta")
  end

  local nearest = getNearestExtractionPoint()
  activeItem.setScriptedAnimationParameter("nearestExtraction", nearest)

  -- world.debugLine(mcontroller.position(), nearest, (isNearExtractionPoint(nearest) and "yellow" or "cyan"))
  

  updatePingSoundTime()
  self.pingSoundTimer = math.min(self.pingSoundTime, self.pingSoundTimer - dt)
  if self.pingSoundTimer <= 0 then
    animator.playSound(isNearExtractionPoint() and "closePing" or "ping")
    self.pingSoundTimer = self.pingSoundTime
  end

  -- extraction logic
  if self.extractionCountdown >= 0 then
    
    if not isNearExtractionPoint() then  -- cancel extraction
      self.extractionCountdown = -1
      animator.playSound("error")
    else  -- countdown while near extraction point
      self.extractionCountdown = self.extractionCountdown - dt
      
      if self.prevSecond > self.extractionCountdown then
        self.prevSecond = math.floor(self.extractionCountdown)
        animator.playSound("beep")
      end
      
      if self.extractionCountdown <= 0 then
        -- player.warp("OwnShip", "beam")
      end

    end
  end
end

function uninit()
  activeItem.setScriptedAnimationParameter("extractionPoints", {nil})
end

function updatePingSoundTime()
  local nearestMag = world.magnitude(mcontroller.position(), getNearestExtractionPoint())
  self.pingSoundTime = math.max(0.1, 0.01 * nearestMag)
end

function activate(fireMode, shiftHeld)
  if fireMode == "primary" then
    sb.logInfo("primary")
  else
    sb.logInfo("alt")
  end
  -- if the player is within X blocks of an extraction point,
  if isNearExtractionPoint() and self.extractionCountdown < 0 then
    animator.playSound("startExtract")
    self.extractionCountdown = self.extractionTime
    self.prevSecond = math.floor(self.extractionCountdown)
  else
    animator.playSound("error")
  end
end

function generateExtractionPoint()
  local pos = mcontroller.position()
  local worldSize = world.size()
  local ysub = math.abs(sb.nrand(pos[2], 0))
  local xCoord = sb.nrand(worldSize[1]/2, pos[1])
  local yCoord = pos[2] - ysub
  return world.xwrap({xCoord, yCoord})
end

function isNearExtractionPoint(extractionPos)
  
  local pos = mcontroller.position()
  
  if extractionPos then
    if world.magnitude(pos, extractionPos) < self.extractionDistance then
      return true
    else
      return false
    end
  end

  for _, extractionPoint in ipairs(self.extractionPoints) do
    if world.magnitude(pos, extractionPoint) < self.extractionDistance then
      return true
    end
  end
  return false
end

function getNearestExtractionPoint()
  
  local pos = mcontroller.position()
  local nearest = nil
  local magnitude = nil

  for _, extractionPoint in ipairs(self.extractionPoints) do
    local current_magnitude = world.magnitude(pos, extractionPoint)
    if not nearest or current_magnitude < magnitude then
      nearest = extractionPoint
      magnitude = current_magnitude
    end
  end
  return nearest
end