--!strict

local function greet(name: string, count: number): string
    host_log(`Greeting {name} {count} times from Luau!`)
    return `Hello, {name}!`
end

function calculate_stats(items: {number}): {sum: number, count: number}
    local total = 0
    for _, v in items do
        total += v
    end
    return {
        sum = total,
        count = #items,
    }
end

local message = greet("Odin", 3)
print(message)

return 42

