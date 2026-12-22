--!strict

type Entity = {
    name: string,
    hp: number,
    max_hp: number,
    speed: number,
    active: boolean,
    heal: (self: Entity, amount: number) -> (),
}

function apply_damage(entity: Entity, amount: number)
    print(`[Luau] {entity.name} took {amount} damage (was {entity.hp}/{entity.max_hp})`)
    entity.hp = math.max(0, entity.hp - amount)
    if entity.hp == 0 then
        entity.active = false
        entity.speed = 0
    end
end

function restore_health(entity: Entity, amount: number)
    entity:heal(amount)
    print(`[Luau] {entity.name} healed for {amount} (now {entity.hp}/{entity.max_hp})`)
end

