--!strict

function safe_work(n: number): number
    local sum = 0
    for i = 1, n do
        sum += i
    end
    return sum
end

function infinite_loop(): number
    local count = 0
    while true do
        count += 1
    end
    return count
end

