local Vec2 = {}

function Vec2.new(x: number, y: number)
	return { x = x, y = y }
end

function Vec2.length(v: {x: number, y: number}): number
	return math.sqrt(v.x * v.x + v.y * v.y)
end

return Vec2

