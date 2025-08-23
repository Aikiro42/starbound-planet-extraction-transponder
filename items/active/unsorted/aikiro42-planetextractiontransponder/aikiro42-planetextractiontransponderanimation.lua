---@diagnostic disable: lowercase-global, undefined-global

require "/scripts/vec2.lua"

function init()
end

function update(dt)
  localAnimator.clearDrawables()
  localAnimator.clearLightSources()

  -- extraction coordinates

  local extAreaDistance = animationConfig.animationParameter("extractionDistance", 0)
  local extractionPoints = animationConfig.animationParameter("extractionPoints", {})
  local nearestExtraction = animationConfig.animationParameter("nearestExtraction", nil)
  local playerPos = activeItemAnimation.ownerPosition()
  
  for _, extractionPoint in ipairs(extractionPoints) do

    local extDistance = world.distance(extractionPoint, playerPos)
    local extMag = vec2.mag(extDistance)

    if extMag > extAreaDistance + 5.5 then
      
      local isNearest = (nearestExtraction and vec2.eq(extractionPoint, nearestExtraction))

      local extNorm = vec2.norm(extDistance)
      local arrowAngle = vec2.angle(extNorm)
      local arrowPos = vec2.add(playerPos, vec2.mul(extNorm, isNearest and 5.5 or 3))
      local textPos = vec2.add(playerPos, vec2.mul(extNorm, isNearest and 4.5 or 2))


      localAnimator.addDrawable({
        image="/items/active/unsorted/aikiro42-planetextractiontransponder/aikiro42-pet-compass-arrow.png"
        .. (isNearest and "?fade=FFAA00=1" or ""),
        position=arrowPos,
        rotation=arrowAngle,
        fullbright=true,
        centered=true
      }, "Overlay")

      localAnimator.spawnParticle({
        type = "text",
        text= "^shadow;" .. math.ceil(extMag),
        color = isNearest and {255,170,0} or "white",
        size = isNearest and 0.5 or 0.3,
        fullbright = true,
        flippable = false,
        layer = "front"
      }, textPos)

    end

  end

  local circleSegments = 16

  if nearestExtraction then
    for i=1,circleSegments do
      local theta_i = (i-1)*2*math.pi/circleSegments
      local theta_o = i*2*math.pi/circleSegments
      local areaLine = {
        vec2.add({math.cos(theta_i)*extAreaDistance, math.sin(theta_i)*extAreaDistance}, nearestExtraction),
        vec2.add({math.cos(theta_o)*extAreaDistance, math.sin(theta_o)*extAreaDistance}, nearestExtraction)
      }
      localAnimator.addDrawable({
        line = areaLine,
        width = 1,
        fullbright = true,
        color = "#FFAA0077"
      }, "Overlay")
    end
  end


end