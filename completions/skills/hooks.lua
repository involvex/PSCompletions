local function add_agent_names()
    -- One source (the agent names declared once on `add --agent`) shared across slots via mount.
    psc.add(psc.mount_items({ "next", "add", "option", "agent", "next" }))
end

local function add_installed_skills()
    -- One source (the lock files) serves three slots: remove/upgrade positionals and remove --skill.
    local seen = {}
    local function add_from_lock(lock)
        if not lock or not lock.skills then
            return
        end
        for name in pairs(lock.skills) do
            if not seen[name] then
                seen[name] = true
                psc.add({ name = name, tip = "installed skill" })
            end
        end
    end

    local home = psc.env("HOME") or psc.env("USERPROFILE") or ""
    local global_lock
    local xdg = psc.env("XDG_STATE_HOME")
    if xdg and xdg ~= "" then
        global_lock = psc.json(psc.path(xdg, "skills", "skills-lock.json"))
    end
    if not global_lock and home ~= "" then
        global_lock = psc.json(psc.path(home, ".agents", "skills-lock.json"))
    end
    add_from_lock(global_lock)
    add_from_lock(psc.json(psc.path(psc.cwd, "skills-lock.json")))
end

psc.on({
    { command = "remove", option = "--agent" },
    { command = "list",   option = "--agent" },
    { command = "experimental_sync", option = "--agent" },
    { command = "install",option = "--agent" },
    { command = "use",    option = "--agent" },
}, add_agent_names)

psc.on({
    { command = "remove" },
    { command = "upgrade" },
    { command = "remove", option = "--skill" },
}, add_installed_skills)
