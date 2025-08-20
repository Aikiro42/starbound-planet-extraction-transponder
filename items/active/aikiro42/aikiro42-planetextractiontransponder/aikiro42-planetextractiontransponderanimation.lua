---@diagnostic disable: lowercase-global, undefined-global

require "/scripts/vec2.lua"

function init()
end

function update(dt)
  localAnimator.clearDrawables()
  localAnimator.clearLightSources()

  local extractionPoints = animationConfig.animationParameter("extractionPoints", {})

  local playerPos = activeItemAnimation.ownerPosition()
  
  for _, extractionPoint in ipairs(extractionPoints) do

    local extNorm = vec2.norm(world.distance(extractionPoint, playerPos))
    local arrowAngle = vec2.angle(extNorm)
    local arrowPos = vec2.add(playerPos, vec2.mul(extNorm, 2))

    sb.logInfo(sb.printJson(extNorm))

    localAnimator.addDrawable({
      image="/items/active/aikiro42/aikiro42-planetextractiontransponder/aikiro42-pet-compass-arrow.png",
      position=arrowPos,
      rotation=arrowAngle,
      fullbright=true,
      centered=true
    }, "Overlay")

  end
end