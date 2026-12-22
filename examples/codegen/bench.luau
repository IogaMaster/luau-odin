--!strict
--!optimize 2

function mandelbrot(width: number, height: number, max_iter: number): number
    local total = 0

    for py = 0, height - 1 do
        local y0 = (py / height) * 2.0 - 1.0
        for px = 0, width - 1 do
            local x0 = (px / width) * 3.0 - 2.0
            local x = 0.0
            local y = 0.0
            local iter = 0

            while x * x + y * y <= 4.0 and iter < max_iter do
                local xtemp = x * x - y * y + x0
                y = 2.0 * x * y + y0
                x = xtemp
                iter += 1
            end

            total += iter
        end
    end

    return total
end

