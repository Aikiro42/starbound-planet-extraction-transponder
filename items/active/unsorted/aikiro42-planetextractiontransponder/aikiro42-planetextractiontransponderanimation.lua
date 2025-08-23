---@diagnostic disable: lowercase-global, undefined-global

require "/scripts/vec2.lua"

function init()
  self.pulseTimer = 0
  self.pulseTime = 0.5
end

function update(dt)
  localAnimator.clearDrawables()
  localAnimator.clearLightSources()

  -- extraction coordinates

  -- from activeitem
  local activeDistance = animationConfig.animationParameter("activeDistance", 0)
  local extractionPoint = animationConfig.animationParameter("extractionPoint")
  local extractionCountdown = animationConfig.animationParameter("extractionCountdown", -1)
  local playerPos = activeItemAnimation.ownerPosition()

  -- constants
  local compassDistance = 5.5
  local distanceTextOffset = -1
  local distanceTextSize = 0.5

  local circleRenderDistance = 50
  local circleSegments = 16

  local countdownOffset = 2
  local countdownSize = 1

  self.pulseTimer = self.pulseTimer - dt
  if self.pulseTimer < 0 then
    self.pulseTimer = self.pulseTime
  end

  -- extraction location ui
  if extractionPoint then
    local extractionVector = world.distance(extractionPoint, playerPos)
    local extractionDistance = vec2.mag(extractionVector)

    -- draw compass if farther than active distance
    if extractionDistance > activeDistance + compassDistance then
      
      local extractionNormal = vec2.norm(extractionVector)
      local arrowAngle = vec2.angle(extractionNormal)
      local arrowPos = vec2.add(playerPos, vec2.mul(extractionNormal, compassDistance))
      local textPos = vec2.add(playerPos, vec2.mul(extractionNormal, compassDistance + distanceTextOffset))

      -- arrow
      localAnimator.addDrawable({
        image="/items/active/unsorted/aikiro42-planetextractiontransponder/aikiro42-pet-compass-arrow.png"
        .. "?fade=FFAA00=1",
        position=arrowPos,
        rotation=arrowAngle,
        fullbright=true,
        centered=true
      }, "Overlay")

      -- magnitude text
      localAnimator.spawnParticle({
        type = "text",
        text= "^shadow;" .. math.ceil(extractionDistance),
        color = {255,170,0},
        size = distanceTextSize,
        fullbright = true,
        flippable = false,
        layer = "front"
      }, textPos)

    end

    if extractionDistance < circleRenderDistance then
      -- draw circle around extraction point
      local segment = 2 * math.pi / circleSegments
      for i=1,circleSegments do
        local theta_i = (i-1) * segment
        local theta_o = i * segment
        local areaLine = {
          vec2.add({math.cos(theta_i)*activeDistance, math.sin(theta_i)*activeDistance}, extractionPoint),
          vec2.add({math.cos(theta_o)*activeDistance, math.sin(theta_o)*activeDistance}, extractionPoint)
        }
        localAnimator.addDrawable({
          line = areaLine,
          width = 0.5,
          fullbright = true,
          color = "#FFAA0077"
        }, "Overlay")
      end

    end

    local extractTextPos = vec2.add(playerPos, {0, countdownOffset})

    -- extraction countdown ui
    if extractionCountdown > 0 then

      -- magnitude text
      localAnimator.spawnParticle({
        type = "text",
        text= "^shadow;" .. "Extracting...",
        color = {170,255,0,255},
        size = 0.5,
        fullbright = true,
        flippable = false,
        layer = "front"
      }, vec2.add(extractTextPos, {0, countdownSize + 0.5}))

      localAnimator.spawnParticle({
        type = "text",
        text= "^shadow;" .. string.format("%.2f", extractionCountdown),
        color = {170,255,0,255},
        size = countdownSize,
        fullbright = true,
        flippable = false,
        layer = "front"
      }, extractTextPos)

    elseif extractionDistance < activeDistance then
      
      localAnimator.spawnParticle({
        type = "text",
        text= "^shadow;" .. "Can extract!",
        color = {170,255,0, math.floor(255 * self.pulseTimer/self.pulseTime)},
        size = 0.5,
        fullbright = true,
        flippable = false,
        layer = "front"
      }, extractTextPos)

    end


  end

end