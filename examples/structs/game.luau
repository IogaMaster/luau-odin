--!strict

type Vec3 = {
    x: number,
    y: number,
    z: number,
}

type Player = {
    name: string,
    hp: number,
    alive: boolean,
    pos: Vec3,
    inventory: {string},
}

function update_player(player: Player, dt: number): Player
    print(`[Luau] Updating {player.name} (HP: {player.hp})`)
    print(`[Luau] Inventory ({#player.inventory}): {table.concat(player.inventory, ", ")}`)

    player.pos.x += 10.0 * dt
    player.pos.y += 2.5 * dt
    player.hp = math.min(100, player.hp + 15)
    player.alive = player.hp > 0

    return player
end

