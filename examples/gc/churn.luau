--!strict

function simulate_frame(frame: number): number
    local acc = 0
    -- Allocate temporary tables and strings each frame
    for i = 1, 2000 do
        local temp = {
            id = i,
            label = `entity_{frame}_{i}`,
            pos = vector.create(i * 0.1, frame * 0.5, 0),
        }
        acc += temp.id
    end
    return acc
end

