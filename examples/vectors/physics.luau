--!strict
--!optimize 2

function step_projectile(pos: vector, vel: vector, gravity: vector, dt: number): (vector, vector)
    local next_vel = vel + gravity * dt
    local next_pos = pos + next_vel * dt

    -- Bounce off the ground plane (y = 0)
    if next_pos.y < 0 then
        next_pos = vector.create(next_pos.x, 0, next_pos.z)
        next_vel = vector.create(next_vel.x * 0.8, -next_vel.y * 0.6, next_vel.z * 0.8)
    end

    return next_pos, next_vel
end

function compute_lighting(normal: vector, light_dir: vector): number
    local n = vector.normalize(normal)
    local l = vector.normalize(light_dir)
    return math.max(0, vector.dot(n, l))
end

