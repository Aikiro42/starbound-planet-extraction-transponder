---@diagnostic disable: undefined-global, lowercase-global

require "/scripts/vec2.lua"
require "/scripts/util.lua"

function init()

  self.__debug__ = false
  
  activeItem.setTwoHandedGrip(false)
  
  -- Obtain config parameters
  self.extractionTime = config.getParameter("extractionTime", 10)
  self.activeDistance = config.getParameter("activeDistance", 10)
  self.extractionPointParameters = config.getParameter("extractionPointParameters", {
    distance = {100, 300}
  })

  -- Obtain instance values
  self.worldID = config.getParameter("worldID")
  self.extractionPoint = config.getParameter("extractionPoint")

  -- Clear saved worldID if in unknown planet
  -- Clear extraction point oly if in different planet
  if world.type() == "unknown" then
    self.worldID = nil
    self.extractionPoint = nil
  elseif player.worldId() ~= self.worldID then
    self.worldID = player.worldId()
    self.extractionPoint = nil
  end

  activeItem.setInstanceValue("worldID", self.worldID)
  activeItem.setInstanceValue("extractionPoint", self.extractionPoint)

  sb.logInfo("Spawn Position: " .. sb.printJson(mcontroller.position(), 1))
  sb.logInfo("Extraction Point: " .. sb.printJson(self.extractionPoint, 1))
  

  -- Set constant animation variables
  activeItem.setScriptedAnimationParameter("activeDistance", self.activeDistance)

  -- Set other animation variables
  activeItem.setScriptedAnimationParameter("extractionPoint", self.extractionPoint)

  -- Global Variables
  self.prevSecond = -1
  self.extractionCountdown = -1
  self.pingSoundTime = 10
  self.pingSoundTimer = 10

end

function update(dt)  

  updateAim()


  if self.extractionPoint then
    
    -- world.debugLine(mcontroller.position(), self.extractionPoint, isNearExtractionPoint() and "green" or "red")
    
    -- play ping sound
    updatePingSoundTime()
    self.pingSoundTimer = math.min(self.pingSoundTime, self.pingSoundTimer - dt)
    if self.pingSoundTimer <= 0 then
      animator.playSound(isNearExtractionPoint() and "closePing" or "ping")
      self.pingSoundTimer = self.pingSoundTime
    end

  end


  -- while extracting,
  if self.extractionCountdown >= 0 then
    
    -- cancel extraction if player leaves extraction zone
    if not isNearExtractionPoint() then
      self.extractionCountdown = -1
      activeItem.setScriptedAnimationParameter("extractionCountdown", self.extractionCountdown)
      animator.playSound("error")
    else  -- countdown while near extraction zone
      self.extractionCountdown = self.extractionCountdown - dt
      activeItem.setScriptedAnimationParameter("extractionCountdown", self.extractionCountdown)
      if self.prevSecond > self.extractionCountdown then
        self.prevSecond = math.floor(self.extractionCountdown)
        animator.playSound("beep")
      end
      -- escape the planet!
      if self.extractionCountdown <= 0 then
        player.warp("OwnShip", "beam")
      end

    end
  end
end

function uninit()
  activeItem.setScriptedAnimationParameter("extractionPoints", {nil})
end

function updatePingSoundTime()
  local nearestMag = world.magnitude(mcontroller.position(), self.extractionPoint)
  self.pingSoundTime = math.max(0.1, 0.01 * math.max(nearestMag, self.activeDistance))
end

function updateAim()
  local playerPos = mcontroller.position()
  local aimPos = activeItem.ownerAimPosition()
  local aimDirection = aimPos[1] < playerPos[1] and -1 or 1
  activeItem.setFacingDirection(aimDirection)

  local aimAdd = 0
  if aimDirection == -1 then
    aimAdd = math.pi
  end

  local aim = activeItem.aimAngle(0, aimPos) + aimAdd

  activeItem.setArmAngle(aim * aimDirection)
end

function activate(fireMode, shiftHeld)
  -- can only activate if not currently extracting
  if self.extractionCountdown < 0 then
    if fireMode == "primary" then
      -- if the player is within X blocks of an extraction point,
      if isNearExtractionPoint() then
        animator.playSound("startExtract")
        self.extractionCountdown = self.extractionTime
        self.prevSecond = math.floor(self.extractionCountdown)
      else
        animator.playSound("error")
      end
    elseif fireMode == "alt" then
      if world.type() ~= "unknown" then
        animator.playSound("genExtract")
        self.worldID = player.worldId()
        self.extractionPoint = generateExtractionPoint()
        activeItem.setInstanceValue("extractionPoint", self.worldID)
        activeItem.setInstanceValue("extractionPoint", self.extractionPoint)
        activeItem.setScriptedAnimationParameter("extractionPoint", self.extractionPoint)
      else
        animator.playSound("error")
      end
    else
      animator.playSound("error")
    end

  else
    animator.playSound("error")
  end

end

--[[
Generates an extraction point by adding a randomized vector to the player's
current position.
--]]
function generateExtractionPoint()

  if self.__debug__ then
    return vec2.add(mcontroller.position(), {100, 0})
  end
  
  local pos = mcontroller.position()
  local worldSize = world.size()

  -- generate extraction point
  local randNorm = vec2.rotate({1, 0}, sb.nrand(2*math.pi, 0))
  local extrDistRange = self.extractionPointParameters.distance[2] - self.extractionPointParameters.distance[1]
  local randExtAdd = vec2.add(
    vec2.mul(randNorm, self.extractionPointParameters.distance[1]),
    vec2.mul(randNorm, math.abs(sb.nrand(extrDistRange, 0)))
  )
  local extraction = vec2.add(pos, randExtAdd)

  -- make sure extraction point is within world range
  extraction[2] = util.clamp(extraction[2], 0, worldSize[2])

  return extraction
end

--[[
Checks if player is within the generated extraction point's activatable distance
--]]
function isNearExtractionPoint()
  if not self.extractionPoint then
    return false
  end
  return world.magnitude(mcontroller.position(), self.extractionPoint) < self.activeDistance
end