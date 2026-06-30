local lasthit = {}

local RADIUS_PARTICLE_NAMES = type(LIB_HEROES_DATA) == "table" and type(LIB_HEROES_DATA.particles_for_radius) == "table" and LIB_HEROES_DATA.particles_for_radius or { "range_finder_tower_aoe" }
local RADIUS_PARTICLE_PATHS = type(LIB_HEROES_DATA) == "table" and type(LIB_HEROES_DATA.particles_path_for_radius) == "table" and LIB_HEROES_DATA.particles_path_for_radius or { range_finder_tower_aoe = "particles/ui_mouseactions/range_finder_tower_aoe.vpcf" }
local TARGET_ENEMY = "Enemy"
local TARGET_FRIENDLY = "Friendly"
local TARGET_OPTIONS = { TARGET_FRIENDLY, TARGET_ENEMY }
local IDLE_HARRAS = "Harras"
local IDLE_OPTIONS = { IDLE_HARRAS }
local SPLIT_ATTACK_MODE_NEEDED = "Needed Units"
local SPLIT_ATTACK_MODE_ALL = "All Units"
local SPLIT_ATTACK_MODE_OPTIONS = { SPLIT_ATTACK_MODE_NEEDED, SPLIT_ATTACK_MODE_ALL }
local OBJECTIVE_LAST_HIT = "last_hit"
local OBJECTIVE_DENY = "deny"
lasthit.target_marker_particles = {
    {
        name = "Doom Ring",
        path = "vpk:C:/Program Files (x86)/Steam/steamapps/common/dota 2 beta/game/dota/pak01_dir.vpk:particles/units/heroes/hero_doom_bringer/doom_bringer_doom_ring.vpcf_c",
        attach = "origin",
        cp2_offset = 8
    },
    {
        name = "Skywrath Shot",
        path = "vpk:C:/Program Files (x86)/Steam/steamapps/common/dota 2 beta/game/dota/pak01_dir.vpk:particles/units/heroes/hero_skywrath_mage/skywrath_mage_concussive_shot.vpcf_c",
        attach = "overhead",
        cp2_offset = 150
    },
    {
        name = "Kez Marker",
        path = "vpk:C:/Program Files (x86)/Steam/steamapps/common/dota 2 beta/game/dota/pak01_dir.vpk:particles/units/heroes/hero_kez/kez_vulnerable_marker.vpcf_c",
        attach = "overhead",
        cp2_offset = 135
    },
    {
        name = "Ice Blast Marker",
        path = "vpk:C:/Program Files (x86)/Steam/steamapps/common/dota 2 beta/game/dota/pak01_dir.vpk:particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_marker.vpcf_c",
        attach = "overhead",
        cp2_offset = 135
    },
    {
        name = "Legion Press",
        path = "vpk:C:/Program Files (x86)/Steam/steamapps/common/dota 2 beta/game/dota/pak01_dir.vpk:particles/units/heroes/hero_legion_commander/legion_commander_press_magic.vpcf_c",
        attach = "overhead",
        cp2_offset = 135
    },
    {
        name = "Bristle Goo",
        path = "vpk:C:/Program Files (x86)/Steam/steamapps/common/dota 2 beta/game/dota/pak01_dir.vpk:particles/units/heroes/hero_bristleback/bristleback_viscous_nasal_goo.vpcf_c",
        attach = "overhead",
        cp2_offset = 135
    },
    {
        name = "Ember Chains",
        path = "vpk:C:/Program Files (x86)/Steam/steamapps/common/dota 2 beta/game/dota/pak01_dir.vpk:particles/units/heroes/hero_ember_spirit/ember_spirit_searing_chains_start.vpcf_c",
        attach = "overhead",
        cp2_offset = 115
    },
    {
        name = "Leshrac TNT",
        path = "vpk:C:/Program Files (x86)/Steam/steamapps/common/dota 2 beta/game/dota/pak01_dir.vpk:particles/units/heroes/hero_leshrac/leshrac_disco_tnt_start.vpcf_c",
        attach = "overhead",
        cp2_offset = 135
    }
}
lasthit.target_marker_particle_names = {}
for i = 1, #lasthit.target_marker_particles do
    lasthit.target_marker_particle_names[i] = lasthit.target_marker_particles[i].name
end

local function get_radius_particle_path(style_index)
    local particle_name = RADIUS_PARTICLE_NAMES[style_index + 1]

    if type(particle_name) ~= "string" or particle_name == "" then
        particle_name = RADIUS_PARTICLE_NAMES[1]
    end
    if type(particle_name) ~= "string" or particle_name == "" then return nil end

    local particle_path = RADIUS_PARTICLE_PATHS[particle_name]
    if type(particle_path) ~= "string" or particle_path == "" then return nil end

    return particle_path
end

local group = Menu.Create("General", "Lasthit[V3]", "Lasthit[V3]", "Main", "Main")
lasthit.visual_group = Menu.Create("General", "Lasthit[V3]", "Lasthit[V3]", "Main", "Визуальные Настройки")
local debug_group = Menu.Create("General", "Lasthit[V3]", "Lasthit[V3]", "Debug", "Visuals")

lasthit.work_indicator = lasthit.visual_group:Switch("Индикатор Работы", true)
lasthit.work_indicator_gear = lasthit.work_indicator:Gear("Настройки")
lasthit.work_status_indicator = lasthit.work_indicator_gear:Switch("Статус Работы", true)
lasthit.cooldown_indicator = lasthit.work_indicator_gear:Switch("Индикатор Перезарядки", true)
lasthit.cooldown_indicator_gear = lasthit.cooldown_indicator:Gear("Настройки")
lasthit.cooldown_show_always = lasthit.cooldown_indicator_gear:Switch("Show Always", false)
lasthit.visualize_target = lasthit.visual_group:Switch("Визуализировать Таргет", true)
lasthit.visualize_target_gear = lasthit.visualize_target:Gear("Настройки")
lasthit.target_marker_particle = lasthit.visualize_target_gear:Combo("Эффект", lasthit.target_marker_particle_names, 0)

lasthit.enable = group:Switch("Включить", false)
lasthit.work_key = group:Bind("Клавиша", Enum.ButtonCode.BUTTON_CODE_INVALID)
lasthit.work_range = group:Slider("Радиус работы", 0, 200, 0, function(value)
    if value <= 0 then return "ATK" end

    return "ATK +" .. tostring(value)
end)
lasthit.targets = group:MultiCombo("Цели", TARGET_OPTIONS, TARGET_OPTIONS)
lasthit.activation_mode = group:Combo("Режим активации", { "Зажатие", "Активация" }, 0)
lasthit.move_to_cursor = group:Switch("Перемещение к курсору", true)
lasthit.idle_actions = group:MultiCombo("При Бездействие", IDLE_OPTIONS, {})
lasthit.extra_settings = group:Switch("Допольнтиле настройки", true)
lasthit.extra_settings_gear = lasthit.extra_settings:Gear("Настройки")
lasthit.split_attack_mode = lasthit.extra_settings_gear:Combo("Attack Mode", SPLIT_ATTACK_MODE_OPTIONS, 0)
lasthit.split_sync_attack = lasthit.extra_settings_gear:Switch("Sync Attack", true)
lasthit.move_to_cursor_gear = lasthit.move_to_cursor:Gear("Настройки")
lasthit.cancel_user_action = lasthit.move_to_cursor_gear:Switch("Отменяет любое твое действие", true)
lasthit.work_range_gear = lasthit.work_range:Gear("Стиль")
lasthit.range_style = lasthit.work_range_gear:Combo("Стиль", RADIUS_PARTICLE_NAMES, 0)
lasthit.projectile_debug = debug_group:Switch("Отладка попаданий", false)
lasthit.order_debug = debug_group:Switch("Дебаг ордеров", true)
lasthit.debug_logs = debug_group:Switch("Логи", false)
lasthit.overhead_display = debug_group:Switch("Панель над крипами", true)

local MOVE_ORDER_INTERVAL = 0.10
local RANGE_GROUND_OFFSET = 10
local RANGE_COLOR = Vector(90, 190, 255)
local ORDER_TEXT_FONT = Render.LoadFont("MuseoSansEx", Enum.FontCreate.FONTFLAG_ANTIALIAS)
local ORDER_TEXT_SIZE = 13
local ORDER_TEXT_COLOR = Color(255, 255, 255, 255)
local ORDER_LOG_LEFT_X = 18
local ORDER_LOG_MAX = 30
local ORDER_LOG_LINE_HEIGHT = 14
local ORDER_LOG_BOTTOM_Y_SCALE = 0.62
local CREEP_SCAN_INTERVAL = 0.10
local ATTACK_CHECK_INTERVAL = 0.10
local ATTACK_LOCK_BUFFER = 0.05
local MENU_SCALE_BASE = 100
local BASE_SCREEN_HEIGHT = 1080
local UI_SCALE_MIN = 0.65
local UI_SCALE_MAX = 1.15
local CREEP_BOX_FONT_SIZE = 10
local CREEP_BOX_LINE_HEIGHT = 11
local CREEP_BOX_PADDING = 4
local CREEP_BOX_SCREEN_GAP = 10
local CREEP_BOX_COLUMN_GAP = 7
local CREEP_BOX_BG = Color(8, 10, 12, 190)
local CREEP_BOX_TEXT = Color(255, 255, 255, 245)
local CREEP_BOX_KILLABLE = Color(80, 255, 120, 245)
local CREEP_BOX_FRIEND = Color(120, 190, 255, 235)
local CREEP_BOX_ENEMY = Color(255, 125, 125, 235)
local HERO_ORDER_BAR_BG = Color(8, 10, 12, 150)
local HERO_ORDER_BAR_OUTLINE = Color(0, 0, 0, 190)
local HERO_ORDER_BAR_FILL_LEFT = Color(170, 80, 255, 245)
local HERO_ORDER_BAR_FILL_RIGHT = Color(70, 175, 255, 245)
local HERO_ORDER_TEXT_COLOR = Color(255, 255, 255, 255)
local HERO_ORDER_TARGET_TEXT_SIZE = 23
local HERO_ORDER_TARGET_LINE_HEIGHT = 12
local HERO_ORDER_TARGET_SCREEN_GAP = 28
local HERO_ORDER_TARGET_TEXT_OFFSET_LINES = 4.8
local HERO_ORDER_TARGET_BAR_OFFSET_LINES = 5.5
local HERO_ORDER_TARGET_BAR_WIDTH = 186.5
local HERO_ORDER_BASE_BAR_HEIGHT = 5
local HERO_ORDER_TARGET_BAR_HEIGHT = 7.5
local HERO_ORDER_TARGET_BAR_GAP = 10
local HERO_ORDER_THICK_BAR_UP_NUDGE = 3.8
local HERO_ORDER_1080_BAR_DOWN_NUDGE = 3
local HERO_ORDER_4K_BAR_UP_NUDGE = 2
local HERO_ORDER_TEXT_UP_NUDGE = 8
local HERO_ORDER_4K_TEXT_UP_NUDGE = 6
local HERO_ORDER_MIN_SCREEN_SCALE = 0.60
local HERO_ORDER_1080_WIDTH_TRIM = 1.5
local HERO_ORDER_1080_UP_NUDGE = 3
local HERO_ORDER_4K_UP_NUDGE = 10
lasthit.target_marker_ground_offset = 8
lasthit.target_marker_overhead_extra_offset = 45
local PROJECTILE_LINE_COLOR = Color(255, 230, 120, 185)
local PROJECTILE_BOX_BG = Color(8, 10, 12, 205)
local PROJECTILE_BOX_BORDER = Color(255, 230, 120, 235)
local PROJECTILE_TEXT = Color(255, 255, 255, 245)
local PROJECTILE_FACE_ANGLE = 20
local ATTACK_TARGET_EXTRA_RANGE = 120
local DENY_HEALTH_FRACTION = 0.50
local FALLBACK_PREDICTION_TICK = 0.03
lasthit.predict_send_lead_min = 0.012
lasthit.predict_send_lead_max = 0.040
lasthit.predict_send_lead_tick_scale = 1.10
lasthit.predict_arrival_early_lead_scale = 0.35
lasthit.predict_arrival_early_lead_max = 0.006
lasthit.predict_after_hit_arrival_tick_scale = 1.10
lasthit.predict_after_hit_arrival_min = 0.030
lasthit.predict_after_hit_arrival_max = 0.040
lasthit.predict_tower_after_hit_arrival_tick_scale = 2.25
lasthit.predict_tower_after_hit_arrival_min = 0.065
lasthit.predict_tower_after_hit_arrival_max = 0.090
lasthit.predict_no_deadline_late_grace = 0.040
lasthit.predict_prior_open_safety_tick_scale = 0.10
lasthit.predict_prior_open_safety_max = 0.004
lasthit.predict_prior_open_late_grace_tick_scale = 1.10
lasthit.predict_prior_open_late_grace_max = 0.045
lasthit.predict_late_fire_max = 0.15
lasthit.predict_late_fire_deadline_slack_tick_scale = 2.00
lasthit.predict_late_fire_deadline_slack_min = 0.050
lasthit.predict_late_fire_deadline_slack_max = 0.120
lasthit.predict_tower_late_fire_deadline_slack_tick_scale = 7.50
lasthit.predict_tower_late_fire_deadline_slack_min = 0.250
lasthit.predict_tower_late_fire_deadline_slack_max = 0.320
lasthit.predict_projected_kill_safety_min = 3.0
lasthit.predict_projected_kill_safety_scale = 0.10
lasthit.predict_projected_kill_safety_max = 8.0
lasthit.direct_incoming_survival_buffer_min = 8.0
lasthit.direct_incoming_survival_buffer_scale = 0.12
lasthit.direct_incoming_survival_buffer_max = 18.0
lasthit.predict_damage_epsilon = 0.75
lasthit.armor_debug_multiplier_epsilon = 0.015
lasthit.armor_debug_modifier_limit = 8
lasthit.tower_setup_order_name = "Тавер Сетап"
lasthit.tower_setup_max_future_hits = 4
lasthit.tower_setup_target_grace = 1.25
lasthit.tower_setup_min_pre_hit_lead = 0.030
local PREDICT_ATTACK_TIMING = {
    start_latency = 0.14,
    start_latency_ticks = nil,
    release_ticks = nil,
    min_start_latency = 0.05,
    max_start_latency = 0.40,
    hard_max_start_latency = 0.65,
    max_calibration_setup = 0.10,
    min_release_point = 0.05,
    max_release_point = 0.75,
    uncalibrated_ranged_attack_point_max = 0.34,
    uncalibrated_melee_attack_point_max = 0.40,
    uncalibrated_release_padding = 0.020,
    impact_bias = 0,
    min_impact_bias = -0.08,
    max_impact_bias = 0.16,
    impact_bias_alpha = 0.25,
    alpha = 0.35,
    release_alpha = 0.25,
    scaled_point = nil
}
local FUTURE_ATTACK_READY_GRACE = 0.35
local FUTURE_TARGET_EVIDENCE_GRACE = 0.20
local FUTURE_TARGET_PREFIRE_EVIDENCE_GRACE = 1.40
local SPEND_ATTACK_PROTECT_HITS = 2.0
local DEBUG_LOG_REPEAT = 0.35
local next_move_order_time = 0
local next_attack_order_time = 0
local attack_lock_until = 0
local attack_started = false
local attack_target_index = nil
local last_attack_order_time = 0
local protected_order_until = 0
local protected_order_target_index = nil
local range_particle = nil
local range_particle_hero_index = nil
lasthit.target_marker_particle_handle = nil
lasthit.target_marker_target_index = nil
lasthit.target_marker_particle_index = nil
lasthit.target_marker_particle_path = nil
lasthit.target_marker_attachment = nil
lasthit.target_marker_fail_log_until = 0
lasthit.focus_target_index = nil
lasthit.focus_target_objective = nil
lasthit.current_order_display_name = nil
lasthit.attack_cooldown_display_name = nil
lasthit.attack_cooldown_pending_end = 0
lasthit.attack_cooldown_pending_order_name = nil
lasthit.attack_cooldown_pending_display_name = nil
lasthit.attack_cooldown_pending_release_time = 0
lasthit.attack_cooldown_pending_release_deadline = 0
local work_key_was_down = false
local held_work_range = nil
local held_particle_path = nil
local order_log = {}
local current_order_name = nil
local attack_cooldown_order_name = nil
local attack_cooldown_release = 0
local attack_cooldown_end = 0
local creep_cache = {}
local next_creep_scan_time = 0
local incoming_hits = {}
local future_hits = {}
local debug_hits = {}
local planned_attack = nil
local debug_log_last = {}
local get_own_attack_hit_delay
lasthit.PLAN_STATE_IDLE = "Idle"
lasthit.PLAN_STATE_WATCHING = "Watching"
lasthit.PLAN_STATE_ARMED = "Armed"
lasthit.PLAN_STATE_COMMITTED = "Committed"
lasthit.PLAN_STATE_ISSUED = "Issued"
lasthit.EVENT_CONFIRMED = "confirmed"
lasthit.EVENT_PREDICTED = "predicted"
lasthit.EVENT_SPECULATIVE = "speculative"
lasthit.tower_sim_states = {}
lasthit.tower_sim_hits = {}
lasthit.pending_hero_attacks = {}
lasthit.attack_transaction = nil
lasthit.hero_attack_release_lead = 0.05
lasthit.attack_timing_sample = {}
lasthit.split_attack_locks = {}
lasthit.split_sync_pending = {}
lasthit.split_attack_order_interval = 0.10
lasthit.split_attack_lock_buffer = 0.18
lasthit.split_attack_order_id = "LasthitSplit"
lasthit.split_sync_max_hold = 0.35
lasthit.split_sync_issue_epsilon = 0.025

local function clear_order_protection()
    protected_order_until = 0
    protected_order_target_index = nil
end

local function protect_orders_for_target(target_index, until_time)
    if not lasthit.cancel_user_action:Get() then return end
    if not target_index or not until_time or until_time <= protected_order_until then return end

    protected_order_target_index = target_index
    protected_order_until = until_time
end

local function clear_attack_lock()
    attack_lock_until = 0
    attack_started = false
    attack_target_index = nil
    clear_order_protection()
end

local function clear_planned_attack()
    planned_attack = nil
    clear_order_protection()
    if current_order_name == "Lasthit" or current_order_name == "Deny" then
        current_order_name = nil
        lasthit.current_order_display_name = nil
    end
end

function lasthit.ClearPendingHeroAttacks()
    lasthit.pending_hero_attacks = {}
end

function lasthit.ClearAttackTransaction()
    lasthit.attack_transaction = nil
end

function lasthit.ClearTowerSimulator()
    lasthit.tower_sim_states = {}
    lasthit.tower_sim_hits = {}
end

local function same_entity(left, right)
    return left and right and Entity.GetIndex(left) == Entity.GetIndex(right)
end

function lasthit.IsSupportedCreep(unit)
    if not unit or not Entity.IsAlive(unit) then return false end
    if NPC.IsLaneCreep(unit) then return true end
    if NPC.IsNeutral and NPC.IsNeutral(unit) then return true end

    return false
end

function lasthit.GetSupportedCreepsInRadius(pos, radius, team_num, team_type)
    local creeps = {}
    local seen = {}

    local function add_unit(unit)
        if not lasthit.IsSupportedCreep(unit) then return end

        local unit_pos = Entity.GetAbsOrigin(unit)
        if not unit_pos or pos:Distance2D(unit_pos) > radius then return end

        local unit_index = Entity.GetIndex(unit)
        if seen[unit_index] then return end

        seen[unit_index] = true
        creeps[#creeps + 1] = unit
    end

    local units = NPCs.InRadius(pos, radius, team_num, team_type, true, true)
    for i = 1, #units do
        add_unit(units[i])
    end

    if team_type == Enum.TeamType.TEAM_BOTH and NPCs.GetAll and NPC.IsNeutral then
        local creep_filter = Enum.UnitTypeFlags and Enum.UnitTypeFlags.TYPE_CREEP or nil
        local all_units = creep_filter and NPCs.GetAll(creep_filter) or NPCs.GetAll()
        for i = 1, #all_units do
            local unit = all_units[i]
            if unit and NPC.IsNeutral(unit) then
                add_unit(unit)
            end
        end
    end

    return creeps
end

local function reset_work_hold()
    work_key_was_down = false
    held_work_range = nil
    held_particle_path = nil
end

local function set_current_order(order_name, display_name)
    current_order_name = order_name
    lasthit.current_order_display_name = display_name or order_name
end

local function clear_current_order()
    current_order_name = nil
    lasthit.current_order_display_name = nil
end

local function clear_attack_cooldown()
    attack_cooldown_order_name = nil
    lasthit.attack_cooldown_display_name = nil
    attack_cooldown_release = 0
    attack_cooldown_end = 0
    lasthit.attack_cooldown_pending_end = 0
    lasthit.attack_cooldown_pending_order_name = nil
    lasthit.attack_cooldown_pending_display_name = nil
    lasthit.attack_cooldown_pending_release_time = 0
    lasthit.attack_cooldown_pending_release_deadline = 0
end

local function format_int(value)
    local numeric = tonumber(value)
    if not numeric then return "0" end

    return tostring(math.floor(numeric + 0.5))
end

local function debug_number(value, precision)
    if value == nil then return "nil" end

    local numeric = tonumber(value)
    if not numeric then return tostring(value) end

    return ("%." .. tostring(precision or 3) .. "f"):format(numeric)
end

local function debug_unit(unit)
    if not unit then return "nil" end

    return ("%s#%s"):format(tostring(NPC.GetUnitName(unit) or "?"), format_int(Entity.GetIndex(unit)))
end

local function debug_count(source)
    local count = 0
    for _ in pairs(source) do
        count = count + 1
    end

    return count
end

local function debug_log(event, key, message)
    if not lasthit.debug_logs:Get() then return end

    local now = GlobalVars.GetCurTime()
    local log_key = event .. ":" .. tostring(key or "")
    if debug_log_last[log_key] and now - debug_log_last[log_key] < DEBUG_LOG_REPEAT then return end

    debug_log_last[log_key] = now
    Log.Write(("[LHDBG] t=%s tick=%s %s %s"):format(
        debug_number(now, 3),
        format_int(GlobalVars.GetServerTick()),
        event,
        message or ""
    ))
end

function lasthit.CopyPlan(plan)
    if not plan then return nil end

    local copy = {}
    for key, value in pairs(plan) do
        if type(value) == "table" then
            local nested = {}
            for nested_key, nested_value in pairs(value) do
                nested[nested_key] = nested_value
            end
            copy[key] = nested
        else
            copy[key] = value
        end
    end

    return copy
end

function lasthit.JoinSortedValues(values, separator)
    if type(values) ~= "table" or #values == 0 then return "" end

    local copy = {}
    for i = 1, #values do
        copy[i] = tostring(values[i])
    end
    table.sort(copy)

    return table.concat(copy, separator or ",")
end

function lasthit.GetEventConfidenceRank(confidence)
    if confidence == lasthit.EVENT_CONFIRMED then return 3 end
    if confidence == lasthit.EVENT_PREDICTED then return 2 end
    return 1
end

function lasthit.MergeEventConfidence(current, candidate)
    if not current then return candidate or lasthit.EVENT_SPECULATIVE end
    if lasthit.GetEventConfidenceRank(candidate) < lasthit.GetEventConfidenceRank(current) then
        return candidate
    end

    return current
end

function lasthit.BuildAttackEventId(source_index, target_index, objective, impact_time)
    local tick_index = lasthit.GetPredictionTickIndex and lasthit.GetPredictionTickIndex(impact_time) or 0
    return table.concat({
        tostring(source_index or "nil"),
        tostring(target_index or "nil"),
        tostring(objective or "nil"),
        tostring(tick_index or 0)
    }, ":")
end

function lasthit.NewAttackEvent(source_index, target_index, objective, impact_time, damage, provenance, confidence, future, tower, release_time)
    return {
        event_id = lasthit.BuildAttackEventId(source_index, target_index, objective, impact_time),
        source_index = source_index,
        target_index = target_index,
        objective = objective,
        impact_time = impact_time,
        release_time = release_time,
        damage = damage,
        provenance = provenance or "unknown",
        confidence = confidence or lasthit.EVENT_SPECULATIVE,
        confirmed = confidence == lasthit.EVENT_CONFIRMED,
        future = future == true,
        tower = tower == true
    }
end

function lasthit.BuildTimelineSlotId(target_index, objective, tick_index, event_ids)
    return table.concat({
        tostring(target_index or "nil"),
        tostring(objective or "nil"),
        tostring(tick_index or 0),
        lasthit.JoinSortedValues(event_ids, "+")
    }, ":")
end

function lasthit.CountPredictObjectiveEvents(objective)
    local incoming = 0
    local future = 0

    for _, info in pairs(incoming_hits) do
        if info.objective == objective then
            incoming = incoming + 1
        end
    end

    for _, info in pairs(future_hits) do
        if info.objective == objective then
            future = future + 1
        end
    end

    return incoming, future
end

function lasthit.GetPredictReadyTime(now)
    local ready_time = next_attack_order_time or 0
    local transaction = lasthit.attack_transaction
    if transaction and lasthit.UpdateAttackTransaction then
        lasthit.UpdateAttackTransaction(now)
        transaction = lasthit.attack_transaction
    end
    if transaction and transaction.state ~= "DONE" and transaction.state ~= "CANCELLED" then
        ready_time = math.max(ready_time, tonumber(transaction.next_issue_time or 0) or 0)
    end
    if now and ready_time < now then
        ready_time = now
    end

    return ready_time
end

function lasthit.GetPredictIssueGrace(plan)
    local grace = lasthit.GetPredictOrderSendLead and lasthit.GetPredictOrderSendLead() or 0
    local tick_interval = lasthit.GetPredictionTickInterval and lasthit.GetPredictionTickInterval() or 0
    if tick_interval > 0 then grace = math.max(grace, tick_interval) end
    if plan and lasthit.IsPredictPlanTowerSourced and lasthit.IsPredictPlanTowerSourced(plan) then
        grace = math.max(grace, lasthit.GetPredictLateFireMax and lasthit.GetPredictLateFireMax() or grace)
    end

    return math.max(0, grace)
end

function lasthit.SetPredictIssueWindow(plan)
    if not plan then return nil end

    local issue_time = plan.issue_time or plan.desired_issue_time or plan.ideal_issue_time
    if not issue_time then return plan end

    local ideal_issue_time = plan.ideal_issue_time or plan.desired_issue_time or issue_time
    plan.ideal_issue_time = ideal_issue_time
    plan.earliest_issue_time = ideal_issue_time - lasthit.GetPredictOrderSendLead()
    plan.latest_issue_time = ideal_issue_time + lasthit.GetPredictIssueGrace(plan)
    plan.ideal_arrival_time = plan.ideal_arrival_time or plan.arrival_time
    plan.latest_arrival_time = plan.latest_arrival_time or plan.deadline_time or plan.ideal_arrival_time

    return plan
end

function lasthit.GetPredictPlanState(plan, now, validation)
    if not plan then return lasthit.PLAN_STATE_IDLE end
    if plan.state == lasthit.PLAN_STATE_ISSUED then return lasthit.PLAN_STATE_ISSUED end

    local issue_time = plan.issue_time or plan.ideal_issue_time
    if validation and validation.timeline_open_unconfirmed_blocking then return lasthit.PLAN_STATE_WATCHING end
    if not issue_time or not now then return plan.state or lasthit.PLAN_STATE_WATCHING end
    if validation and validation.issue_expired then return plan.state or lasthit.PLAN_STATE_ARMED end
    if now >= (plan.earliest_issue_time or (issue_time - lasthit.GetPredictOrderSendLead())) then
        return lasthit.PLAN_STATE_COMMITTED
    end

    return lasthit.PLAN_STATE_ARMED
end

function lasthit.PrepareCommittedPlan(plan, now, validation)
    local committed = lasthit.CopyPlan(plan)
    if not committed then return nil end

    committed.kind = committed.kind or "timeline"
    committed.created_at = committed.created_at or now
    committed.plan_id = committed.plan_id or table.concat({
        tostring(committed.objective or "nil"),
        tostring(committed.target_index or "nil"),
        tostring(committed.slot_id or "current"),
        tostring(lasthit.GetPredictionTickIndex and lasthit.GetPredictionTickIndex(committed.issue_time or now) or 0)
    }, ":")
    lasthit.SetPredictIssueWindow(committed)
    committed.state = lasthit.GetPredictPlanState(committed, now, validation)

    return committed
end

function lasthit.IsPredictPlanBlocking(plan)
    if not plan then return false end

    local state = plan.state
    if not state then return true end

    return state == lasthit.PLAN_STATE_ARMED
        or state == lasthit.PLAN_STATE_COMMITTED
        or state == lasthit.PLAN_STATE_ISSUED
end

function lasthit.IsPredictPlanBlockingObjective(plan, objective)
    return plan and plan.objective == objective and lasthit.IsPredictPlanBlocking(plan)
end

function lasthit.PredictOwnAttackWindow(hero, target, issue_time)
    if not hero or not target or not issue_time or not get_own_attack_hit_delay then return nil end

    local hit_delay, setup_delay, move_time, face_time = get_own_attack_hit_delay(hero, target, false)
    if not hit_delay then return nil end

    setup_delay = setup_delay or 0
    local release_delay = lasthit.GetOwnAttackReleaseDelay(hero)
    local projectile_travel = math.max(0, hit_delay - setup_delay - release_delay)
    local attack_interval = NPC.GetSecondsPerAttack(hero, false) or 0
    local anim_time = issue_time + setup_delay + lasthit.GetPredictedAttackStartLatency()
    local release_time = issue_time + setup_delay + release_delay
    local impact_time = issue_time + hit_delay
    local cooldown_ready_time = attack_interval > 0 and anim_time + attack_interval or impact_time

    return {
        issue_time = issue_time,
        setup_delay = setup_delay,
        move_time = move_time or 0,
        face_time = face_time or 0,
        anim_time = anim_time,
        attack_point = lasthit.GetScaledAttackPoint(hero),
        release_time = release_time,
        projectile_travel = projectile_travel,
        impact_time = impact_time,
        hit_delay = hit_delay,
        cooldown_ready_time = cooldown_ready_time,
        next_issue_time = math.max(cooldown_ready_time, release_time + ATTACK_LOCK_BUFFER),
        confidence = lasthit.IsOwnAttackTimingCalibrated(hero) and lasthit.EVENT_CONFIRMED or lasthit.EVENT_PREDICTED
    }
end

function lasthit.GetNextIssueTimeAfterSpendingAttack(hero, now, setup_delay)
    local attack_interval = hero and NPC.GetSecondsPerAttack(hero, false) or nil
    if not attack_interval or attack_interval <= 0 then return nil end

    setup_delay = math.max(0, tonumber(setup_delay or 0) or 0)
    local animation_ready_time = now + setup_delay + lasthit.GetPredictedAttackStartLatency() + attack_interval
    local release_ready_time = now + setup_delay + lasthit.GetOwnAttackReleaseDelay(hero) + ATTACK_LOCK_BUFFER

    return math.max(animation_ready_time, release_ready_time, now + ATTACK_CHECK_INTERVAL)
end

function lasthit.SetConfirmedAttackNextIssueTime(transaction, next_issue_time, now)
    if not transaction or not next_issue_time then return end

    now = now or GlobalVars.GetCurTime()
    transaction.next_issue_time = math.max(next_issue_time, now or 0)
    if transaction.state ~= "DONE" and transaction.state ~= "CANCELLED" then
        next_attack_order_time = transaction.next_issue_time
    end
end

function lasthit.StartAttackTransaction(hero, target, now, order_name, current_order, predicted_window)
    if not hero or not target or not now then return nil end

    local target_index = Entity.GetIndex(target)
    local window = predicted_window or lasthit.PredictOwnAttackWindow(hero, target, now)
    local transaction = {
        id = table.concat({
            tostring(Entity.GetIndex(hero)),
            tostring(target_index),
            tostring(lasthit.GetServerTickSafe() or 0)
        }, ":"),
        hero_index = Entity.GetIndex(hero),
        target_index = target_index,
        order_name = order_name,
        current_order = current_order,
        issue_time = now,
        issue_tick = lasthit.GetServerTickSafe(),
        predicted = window,
        state = "ISSUED",
        next_issue_time = window and window.next_issue_time or (now + ATTACK_CHECK_INTERVAL),
        expires_at = window and (window.anim_time + PREDICT_ATTACK_TIMING.hard_max_start_latency) or (now + PREDICT_ATTACK_TIMING.hard_max_start_latency)
    }

    lasthit.attack_transaction = transaction
    return transaction
end

function lasthit.UpdateAttackTransaction(now)
    local transaction = lasthit.attack_transaction
    if not transaction or transaction.state == "DONE" or transaction.state == "CANCELLED" or not now then return transaction end

    if transaction.state == "ISSUED" and transaction.expires_at and now > transaction.expires_at then
        transaction.state = "CANCELLED"
        transaction.cancel_reason = "animation_not_seen"
        transaction.done_time = now
        if next_attack_order_time and next_attack_order_time > now then
            next_attack_order_time = now
        end
        if attack_target_index and transaction.target_index and attack_target_index == transaction.target_index then
            clear_attack_lock()
        end
        debug_log("ATTACK_ORDER_UNCONFIRMED", tostring(transaction.id or transaction.target_index), ("target=%s order=%s next_attack_reset=true expired_by=%s"):format(
            debug_unit(Entity.Get(transaction.target_index)),
            tostring(transaction.order_name or transaction.current_order),
            debug_number(now - transaction.expires_at, 3)
        ))
        return transaction
    end

    if transaction.state == "ANIMATED" and transaction.release_time and now >= transaction.release_time then
        transaction.state = "RELEASED"
        transaction.release_predicted = true
    end

    if (transaction.state == "RELEASED" or transaction.state == "PROJECTILE") and transaction.impact_time and now >= transaction.impact_time then
        transaction.state = "IMPACT"
        transaction.impact_confirm_time = now
    end

    if (transaction.state == "IMPACT" or transaction.state == "PROJECTILE" or transaction.state == "RELEASED" or transaction.state == "ANIMATED")
        and transaction.cooldown_ready_time
        and now >= transaction.cooldown_ready_time then
        transaction.state = "COOLDOWN"
        transaction.cooldown_confirm_time = now
        transaction.next_issue_time = math.max(transaction.next_issue_time or 0, transaction.cooldown_ready_time)
    end

    if transaction.state == "COOLDOWN" and now >= (transaction.next_issue_time or now) then
        transaction.state = "DONE"
        transaction.done_reason = "cooldown_ready"
        transaction.done_time = now
    end

    return transaction
end

function lasthit.MarkAttackTransactionAnimated(hero, target_index, now, attack_point)
    local transaction = lasthit.attack_transaction
    if not transaction or transaction.state == "DONE" or transaction.state == "CANCELLED" then return end
    if hero and transaction.hero_index and transaction.hero_index ~= Entity.GetIndex(hero) then return end
    if target_index and transaction.target_index and transaction.target_index ~= target_index then return end

    local attack_interval = hero and NPC.GetSecondsPerAttack(hero, false) or nil
    local release_time = now + math.max(0, tonumber(attack_point or 0) or 0)
    local predicted = transaction.predicted
    transaction.state = "ANIMATED"
    transaction.anim_time = now
    transaction.attack_point = attack_point
    transaction.release_time = release_time
    if predicted then
        transaction.impact_time = transaction.impact_time or predicted.impact_time
    end
    if attack_interval and attack_interval > 0 then
        transaction.cooldown_ready_time = now + attack_interval
    end
    lasthit.SetConfirmedAttackNextIssueTime(transaction, math.max(transaction.cooldown_ready_time or 0, release_time + ATTACK_LOCK_BUFFER), now)
end

function lasthit.MarkAttackTransactionReleased(hero, target_index, release_time, impact_time, seen_time)
    local transaction = lasthit.attack_transaction
    if not transaction or transaction.state == "DONE" or transaction.state == "CANCELLED" then return end
    if hero and transaction.hero_index and transaction.hero_index ~= Entity.GetIndex(hero) then return end
    if target_index and transaction.target_index and transaction.target_index ~= target_index then return end

    seen_time = tonumber(seen_time) or tonumber(release_time) or GlobalVars.GetCurTime()
    transaction.state = "PROJECTILE"
    transaction.release_time = release_time
    if impact_time and impact_time > seen_time then
        transaction.impact_time = impact_time
    end
    transaction.projectile_seen_time = seen_time
    lasthit.SetConfirmedAttackNextIssueTime(transaction, math.max(transaction.cooldown_ready_time or 0, seen_time + ATTACK_CHECK_INTERVAL), seen_time)
end

function lasthit.FinishAttackTransaction(reason)
    local transaction = lasthit.attack_transaction
    if not transaction then return end

    transaction.state = "DONE"
    transaction.done_reason = reason
    transaction.done_time = GlobalVars.GetCurTime()
end

function lasthit.CancelAttackTransaction(reason)
    local transaction = lasthit.attack_transaction
    if not transaction then return end

    transaction.state = "CANCELLED"
    transaction.cancel_reason = reason
    transaction.done_time = GlobalVars.GetCurTime()
end

local function start_attack_cooldown(hero, now, release_delay)
    local attack_interval = NPC.GetSecondsPerAttack(hero, false)
    if not attack_interval or attack_interval <= 0 then
        clear_attack_cooldown()
        return
    end

    local release_at = now + math.max(0, tonumber(release_delay) or 0)
    if now + attack_interval <= release_at then release_at = now end

    attack_cooldown_release = 0
    attack_cooldown_end = 0
    attack_cooldown_order_name = nil
    lasthit.attack_cooldown_pending_end = now + attack_interval
    lasthit.attack_cooldown_pending_order_name = current_order_name
    lasthit.attack_cooldown_pending_display_name = lasthit.current_order_display_name
    lasthit.attack_cooldown_pending_release_time = release_at
    lasthit.attack_cooldown_pending_release_deadline = release_at + ATTACK_LOCK_BUFFER
end

local function confirm_attack_cooldown_release(hero, now)
    local pending_end = tonumber(lasthit.attack_cooldown_pending_end or 0) or 0
    if pending_end <= now then
        local attack_interval = hero and NPC.GetSecondsPerAttack(hero, false) or nil
        if not attack_interval or attack_interval <= 0 then
            clear_attack_cooldown()
            return
        end

        pending_end = now + attack_interval
    end

    attack_cooldown_end = pending_end
    if attack_cooldown_end <= now then
        clear_attack_cooldown()
        return
    end

    attack_cooldown_release = now
    attack_cooldown_order_name = lasthit.attack_cooldown_pending_order_name or current_order_name
    lasthit.attack_cooldown_display_name = lasthit.attack_cooldown_pending_display_name or lasthit.current_order_display_name
    lasthit.attack_cooldown_pending_end = 0
    lasthit.attack_cooldown_pending_order_name = nil
    lasthit.attack_cooldown_pending_display_name = nil
    lasthit.attack_cooldown_pending_release_time = 0
    lasthit.attack_cooldown_pending_release_deadline = 0
end

local function get_attack_cooldown_progress(now, hero)
    local pending_release_time = tonumber(lasthit.attack_cooldown_pending_release_time or 0) or 0
    if pending_release_time > 0 and now >= pending_release_time then
        confirm_attack_cooldown_release(hero, pending_release_time)
    elseif lasthit.attack_cooldown_pending_release_deadline > 0 and now > lasthit.attack_cooldown_pending_release_deadline then
        clear_attack_cooldown()
        return nil
    end

    if attack_cooldown_end <= attack_cooldown_release then return nil end
    if now >= attack_cooldown_end then
        clear_attack_cooldown()
        return nil
    end

    if now < attack_cooldown_release then return nil end

    return math.max(0, math.min(1, (now - attack_cooldown_release) / (attack_cooldown_end - attack_cooldown_release)))
end

local function target_enemy_enabled()
    return lasthit.targets:Get(TARGET_ENEMY)
end

local function target_friendly_enabled()
    return lasthit.targets:Get(TARGET_FRIENDLY)
end

local function idle_harras_enabled()
    return lasthit.idle_actions:Get(IDLE_HARRAS)
end

local function is_work_active()
    if not lasthit.enable:Get() then return false end
    if lasthit.activation_mode:Get() == 1 then return lasthit.work_key:IsToggled() end

    return lasthit.work_key:IsDown()
end

local function cooldown_show_always_enabled()
    return lasthit.enable:Get()
        and lasthit.work_indicator:Get()
        and lasthit.cooldown_indicator:Get()
        and lasthit.cooldown_show_always:Get()
end

local function should_track_incoming_hits()
    return is_work_active() and (target_enemy_enabled() or target_friendly_enabled())
end

function lasthit.DestroyTargetMarkerParticle()
    if not lasthit.target_marker_particle_handle then return end

    Particle.Destroy(lasthit.target_marker_particle_handle)
    lasthit.target_marker_particle_handle = nil
    lasthit.target_marker_target_index = nil
    lasthit.target_marker_particle_index = nil
    lasthit.target_marker_particle_path = nil
    lasthit.target_marker_attachment = nil
end

function lasthit.ClearFocusTarget()
    lasthit.focus_target_index = nil
    lasthit.focus_target_objective = nil
end

lasthit.enable:SetCallback(function()
    local disabled = not lasthit.enable:Get()

    lasthit.work_key:Disabled(disabled)
    lasthit.work_range:Disabled(disabled)
    lasthit.targets:Disabled(disabled)
    lasthit.activation_mode:Disabled(disabled)
    lasthit.move_to_cursor:Disabled(disabled)
    lasthit.idle_actions:Disabled(disabled)
    lasthit.extra_settings:Disabled(disabled)
    lasthit.split_attack_mode:Disabled(disabled)
    lasthit.split_sync_attack:Disabled(disabled)
    lasthit.cancel_user_action:Disabled(disabled)
    lasthit.range_style:Disabled(disabled)
    lasthit.projectile_debug:Disabled(disabled)
    lasthit.order_debug:Disabled(disabled)
    lasthit.debug_logs:Disabled(disabled)
    lasthit.overhead_display:Disabled(disabled)
    lasthit.work_indicator:Disabled(disabled)
    lasthit.work_status_indicator:Disabled(disabled)
    lasthit.cooldown_indicator:Disabled(disabled)
    lasthit.cooldown_show_always:Disabled(disabled)
    lasthit.visualize_target:Disabled(disabled)
    lasthit.target_marker_particle:Disabled(disabled)
    if disabled then
        lasthit.work_key:SetToggled(false)
        order_log = {}
        debug_log_last = {}
        clear_current_order()
        clear_attack_cooldown()
        creep_cache = {}
        incoming_hits = {}
        future_hits = {}
        debug_hits = {}
        lasthit.ClearPendingHeroAttacks()
        lasthit.ClearAttackTransaction()
        lasthit.ClearTowerSimulator()
        lasthit.attack_timing_sample = {}
        lasthit.split_attack_locks = {}
        lasthit.split_sync_pending = {}
        clear_planned_attack()
        next_attack_order_time = 0
        clear_attack_lock()
        lasthit.ClearFocusTarget()
        lasthit.DestroyTargetMarkerParticle()
    end
end, true)

local function destroy_range_particle()
    if not range_particle then return end

    Particle.Destroy(range_particle)
    range_particle = nil
    range_particle_hero_index = nil
end

local function begin_work_hold()
    if work_key_was_down then return end

    work_key_was_down = true
    held_work_range = lasthit.work_range:Get()
    held_particle_path = get_radius_particle_path(lasthit.range_style:Get())
end

local function get_work_radius(hero)
    return NPC.GetAttackRange(hero) + NPC.GetAttackRangeBonus(hero) + (held_work_range or lasthit.work_range:Get() or 0)
end

function lasthit.GetSplitUnitWorkRadius(unit)
    return NPC.GetAttackRange(unit) + NPC.GetAttackRangeBonus(unit) + (held_work_range or lasthit.work_range:Get() or 0)
end

function lasthit.IsUnitInsideWorkRadius(hero, radius, unit)
    return unit and Entity.IsAlive(unit) and Entity.GetAbsOrigin(hero):Distance2D(Entity.GetAbsOrigin(unit)) <= radius
end

function lasthit.IsPredictionEventRelevant(source, target)
    if not should_track_incoming_hits() then return false end

    local hero = Heroes.GetLocal()
    if not hero or not Entity.IsAlive(hero) then return false end

    local radius = get_work_radius(hero)
    if target and lasthit.IsUnitInsideWorkRadius(hero, radius, target) then return true end

    return not target and source and lasthit.IsUnitInsideWorkRadius(hero, radius, source)
end

function lasthit.HasObjectiveCreepInRadius(hero, radius, objective)
    local hero_pos = Entity.GetAbsOrigin(hero)
    local team_num = Entity.GetTeamNum(hero)
    local team_type = objective == OBJECTIVE_DENY and Enum.TeamType.TEAM_FRIEND or Enum.TeamType.TEAM_BOTH
    local creeps = lasthit.GetSupportedCreepsInRadius(hero_pos, radius, team_num, team_type)

    for i = 1, #creeps do
        local creep = creeps[i]
        if not same_entity(creep, hero) and lasthit.IsSupportedCreep(creep) and NPC.IsKillable(creep) then
            if objective == OBJECTIVE_LAST_HIT and not Entity.IsSameTeam(hero, creep) then return true end
            if objective == OBJECTIVE_DENY and Entity.IsSameTeam(hero, creep) then return true end
        end
    end

    return false
end

function lasthit.IsLastHitTargetCreep(hero, creep)
    if not hero or not Entity.IsAlive(hero) or not lasthit.IsSupportedCreep(creep) or not NPC.IsKillable(creep) then return false end

    return not Entity.IsSameTeam(hero, creep)
end

function lasthit.IsDenyTargetCreep(hero, creep)
    if not hero or not Entity.IsAlive(hero) or not creep or same_entity(creep, hero) then return false end
    if not lasthit.IsSupportedCreep(creep) or not NPC.IsKillable(creep) then return false end

    return Entity.IsSameTeam(hero, creep)
end

function lasthit.PrunePredictionsOutsideRadius(hero, radius)
    for source_index, info in pairs(incoming_hits) do
        local target = Entity.Get(info.target_index)
        if not lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
            incoming_hits[source_index] = nil
        end
    end

    for source_index, info in pairs(future_hits) do
        local target = Entity.Get(info.target_index)
        if not lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
            future_hits[source_index] = nil
        end
    end

    for source_index, info in pairs(debug_hits) do
        local target = Entity.Get(info.target_index)
        if not lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
            debug_hits[source_index] = nil
        end
    end

    for source_index, info in pairs(lasthit.pending_hero_attacks) do
        local target = Entity.Get(info.target_index)
        if not lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
            lasthit.pending_hero_attacks[source_index] = nil
        end
    end

    if planned_attack then
        local target = Entity.Get(planned_attack.target_index)
        if not lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
            clear_planned_attack()
        end
    end
end

local function get_attack_point(hero)
    local base_point = tonumber(NPC.GetAttackAnimPoint(hero) or 0) or 0

    local function clamp_uncalibrated_attack_point(point)
        if PREDICT_ATTACK_TIMING.scaled_point then return point end

        local max_point = PREDICT_ATTACK_TIMING.uncalibrated_melee_attack_point_max
        if hero and NPC.IsRanged(hero) then
            max_point = PREDICT_ATTACK_TIMING.uncalibrated_ranged_attack_point_max
        end

        max_point = tonumber(max_point or 0) or 0
        if max_point > 0 and point > max_point then return max_point end

        return point
    end

    if NPC.GetAttackSpeed then
        local attack_speed = tonumber(NPC.GetAttackSpeed(hero, false) or 0) or 0
        if attack_speed > 10 then
            local scaled_point = base_point * 100 / attack_speed
            if scaled_point > 0 and scaled_point <= PREDICT_ATTACK_TIMING.max_release_point then
                return clamp_uncalibrated_attack_point(scaled_point)
            end
        end
    end

    local attack_time = tonumber(NPC.GetAttackTime(hero) or 0) or 0
    local seconds_per_attack = tonumber(NPC.GetSecondsPerAttack(hero, false) or 0) or 0
    if base_point > 0 and attack_time > 0 and seconds_per_attack > 0 then
        local scaled_point = base_point * seconds_per_attack / attack_time
        if scaled_point > 0 and scaled_point <= PREDICT_ATTACK_TIMING.max_release_point then
            return clamp_uncalibrated_attack_point(scaled_point)
        end
    end

    return clamp_uncalibrated_attack_point(base_point)
end

function lasthit.GetScaledAttackPoint(hero)
    if PREDICT_ATTACK_TIMING.scaled_point and PREDICT_ATTACK_TIMING.scaled_point > 0 then return PREDICT_ATTACK_TIMING.scaled_point end

    return get_attack_point(hero)
end

function lasthit.GetServerTickSafe()
    local tick = tonumber(GlobalVars.GetServerTick() or 0) or 0
    if tick <= 0 then return nil end

    return math.floor(tick + 0.5)
end

function lasthit.GetPredictedAttackStartLatency()
    local tick_interval = lasthit.GetPredictionTickInterval and lasthit.GetPredictionTickInterval() or FALLBACK_PREDICTION_TICK
    if PREDICT_ATTACK_TIMING.start_latency_ticks and tick_interval and tick_interval > 0 then
        local predicted_ticks = math.ceil(PREDICT_ATTACK_TIMING.start_latency_ticks - 0.001)
        predicted_ticks = math.max(1, predicted_ticks)
        local tick_latency = predicted_ticks * tick_interval
        if tick_latency >= PREDICT_ATTACK_TIMING.min_start_latency and tick_latency <= PREDICT_ATTACK_TIMING.hard_max_start_latency then
            return math.min(tick_latency, PREDICT_ATTACK_TIMING.max_start_latency)
        end
    end

    return PREDICT_ATTACK_TIMING.start_latency
end

function lasthit.IsOwnAttackTimingCalibrated(hero)
    if not PREDICT_ATTACK_TIMING.start_latency_ticks then return false end
    if hero and NPC.IsRanged(hero) and not PREDICT_ATTACK_TIMING.release_ticks then return false end

    return PREDICT_ATTACK_TIMING.scaled_point ~= nil
end

function lasthit.GetUncalibratedAttackReleasePadding(hero)
    if lasthit.IsOwnAttackTimingCalibrated(hero) then return 0 end

    local padding = tonumber(PREDICT_ATTACK_TIMING.uncalibrated_release_padding or 0) or 0
    return math.max(0, padding)
end

function lasthit.GetOwnAttackReleaseDelay(hero)
    return lasthit.GetScaledAttackPoint(hero) + lasthit.GetPredictedAttackStartLatency() + lasthit.GetUncalibratedAttackReleasePadding(hero)
end

function lasthit.GetOwnAttackEarlyArrivalMargin(hero)
    local tick_interval = lasthit.GetPredictionTickInterval and lasthit.GetPredictionTickInterval() or FALLBACK_PREDICTION_TICK
    local tick_margin = tick_interval and tick_interval > 0 and tick_interval or 0

    if lasthit.IsOwnAttackTimingCalibrated(hero) then return tick_margin end

    local margin = tick_margin + lasthit.GetUncalibratedAttackReleasePadding(hero)

    if not PREDICT_ATTACK_TIMING.scaled_point then
        margin = math.max(margin, tick_margin)
    end
    if hero and NPC.IsRanged(hero) and not PREDICT_ATTACK_TIMING.release_ticks then
        margin = math.max(margin, tick_margin)
    end

    return math.max(0, margin)
end

function lasthit.GetPredictedProjectileImpactBias(hero)
    if not hero or not NPC.IsRanged(hero) then return 0 end

    return tonumber(PREDICT_ATTACK_TIMING.impact_bias or 0) or 0
end

function lasthit.RememberScaledAttackPoint(castpoint)
    local observed = tonumber(castpoint)
    if not observed or observed <= 0 then return end

    if not PREDICT_ATTACK_TIMING.scaled_point then
        PREDICT_ATTACK_TIMING.scaled_point = observed
        return
    end

    PREDICT_ATTACK_TIMING.scaled_point = PREDICT_ATTACK_TIMING.scaled_point + (observed - PREDICT_ATTACK_TIMING.scaled_point) * PREDICT_ATTACK_TIMING.alpha
end

function lasthit.RememberAttackStartLatency(order_time, animation_time, order_tick, animation_tick, setup_delay)
    if not order_time or order_time <= 0 then return end

    local observed = animation_time - order_time
    local observed_ticks = nil
    local tick_interval = lasthit.GetPredictionTickInterval and lasthit.GetPredictionTickInterval() or FALLBACK_PREDICTION_TICK
    if order_tick and animation_tick and animation_tick >= order_tick and tick_interval and tick_interval > 0 then
        observed_ticks = animation_tick - order_tick
        if observed_ticks > 0 then observed = observed_ticks * tick_interval end
    end

    setup_delay = math.max(0, tonumber(setup_delay or 0) or 0)
    if setup_delay > PREDICT_ATTACK_TIMING.max_calibration_setup then return end
    if setup_delay > 0 then
        if setup_delay >= observed - PREDICT_ATTACK_TIMING.min_start_latency then return end
        observed = observed - setup_delay
    end

    if observed < PREDICT_ATTACK_TIMING.min_start_latency or observed > PREDICT_ATTACK_TIMING.hard_max_start_latency then return end
    observed = math.min(observed, PREDICT_ATTACK_TIMING.max_start_latency)

    PREDICT_ATTACK_TIMING.start_latency = PREDICT_ATTACK_TIMING.start_latency + (observed - PREDICT_ATTACK_TIMING.start_latency) * PREDICT_ATTACK_TIMING.alpha
    if observed_ticks and observed_ticks > 0 then
        if not PREDICT_ATTACK_TIMING.start_latency_ticks then
            PREDICT_ATTACK_TIMING.start_latency_ticks = observed_ticks
        else
            PREDICT_ATTACK_TIMING.start_latency_ticks = PREDICT_ATTACK_TIMING.start_latency_ticks + (observed_ticks - PREDICT_ATTACK_TIMING.start_latency_ticks) * PREDICT_ATTACK_TIMING.alpha
        end
    end
end

function lasthit.RememberAttackProjectileRelease(animation_time, projectile_time, animation_tick, projectile_tick)
    if not animation_time or animation_time <= 0 then return end

    local observed = projectile_time - animation_time
    local observed_ticks = nil
    local tick_interval = lasthit.GetPredictionTickInterval and lasthit.GetPredictionTickInterval() or FALLBACK_PREDICTION_TICK
    if animation_tick and projectile_tick and projectile_tick >= animation_tick and tick_interval and tick_interval > 0 then
        observed_ticks = projectile_tick - animation_tick
        if observed_ticks > 0 then observed = observed_ticks * tick_interval end
    end

    if observed < PREDICT_ATTACK_TIMING.min_release_point or observed > PREDICT_ATTACK_TIMING.max_release_point then return end
    lasthit.RememberScaledAttackPoint(observed)
    if observed_ticks and observed_ticks > 0 then
        if not PREDICT_ATTACK_TIMING.release_ticks then
            PREDICT_ATTACK_TIMING.release_ticks = observed_ticks
        else
            PREDICT_ATTACK_TIMING.release_ticks = PREDICT_ATTACK_TIMING.release_ticks + (observed_ticks - PREDICT_ATTACK_TIMING.release_ticks) * PREDICT_ATTACK_TIMING.release_alpha
        end
    end
end

function lasthit.GetPhysicalMultiplierFromArmor(armor)
    armor = tonumber(armor)
    if not armor then return nil end

    local multiplier = 1 - ((0.06 * armor) / (1 + 0.06 * math.abs(armor)))
    return math.max(0, math.min(2, multiplier))
end

function lasthit.GetArmorModifierDebug(target, impact_time)
    if not target or not Entity.IsAlive(target) or not Modifier or not NPC.GetModifiers then return "nil" end

    local mods = NPC.GetModifiers(target) or {}
    local now = GlobalVars.GetCurTime()
    local parts = {}
    local limit = math.max(1, tonumber(lasthit.armor_debug_modifier_limit or 0) or 1)

    for i = 1, #mods do
        local mod = mods[i]
        local name = Modifier.GetName and Modifier.GetName(mod) or nil
        local is_debuff = Modifier.IsDebuff and Modifier.IsDebuff(mod) or false
        if name and (is_debuff or tostring(name):lower():find("armor", 1, true)) then
            local stack = Modifier.GetStackCount and Modifier.GetStackCount(mod) or nil
            local die_time = Modifier.GetDieTime and Modifier.GetDieTime(mod) or nil
            local aura = Modifier.GetProvidedByAura and Modifier.GetProvidedByAura(mod) == true
            local aura_in_range = nil
            if Modifier.IsCurrentlyInAuraRange then
                aura_in_range = Modifier.IsCurrentlyInAuraRange(mod)
            end
            local expires_in = die_time and die_time > now and die_time - now or nil
            local expires_before = impact_time and die_time and die_time > 0 and die_time <= impact_time
            parts[#parts + 1] = ("%s:%s:%s:%s:%s:%s"):format(
                tostring(name),
                tostring(stack or 0),
                debug_number(expires_in, 2),
                tostring(expires_before == true),
                tostring(aura == true),
                tostring(aura_in_range)
            )
            if #parts >= limit then break end
        end
    end

    if #parts == 0 then return "none" end
    return table.concat(parts, "|")
end

function lasthit.GetArmorAffectingModifiers(target)
    local result = {}
    local seen = {}

    if not target or not Entity.IsAlive(target) or not NPC.GetModifiers then return result end

    local properties = {}
    if Enum.ModifierFunction then
        properties = {
            Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
            Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS_UNIQUE,
            Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS_UNIQUE_ACTIVE,
            Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS_POST,
            Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_TOTAL_PERCENTAGE,
            Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BASE_PERCENTAGE,
            Enum.ModifierFunction.MODIFIER_PROPERTY_MIN_PHYSICAL_ARMOR,
            Enum.ModifierFunction.MODIFIER_PROPERTY_IGNORE_PHYSICAL_ARMOR
        }
    end

    local function add_mod(mod)
        if not mod then return end
        local key = tostring(mod)
        if seen[key] then return end
        seen[key] = true
        result[#result + 1] = mod
    end

    for i = 1, #properties do
        local property = properties[i]
        if property then
            local mods = NPC.GetModifiers(target, property) or {}
            for j = 1, #mods do
                add_mod(mods[j])
            end
        end
    end

    if #result == 0 then
        local mods = NPC.GetModifiers(target) or {}
        for i = 1, #mods do
            local mod = mods[i]
            local name = Modifier and Modifier.GetName and Modifier.GetName(mod) or nil
            if name and tostring(name):lower():find("armor", 1, true) then
                add_mod(mod)
            end
        end
    end

    return result
end

function lasthit.GetExpiringArmorModifierBeforeImpact(target, impact_time)
    if not target or not Entity.IsAlive(target) or not impact_time or not Modifier or not NPC.GetModifiers then return nil end

    local now = GlobalVars.GetCurTime()
    if impact_time <= now then return nil end

    local mods = lasthit.GetArmorAffectingModifiers(target)
    for i = 1, #mods do
        local mod = mods[i]
        local name = Modifier.GetName and Modifier.GetName(mod) or nil
        if name then
            local die_time = Modifier.GetDieTime and Modifier.GetDieTime(mod) or nil
            if die_time and die_time > now and die_time <= impact_time then
                return name, die_time
            end
        end
    end

    return nil
end

function lasthit.GetModifierArmorProperty(target, property)
    if not target or not property or not NPC.GetModifierProperty then return nil end

    local value = tonumber(NPC.GetModifierProperty(target, property) or 0) or 0
    return value
end

function lasthit.DebugArmorDamage(source, target, context, impact_time, base_damage, multiplier, damage, armor_total)
    if not lasthit.debug_logs:Get() or not target then return end

    local api_multiplier = NPC.GetArmorDamageMultiplier and tonumber(NPC.GetArmorDamageMultiplier(target)) or nil
    local delta = api_multiplier and multiplier and math.abs(api_multiplier - multiplier) or 0
    local expiring_modifier = impact_time and lasthit.GetExpiringArmorModifierBeforeImpact(target, impact_time) or nil
    local armor_bonus = Enum.ModifierFunction and lasthit.GetModifierArmorProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS) or nil
    local armor_unique = Enum.ModifierFunction and lasthit.GetModifierArmorProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS_UNIQUE) or nil
    local armor_unique_active = Enum.ModifierFunction and lasthit.GetModifierArmorProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS_UNIQUE_ACTIVE) or nil
    local armor_post = Enum.ModifierFunction and lasthit.GetModifierArmorProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS_POST) or nil
    local armor_total_pct = Enum.ModifierFunction and lasthit.GetModifierArmorProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_TOTAL_PERCENTAGE) or nil
    local armor_base_pct = Enum.ModifierFunction and lasthit.GetModifierArmorProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_PHYSICAL_ARMOR_BASE_PERCENTAGE) or nil
    local armor_min = Enum.ModifierFunction and lasthit.GetModifierArmorProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_MIN_PHYSICAL_ARMOR) or nil
    local armor_ignore = Enum.ModifierFunction and lasthit.GetModifierArmorProperty(target, Enum.ModifierFunction.MODIFIER_PROPERTY_IGNORE_PHYSICAL_ARMOR) or nil
    local has_armor_property = (armor_bonus and armor_bonus ~= 0)
        or (armor_unique and armor_unique ~= 0)
        or (armor_unique_active and armor_unique_active ~= 0)
        or (armor_post and armor_post ~= 0)
        or (armor_total_pct and armor_total_pct ~= 0)
        or (armor_base_pct and armor_base_pct ~= 0)
        or (armor_min and armor_min ~= 0)
        or (armor_ignore and armor_ignore ~= 0)
    local interesting_context = context == "tower_sim" or context == "tower_projectile" or context == "tower_setup" or context == "tower_setup_last_hit"
    if delta < lasthit.armor_debug_multiplier_epsilon and not expiring_modifier and not interesting_context then return end

    local armor_bonus_value = NPC.GetPhysicalArmorValue and tonumber(NPC.GetPhysicalArmorValue(target, true)) or nil
    local armor_base_value = armor_total and armor_bonus_value and armor_total - armor_bonus_value or nil
    local armor_main_raw = NPC.GetPhysicalArmorMainValue and tonumber(NPC.GetPhysicalArmorMainValue(target)) or nil
    local reduction = NPC.GetPhysicalDamageReduction and tonumber(NPC.GetPhysicalDamageReduction(target)) or nil
    debug_log("ARMORDBG", tostring(context or "damage") .. ":" .. tostring(Entity.GetIndex(target)), ("ctx=%s src=%s target=%s base=%s damage=%s armor_total=%s armor_base=%s armor_main_raw=%s armor_bonus_value=%s mult_calc=%s mult_api=%s reduction=%s prop_bonus=%s prop_unique=%s prop_unique_active=%s prop_post=%s prop_total_pct=%s prop_base_pct=%s prop_min=%s prop_ignore=%s impact_in=%s mods=%s"):format(
        tostring(context or "damage"),
        debug_unit(source),
        debug_unit(target),
        debug_number(base_damage, 1),
        debug_number(damage, 1),
        debug_number(armor_total, 3),
        debug_number(armor_base_value, 3),
        debug_number(armor_main_raw, 3),
        debug_number(armor_bonus_value, 3),
        debug_number(multiplier, 4),
        debug_number(api_multiplier, 4),
        debug_number(reduction, 4),
        debug_number(armor_bonus, 3),
        debug_number(armor_unique, 3),
        debug_number(armor_unique_active, 3),
        debug_number(armor_post, 3),
        debug_number(armor_total_pct, 3),
        debug_number(armor_base_pct, 3),
        debug_number(armor_min, 3),
        debug_number(armor_ignore, 3),
        debug_number(impact_time and impact_time - GlobalVars.GetCurTime() or nil, 3),
        lasthit.GetArmorModifierDebug(target, impact_time)
    ))
end

function lasthit.GetAttackBaseDamage(source)
    if not source or not Entity.IsAlive(source) then return 0 end

    return tonumber(NPC.GetTrueDamage(source) or 0) or 0
end

function lasthit.GetPhysicalDamageMultiplier(target, impact_time, context)
    if not target or not Entity.IsAlive(target) then return 1, nil, nil end

    local armor = NPC.GetPhysicalArmorValue and tonumber(NPC.GetPhysicalArmorValue(target, false)) or nil
    local armor_source = "armor"
    local expiring_modifier, expiring_time = lasthit.GetExpiringArmorModifierBeforeImpact(target, impact_time)
    if armor and expiring_modifier then
        local armor_without_base = NPC.GetPhysicalArmorValue and tonumber(NPC.GetPhysicalArmorValue(target, true)) or nil
        local base_armor = armor_without_base and armor - armor_without_base or nil
        if base_armor then
            local conservative_armor = math.max(armor, base_armor)
            debug_log("ARMOR_FUTURE_UNSTABLE", tostring(context or "damage") .. ":" .. tostring(Entity.GetIndex(target)), ("action=use_conservative_armor ctx=%s target=%s modifier=%s expires_in=%s current_armor=%s base_armor=%s projected_armor=%s green_armor=%s impact_in=%s"):format(
                tostring(context or "damage"),
                debug_unit(target),
                tostring(expiring_modifier),
                debug_number(expiring_time - GlobalVars.GetCurTime(), 3),
                debug_number(armor, 3),
                debug_number(base_armor, 3),
                debug_number(conservative_armor, 3),
                debug_number(armor_without_base, 3),
                debug_number(impact_time - GlobalVars.GetCurTime(), 3)
            ))
            armor = conservative_armor
            armor_source = "conservative_expiring_armor"
        else
            debug_log("ARMOR_FUTURE_UNSTABLE", tostring(context or "damage") .. ":" .. tostring(Entity.GetIndex(target)), ("action=keep_current ctx=%s target=%s modifier=%s expires_in=%s current_armor=%s green_armor=%s impact_in=%s"):format(
                tostring(context or "damage"),
                debug_unit(target),
                tostring(expiring_modifier),
                debug_number(expiring_time - GlobalVars.GetCurTime(), 3),
                debug_number(armor, 3),
                debug_number(armor_without_base, 3),
                debug_number(impact_time - GlobalVars.GetCurTime(), 3)
            ))
        end
    end

    local manual_multiplier = lasthit.GetPhysicalMultiplierFromArmor(armor)
    if manual_multiplier then return manual_multiplier, armor, armor_source end

    local api_multiplier = NPC.GetArmorDamageMultiplier and tonumber(NPC.GetArmorDamageMultiplier(target)) or nil
    if api_multiplier then return api_multiplier, nil, "api" end

    return 1, nil, "fallback"
end

function lasthit.GetPhysicalAttackDamage(source, target, impact_time, context, base_damage)
    base_damage = tonumber(base_damage or lasthit.GetAttackBaseDamage(source) or 0) or 0
    if base_damage <= 0 or not target or not Entity.IsAlive(target) then return 0 end

    local multiplier, armor_total = lasthit.GetPhysicalDamageMultiplier(target, impact_time, context)
    local damage = base_damage * multiplier
    lasthit.DebugArmorDamage(source, target, context, impact_time, base_damage, multiplier, damage, armor_total)
    return damage
end

local function get_attack_damage_to_target(source, target, impact_time, context, base_damage)
    return lasthit.GetPhysicalAttackDamage(source, target, impact_time, context, base_damage)
end

local function get_cached_hit_damage(source, target, info)
    if info and info.base_damage then
        return get_attack_damage_to_target(source, target, info.impact_time, info.context or "cached", info.base_damage)
    end

    return get_attack_damage_to_target(source, target, info and info.impact_time or nil, info and info.context or "cached")
end

local function get_last_hit_damage(hero, target)
    if target then return get_attack_damage_to_target(hero, target, nil, "own") end

    return NPC.GetTrueDamage(hero)
end

local function is_denyable_health(target, health)
    return health <= Entity.GetMaxHealth(target) * DENY_HEALTH_FRACTION
end

local function get_range_particle_center(hero)
    local pos = Entity.GetAbsOrigin(hero)
    local ground_z = tonumber(World.GetGroundZ(pos.x, pos.y)) or pos.z
    local z = math.max(ground_z, pos.z)

    return Vector(pos.x, pos.y, z + RANGE_GROUND_OFFSET)
end

local function add_order_log(order_name)
    order_log[#order_log + 1] = {
        tick = GlobalVars.GetServerTick(),
        name = order_name
    }

    while #order_log > ORDER_LOG_MAX do
        table.remove(order_log, 1)
    end
end

local function draw_order_log()
    if not lasthit.enable:Get() then return end
    if lasthit.order_debug and not lasthit.order_debug:Get() then return end

    local screen = Render.ScreenSize()
    local bottom_y = math.floor(screen.y * ORDER_LOG_BOTTOM_Y_SCALE)

    for i = #order_log, 1, -1 do
        local line = order_log[i]
        local row = #order_log - i

        Render.Text(
            ORDER_TEXT_FONT,
            ORDER_TEXT_SIZE,
            ("[%s] = %s"):format(format_int(line.tick), line.name),
            Vec2(ORDER_LOG_LEFT_X, bottom_y - row * ORDER_LOG_LINE_HEIGHT),
            ORDER_TEXT_COLOR
        )
    end
end

local function issue_stop_order()
    local player = Players.GetLocal()
    local hero = Heroes.GetLocal()

    if not player or not hero or not Entity.IsAlive(hero) then return end

    Player.PrepareUnitOrders(
        player,
        Enum.UnitOrder.DOTA_UNIT_ORDER_STOP,
        nil,
        Entity.GetAbsOrigin(hero),
        nil,
        Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY,
        hero,
        false,
        false,
        true,
        false,
        nil,
        false
    )
    local now = GlobalVars.GetCurTime()
    next_move_order_time = now + MOVE_ORDER_INTERVAL
    if attack_cooldown_end and attack_cooldown_end > now then
        next_attack_order_time = math.max(next_attack_order_time, attack_cooldown_end)
    else
        next_attack_order_time = math.max(next_attack_order_time, now + ATTACK_CHECK_INTERVAL)
    end
    clear_current_order()
    add_order_log("Стоп")
end

local function finish_attack_lock(send_stop)
    if lasthit.UpdateAttackTransaction then
        lasthit.UpdateAttackTransaction(GlobalVars.GetCurTime())
    end
    clear_attack_lock()
    if send_stop then
        issue_stop_order()
        return true
    end

    return false
end

local function is_attack_locked(now)
    if not attack_target_index then return false end

    local target = Entity.Get(attack_target_index)
    if not target or not Entity.IsAlive(target) then
        return finish_attack_lock(attack_started)
    end

    if not attack_started then
        if now < attack_lock_until then return true end

        clear_attack_lock()
        return false
    end

    if now < attack_lock_until then return true end

    return finish_attack_lock(true)
end

local function find_last_hit_target(hero, radius)
    local hero_pos = Entity.GetAbsOrigin(hero)
    local team_num = Entity.GetTeamNum(hero)
    local creeps = lasthit.GetSupportedCreepsInRadius(hero_pos, radius, team_num, Enum.TeamType.TEAM_BOTH)
    local target = nil
    local target_health = nil

    for i = 1, #creeps do
        local creep = creeps[i]
        if lasthit.IsLastHitTargetCreep(hero, creep) then
            local health = Entity.GetHealth(creep)
            local last_hit_damage = get_last_hit_damage(hero, creep)
            if health <= last_hit_damage and (not target_health or health < target_health) then
                target = creep
                target_health = health
            end
        end
    end

    return target
end

local function find_deny_target(hero, radius)
    local hero_pos = Entity.GetAbsOrigin(hero)
    local team_num = Entity.GetTeamNum(hero)
    local creeps = lasthit.GetSupportedCreepsInRadius(hero_pos, radius, team_num, Enum.TeamType.TEAM_FRIEND)
    local target = nil
    local target_health = nil

    for i = 1, #creeps do
        local creep = creeps[i]
        if lasthit.IsDenyTargetCreep(hero, creep) then
            local health = Entity.GetHealth(creep)
            local deny_damage = get_last_hit_damage(hero, creep)
            if is_denyable_health(creep, health) and health <= deny_damage and (not target_health or health < target_health) then
                target = creep
                target_health = health
            end
        end
    end

    return target
end

local function find_projected_direct_attack_target(hero, radius, now, objective)
    local hero_pos = Entity.GetAbsOrigin(hero)
    local team_num = Entity.GetTeamNum(hero)
    local team_type = objective == OBJECTIVE_DENY and Enum.TeamType.TEAM_FRIEND or Enum.TeamType.TEAM_BOTH
    local creeps = lasthit.GetSupportedCreepsInRadius(hero_pos, radius, team_num, team_type)
    local best = nil
    local best_score = nil

    for i = 1, #creeps do
        local creep = creeps[i]
        local valid_target = objective == OBJECTIVE_LAST_HIT
            and lasthit.IsLastHitTargetCreep(hero, creep)
            or objective == OBJECTIVE_DENY and lasthit.IsDenyTargetCreep(hero, creep)

        if valid_target then
            local hit_delay = get_own_attack_hit_delay and get_own_attack_hit_delay(hero, creep) or nil
            if hit_delay then
                local arrival_time = now + hit_delay
                local current_health = Entity.GetHealth(creep)
                local own_damage = get_attack_damage_to_target(hero, creep, arrival_time, "direct_projected")
                local kill_threshold = lasthit.GetPredictKillThreshold(own_damage, objective)
                local known_damage = lasthit.RefreshAndGetKnownCreepDamageAtArrival(creep, arrival_time, now, objective) or 0
                local projected_health = current_health - known_damage
                local deadline_time, _, deadline_source_index = lasthit.GetKnownTargetDeathDeadlineAfter(creep, objective, now, now, current_health)
                local before_deadline = not lasthit.IsArrivalAfterDeadline(arrival_time, deadline_time)
                local current_killable = current_health > 0 and current_health <= kill_threshold
                local projected_killable = projected_health > 0 and projected_health <= kill_threshold
                local survival_buffer = known_damage > 0 and lasthit.GetDirectIncomingSurvivalBuffer(own_damage) or 0
                local survives_incoming = known_damage <= 0 or projected_health >= survival_buffer
                local direct_projected = false
                local open_time = now
                local open_source_index = nil
                local open_confirmed = true
                local desired_arrival_time = arrival_time
                local ideal_issue_time = now

                if not current_killable and projected_killable and survives_incoming and known_damage > 0 then
                    local opened_at, _, opened_by, opened_confirmed = lasthit.GetKnownCreepKillableOpenTimeBefore(creep, arrival_time, now, objective, kill_threshold)
                    if opened_at then
                        direct_projected = true
                        open_time = opened_at
                        open_source_index = opened_by
                        open_confirmed = opened_confirmed == true
                        desired_arrival_time = open_time + lasthit.GetPredictAfterHitArrivalDelay()
                        ideal_issue_time = desired_arrival_time - hit_delay
                    end
                end

                if known_damage > 0 and projected_health > 0 and projected_health < survival_buffer and (current_killable or projected_killable) then
                    debug_log("DIRECT_REJECT", tostring(objective) .. ":incoming_buffer:" .. tostring(Entity.GetIndex(creep)), ("reason=incoming_buffer obj=%s target=%s hp=%s arrival_in=%s projected=%s known_before=%s buffer=%s own=%s"):format(
                        tostring(objective),
                        debug_unit(creep),
                        format_int(current_health),
                        debug_number(hit_delay, 3),
                        debug_number(projected_health, 1),
                        debug_number(known_damage, 1),
                        debug_number(survival_buffer, 1),
                        debug_number(own_damage, 1)
                    ))
                end

                local can_attack = (current_killable and survives_incoming) or direct_projected
                local valid_deny_health = direct_projected and projected_health or current_health
                local valid_deny = objective ~= OBJECTIVE_DENY or is_denyable_health(creep, valid_deny_health)

                if before_deadline and valid_deny and can_attack and projected_health > 0 then
                    local deadline_score = deadline_time or (arrival_time + 10)
                    local score = deadline_score * 10000 + projected_health
                    if not best_score or score < best_score then
                        best_score = score
                        best = {
                            target = creep,
                            arrival_time = arrival_time,
                            hit_delay = hit_delay,
                            current_health = current_health,
                            own_damage = own_damage,
                            known_damage = known_damage,
                            projected_health = projected_health,
                            deadline_time = deadline_time,
                            deadline_source_index = deadline_source_index,
                            direct_projected = direct_projected,
                            open_time = open_time,
                            open_source_index = open_source_index,
                            open_confirmed = open_confirmed,
                            desired_arrival_time = desired_arrival_time,
                            ideal_issue_time = ideal_issue_time,
                            current_killable = current_killable,
                            survival_buffer = survival_buffer
                        }
                    end
                end
            end
        end
    end

    return best
end

local function find_harras_target(hero)
    local hero_pos = Entity.GetAbsOrigin(hero)
    local attack_range = NPC.GetAttackRange(hero) + NPC.GetAttackRangeBonus(hero)
    local search_range = attack_range + ATTACK_TARGET_EXTRA_RANGE
    local enemies = Entity.GetHeroesInRadius(hero, search_range, Enum.TeamType.TEAM_ENEMY, true, true)
    local target = nil
    local target_distance = nil

    for i = 1, #enemies do
        local enemy = enemies[i]
        if enemy and Entity.IsAlive(enemy) and not Entity.IsSameTeam(hero, enemy) and NPC.IsEntityInRange(hero, enemy, attack_range) then
            local distance = hero_pos:Distance2D(Entity.GetAbsOrigin(enemy))
            if not target_distance or distance < target_distance then
                target = enemy
                target_distance = distance
            end
        end
    end

    return target
end

local is_harras_safe_for_creeps
local issue_attack_order

function lasthit.BuildDirectAttackPlan(hero, radius, now, objective)
    local direct = find_projected_direct_attack_target(hero, radius, now, objective)
    if not direct then return nil end

    local target = direct.target
    local hit_delay = direct.hit_delay or 0
    local arrival_time = direct.arrival_time or (now + hit_delay)
    local current_health = direct.current_health or Entity.GetHealth(target)
    local own_damage = direct.own_damage or get_attack_damage_to_target(hero, target, arrival_time, "own_arrival")
    local deadline_time = direct.deadline_time
    local deadline_source_index = direct.deadline_source_index
    local direct_projected = direct.direct_projected == true
    local ideal_arrival_time = direct_projected and direct.desired_arrival_time or arrival_time
    local ideal_issue_time = direct_projected and direct.ideal_issue_time or now
    local issue_time = direct_projected and ideal_issue_time or now

    return {
        kind = direct_projected and "projected_direct" or "direct",
        direct = not direct_projected,
        direct_projected = direct_projected,
        slot_id = "direct:" .. tostring(Entity.GetIndex(target)),
        source_index = Entity.GetIndex(hero),
        target_index = Entity.GetIndex(target),
        impact_time = direct_projected and direct.open_time or now,
        open_time = direct_projected and direct.open_time or now,
        ideal_arrival_time = ideal_arrival_time,
        latest_arrival_time = deadline_time or arrival_time,
        arrival_time = arrival_time,
        desired_issue_time = ideal_issue_time,
        ideal_issue_time = ideal_issue_time,
        issue_time = issue_time,
        hit_delay = hit_delay,
        deadline_time = deadline_time,
        deadline_source_index = deadline_source_index,
        objective = objective,
        health_after_incoming = direct.projected_health or current_health,
        projected_kill_threshold = lasthit.GetPredictKillThreshold(own_damage, objective),
        projected_health = direct.projected_health,
        known_damage = direct.known_damage,
        survival_buffer = direct.survival_buffer,
        prior_killable = false,
        prior_open_time = direct_projected and direct.open_time or nil,
        prior_open_source_index = direct_projected and direct.open_source_index or nil,
        prior_open_confirmed = not direct_projected or direct.open_confirmed == true,
        future = direct_projected and direct.open_confirmed ~= true or false,
        timeline_slot = direct_projected,
        current_killable = not direct_projected,
        state = lasthit.PLAN_STATE_COMMITTED,
        own_timing_calibrated = lasthit.IsOwnAttackTimingCalibrated(hero)
    }
end

function lasthit.TryDirectAttackPlan(player, hero, radius, now, objective, order_name, current_order)
    local plan = lasthit.BuildDirectAttackPlan(hero, radius, now, objective)
    if not plan then return false end

    local target = Entity.Get(plan.target_index)
    if not target or not Entity.IsAlive(target) then return false end

    local validation_mode = plan.direct_projected and "projected_direct" or "direct"
    local validation = lasthit.ValidatePredictPlan(hero, target, plan, now, objective, validation_mode, Entity.GetHealth(target))
    if not validation.ok or validation.action ~= "fire" then
        local event_name = plan.direct_projected and (validation.action == "hold" and "PROJECTED_DIRECT_HOLD" or "PROJECTED_DIRECT_REJECT") or "DIRECT_REJECT"
        local reason = validation.reason or validation.stale_reason or validation.action or "direct_reject"
        debug_log(event_name, tostring(objective) .. ":" .. tostring(reason) .. ":" .. tostring(plan.target_index), ("reason=%s obj=%s target=%s hp=%s arrival_in=%s desired_arrival_in=%s scheduled_arrival_in=%s issue_late=%s deadline_in=%s projected=%s known_before=%s buffer=%s open_confirmed=%s"):format(
            tostring(reason),
            tostring(objective),
            debug_unit(target),
            format_int(validation.current_health or Entity.GetHealth(target)),
            debug_number(validation.actual_arrival_time and validation.actual_arrival_time - now or nil, 3),
            debug_number(validation.desired_arrival_time and validation.desired_arrival_time - now or nil, 3),
            debug_number(validation.scheduled_arrival_time and validation.scheduled_arrival_time - now or nil, 3),
            debug_number(validation.scheduled_issue_late or validation.issue_late, 3),
            debug_number(plan.deadline_time and plan.deadline_time - now or nil, 3),
            debug_number(validation.projected_health, 1),
            debug_number(validation.known_damage, 1),
            debug_number(validation.direct_survival_buffer or plan.survival_buffer, 1),
            tostring(plan.prior_open_confirmed == true)
        ))
        return false
    end

    lasthit.SetFocusTarget(target, objective)
    clear_planned_attack()
    local event_name = plan.direct_projected and "PROJECTED_DIRECT_FIRE" or "DIRECT_FIRE"
    local attack_order_name = order_name
    if plan.direct_projected then
        attack_order_name = objective == OBJECTIVE_DENY and "Projected Direct Deny" or "Projected Direct Lasthit"
    end
    debug_log(event_name, tostring(objective) .. ":" .. tostring(plan.target_index), ("obj=%s target=%s hp=%s arrival_in=%s desired_arrival_in=%s deadline_in=%s projected=%s known_before=%s buffer=%s open_confirmed=%s"):format(
        tostring(objective),
        debug_unit(target),
        format_int(validation.current_health or Entity.GetHealth(target)),
        debug_number(validation.actual_arrival_time and validation.actual_arrival_time - now or nil, 3),
        debug_number(validation.desired_arrival_time and validation.desired_arrival_time - now or nil, 3),
        debug_number(plan.deadline_time and plan.deadline_time - now or nil, 3),
        debug_number(validation.projected_health, 1),
        debug_number(validation.known_damage, 1),
        debug_number(validation.direct_survival_buffer or plan.survival_buffer, 1),
        tostring(plan.prior_open_confirmed == true)
    ))
    issue_attack_order(player, hero, target, now, attack_order_name, current_order)
    return true
end

issue_attack_order = function(player, hero, target, now, order_name, current_order)
    attack_target_index = Entity.GetIndex(target)
    lasthit.SetFocusTarget(target, current_order)
    attack_started = false
    last_attack_order_time = now
    local predicted_window = lasthit.PredictOwnAttackWindow(hero, target, now)
    local distance = Entity.GetAbsOrigin(hero):Distance2D(Entity.GetAbsOrigin(target))
    local attack_range = NPC.GetAttackRange(hero) + NPC.GetAttackRangeBonus(hero)
    local move_speed = NPC.GetMoveSpeed(hero)
    local in_attack_range = NPC.IsEntityInRange(hero, target, attack_range)
    local move_distance = in_attack_range and 0 or math.max(0, distance - attack_range)
    local move_time = move_speed > 0 and move_distance / move_speed or 0
    local face_time = NPC.GetTimeToFace(hero, target)
    local setup_delay = move_time + face_time
    if predicted_window and predicted_window.setup_delay then
        setup_delay = predicted_window.setup_delay
    end
    attack_lock_until = now + setup_delay + lasthit.GetOwnAttackReleaseDelay(hero) + ATTACK_LOCK_BUFFER
    next_attack_order_time = now + ATTACK_CHECK_INTERVAL
    local transaction = lasthit.StartAttackTransaction(hero, target, now, order_name, current_order, predicted_window)
    if transaction and transaction.next_issue_time then
        next_attack_order_time = math.max(next_attack_order_time, transaction.next_issue_time)
    end
    protect_orders_for_target(attack_target_index, attack_lock_until)

    Player.PrepareUnitOrders(
        player,
        Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_TARGET,
        target,
        Entity.GetAbsOrigin(target),
        nil,
        Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY,
        hero,
        false,
        false,
        false,
        true,
        "LasthitAttack",
        false
    )
    lasthit.attack_timing_sample.last_order_hero_index = Entity.GetIndex(hero)
    lasthit.attack_timing_sample.last_order_time = now
    lasthit.attack_timing_sample.last_order_tick = lasthit.GetServerTickSafe()
    lasthit.attack_timing_sample.last_order_target_index = attack_target_index
    lasthit.attack_timing_sample.last_order_setup_delay = setup_delay
    lasthit.attack_timing_sample.last_order_expire_time = now + setup_delay + PREDICT_ATTACK_TIMING.hard_max_start_latency
    lasthit.attack_timing_sample.last_order_consumed = false

    set_current_order(current_order, order_name or current_order)
    add_order_log(order_name or "Атака")
    debug_log("ORDER_ATTACK", tostring(current_order) .. ":" .. tostring(attack_target_index), ("order=%s current=%s target=%s hp=%s setup=%s next_attack_in=%s lock_in=%s txn=%s impact_in=%s"):format(
        tostring(order_name or "Атака"),
        tostring(current_order),
        debug_unit(target),
        format_int(Entity.GetHealth(target)),
        debug_number(setup_delay, 3),
        debug_number(next_attack_order_time - now, 3),
        debug_number(attack_lock_until - now, 3),
        tostring(transaction and transaction.id or nil),
        debug_number(predicted_window and predicted_window.impact_time and predicted_window.impact_time - now or nil, 3)
    ))
end

local function try_attack_last_hit(player, hero, radius, now)
    if now < next_attack_order_time then return false end
    if not target_enemy_enabled() then return false end

    return lasthit.TryDirectAttackPlan(player, hero, radius, now, OBJECTIVE_LAST_HIT, "Direct Lasthit", "Lasthit")
end

local function try_tower_setup_attack(player, hero, radius, now)
    if now < next_attack_order_time then return false end
    if lasthit.IsPredictPlanBlocking(planned_attack) then return false end
    if not target_enemy_enabled() then return false end

    local plan = lasthit.BuildTowerSetupPlan(hero, radius, now)
    if not plan then return false end

    local target = Entity.Get(plan.target_index)
    if not target or not Entity.IsAlive(target) then return false end

    debug_log("PREDICT_PLAN", "tower_setup:" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("obj=tower_setup src=%s target=%s hp=%s setup_damage=%s last_hit_damage=%s tower_hit_in=%s tower_damage=%s tower_after=%s setup_after_tower=%s setup_arrival_in=%s next_ready_in=%s last_hit_issue_in=%s last_hit_arrival_in=%s deadline_in=%s"):format(
        debug_unit(Entity.Get(plan.source_index)),
        debug_unit(target),
        format_int(Entity.GetHealth(target)),
        debug_number(plan.setup_damage, 1),
        debug_number(plan.last_hit_damage, 1),
        debug_number(plan.tower_impact_time and plan.tower_impact_time - now, 3),
        debug_number(plan.tower_damage, 1),
        debug_number(plan.health_after_tower, 1),
        debug_number(plan.health_after_setup_tower, 1),
        debug_number(plan.setup_arrival_time and plan.setup_arrival_time - now, 3),
        debug_number(plan.next_ready_time and plan.next_ready_time - now, 3),
        debug_number(plan.scheduled_last_hit_issue_time and plan.scheduled_last_hit_issue_time - now, 3),
        debug_number(plan.scheduled_last_hit_arrival_time and plan.scheduled_last_hit_arrival_time - now, 3),
        debug_number(plan.deadline_time and plan.deadline_time - now, 3)
    ))
    debug_log("PREDICT_FIRE", "tower_setup:" .. tostring(plan.target_index), ("obj=tower_setup target=%s hp=%s setup_arrival_in=%s tower_hit_in=%s setup_after_tower=%s deadline_in=%s"):format(
        debug_unit(target),
        format_int(Entity.GetHealth(target)),
        debug_number(plan.setup_arrival_time and plan.setup_arrival_time - now, 3),
        debug_number(plan.tower_impact_time and plan.tower_impact_time - now, 3),
        debug_number(plan.health_after_setup_tower, 1),
        debug_number(plan.deadline_time and plan.deadline_time - now, 3)
    ))

    clear_planned_attack()
    issue_attack_order(player, hero, target, now, lasthit.tower_setup_order_name, "Lasthit")
    return true
end

local function try_attack_deny(player, hero, radius, now)
    if now < next_attack_order_time then return false end
    if not target_friendly_enabled() then return false end

    return lasthit.TryDirectAttackPlan(player, hero, radius, now, OBJECTIVE_DENY, "Direct Deny", "Deny")
end

local function try_attack_harras(player, hero, now)
    if now < next_attack_order_time then return false end
    if lasthit.IsPredictPlanBlocking(planned_attack) or not idle_harras_enabled() then return false end

    local target = find_harras_target(hero)
    if not target then return false end

    if not is_harras_safe_for_creeps(hero, get_work_radius(hero), now) then return false end

    issue_attack_order(player, hero, target, now, "Харасс", "Harras")
    return true
end

function lasthit.PruneSplitAttackLocks(now)
    for unit_index, lock in pairs(lasthit.split_attack_locks) do
        local unit = Entity.Get(unit_index)
        local target = lock and lock.target_index and Entity.Get(lock.target_index) or nil
        if not lock
            or now >= (lock.until_time or 0)
            or not unit
            or not target
            or not Entity.IsAlive(unit)
            or not Entity.IsAlive(target) then
            lasthit.split_attack_locks[unit_index] = nil
            lasthit.split_sync_pending[unit_index] = nil
        end
    end
end

function lasthit.IsSplitUnitLocked(unit, now)
    if not unit then return false end

    local unit_index = Entity.GetIndex(unit)
    local lock = lasthit.split_attack_locks[unit_index]
    if not lock then return false end

    local target = lock.target_index and Entity.Get(lock.target_index) or nil
    if now >= (lock.until_time or 0) or not target or not Entity.IsAlive(target) then
        lasthit.split_attack_locks[unit_index] = nil
        lasthit.split_sync_pending[unit_index] = nil
        return false
    end

    return true
end

function lasthit.FilterSplitUnlockedUnits(units, now)
    if not units then return nil end

    local filtered = {}
    for i = 1, #units do
        local unit = units[i]
        if unit and Entity.IsAlive(unit) and not lasthit.IsSplitUnitLocked(unit, now) then
            filtered[#filtered + 1] = unit
        end
    end

    return filtered
end

function lasthit.IsSplitUnitControllable(unit, player_id)
    if not unit or not player_id or player_id < 0 then return false end

    if Entity.IsControllableByPlayer then
        local ok, result = pcall(Entity.IsControllableByPlayer, unit, player_id)
        if ok and result == true then return true end
    end

    if NPC.IsControllableByPlayer then
        local ok, result = pcall(NPC.IsControllableByPlayer, unit, player_id)
        if ok and result == true then return true end
    end

    return false
end

function lasthit.CollectSplitAttackUnits(player, hero, now)
    local selected = Player.GetSelectedUnits(player)
    local units = {}
    if not selected then
        debug_log("SPLIT_UNIT_REJECT", "selected", "reason=no_selected_units")
        return units
    end

    local player_id = nil
    if Hero and Hero.GetPlayerID then
        player_id = Hero.GetPlayerID(hero)
    end
    if not player_id or player_id < 0 then
        player_id = Player.GetPlayerID(player)
    end
    if not player_id or player_id < 0 then return units end

    local seen = {}
    local selected_count = 0
    for key, value in pairs(selected) do
        selected_count = selected_count + 1
        local unit = nil
        local ok_value = value and pcall(Entity.IsAlive, value)
        if ok_value then
            unit = value
        else
            local ok_key = key and pcall(Entity.IsAlive, key)
            if ok_key then unit = key end
        end
        if unit and Entity.IsAlive(unit) and Entity.IsSameTeam(hero, unit) then
            local unit_index = Entity.GetIndex(unit)
            local controllable = lasthit.IsSplitUnitControllable(unit, player_id)
            if not seen[unit_index]
                and not same_entity(unit, hero)
                and not lasthit.IsSplitUnitLocked(unit, now)
                and controllable then
                seen[unit_index] = true
                units[#units + 1] = unit
            elseif not seen[unit_index] and not controllable then
                debug_log("SPLIT_UNIT_REJECT", tostring(unit_index), ("reason=not_controllable unit=%s player_id=%s"):format(
                    debug_unit(unit),
                    tostring(player_id)
                ))
            end
        end
    end
    if #units == 0 then
        debug_log("SPLIT_UNIT_REJECT", "none", ("reason=no_eligible_units selected=%s player_id=%s"):format(
            format_int(selected_count),
            tostring(player_id)
        ))
    end

    return units
end

function lasthit.CollectSplitReadyCreeps(hero, units)
    local team_num = Entity.GetTeamNum(hero)
    local targets = {}
    local seen = {}

    for unit_i = 1, #units do
        local unit = units[unit_i]
        if unit and Entity.IsAlive(unit) then
            local unit_pos = Entity.GetAbsOrigin(unit)
            local radius = lasthit.GetSplitUnitWorkRadius(unit)
            local creeps = lasthit.GetSupportedCreepsInRadius(unit_pos, radius, team_num, Enum.TeamType.TEAM_BOTH)
            for creep_i = 1, #creeps do
                local creep = creeps[creep_i]
                if lasthit.IsLastHitTargetCreep(hero, creep) then
                    local creep_index = Entity.GetIndex(creep)
                    if not seen[creep_index] then
                        seen[creep_index] = true
                        targets[#targets + 1] = creep
                    end
                end
            end
        end
    end

    return targets
end

function lasthit.BuildSplitAssignmentCandidate(unit, creep)
    local health = Entity.GetHealth(creep)

    local attack_range = (tonumber(NPC.GetAttackRange(unit)) or 0) + (tonumber(NPC.GetAttackRangeBonus(unit)) or 0)
    local distance = Entity.GetAbsOrigin(unit):Distance2D(Entity.GetAbsOrigin(creep))
    if distance > lasthit.GetSplitUnitWorkRadius(unit) then return nil end

    local in_range = NPC.IsEntityInRange(unit, creep, attack_range)
    local walk_distance = in_range and 0 or math.max(0, distance - attack_range)
    local move_speed = tonumber(NPC.GetMoveSpeed(unit)) or 0
    local walk_time = move_speed > 0 and walk_distance / move_speed or 0
    local face_time = tonumber(NPC.GetTimeToFace(unit, creep)) or 0
    local setup_time = walk_time + face_time
    local impact_time = lasthit.GetSplitAttackImpactTime(unit, creep, GlobalVars.GetCurTime(), setup_time)
    local damage = get_attack_damage_to_target(unit, creep, impact_time, "split")
    if health > damage then return nil end

    return {
        unit = unit,
        creep = creep,
        unit_index = Entity.GetIndex(unit),
        creep_index = Entity.GetIndex(creep),
        in_range_rank = in_range and 0 or 1,
        setup_time = setup_time,
        impact_time = impact_time,
        overkill = damage - health,
        health = health,
        damage = damage
    }
end

function lasthit.IsSplitAllUnitsMode()
    return lasthit.split_attack_mode and lasthit.split_attack_mode:Get() == 1
end

function lasthit.IsSplitSyncEnabled()
    return lasthit.split_sync_attack and lasthit.split_sync_attack:Get() == true
end

function lasthit.BuildSplitAssignments(units, creeps, use_all_units)
    local candidates = {}
    for unit_i = 1, #units do
        local unit = units[unit_i]
        for creep_i = 1, #creeps do
            local creep = creeps[creep_i]
            local candidate = lasthit.BuildSplitAssignmentCandidate(unit, creep)
            if candidate then candidates[#candidates + 1] = candidate end
        end
    end

    table.sort(candidates, function(a, b)
        if a.in_range_rank ~= b.in_range_rank then return a.in_range_rank < b.in_range_rank end
        if math.abs(a.setup_time - b.setup_time) > 0.001 then return a.setup_time < b.setup_time end
        if math.abs(a.overkill - b.overkill) > 0.001 then return a.overkill < b.overkill end
        if a.health ~= b.health then return a.health < b.health end
        if a.unit_index ~= b.unit_index then return a.unit_index < b.unit_index end

        return a.creep_index < b.creep_index
    end)

    local used_units = {}
    local used_creeps = {}
    local assignments = {}
    for i = 1, #candidates do
        local candidate = candidates[i]
        if not used_units[candidate.unit_index] and not used_creeps[candidate.creep_index] then
            used_units[candidate.unit_index] = true
            used_creeps[candidate.creep_index] = true
            assignments[#assignments + 1] = candidate
        end
    end

    if use_all_units then
        for i = 1, #candidates do
            local candidate = candidates[i]
            if not used_units[candidate.unit_index] then
                used_units[candidate.unit_index] = true
                assignments[#assignments + 1] = candidate
            end
        end
    end

    return assignments
end

function lasthit.IssueSplitAttackOrder(player, unit, creep, now, assignment)
    local unit_index = Entity.GetIndex(unit)
    local creep_index = Entity.GetIndex(creep)
    local release_delay = lasthit.GetOwnAttackReleaseDelay(unit)
    local lock_time = math.max(lasthit.split_attack_order_interval, release_delay) + lasthit.split_attack_lock_buffer

    Player.PrepareUnitOrders(
        player,
        Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_TARGET,
        creep,
        Entity.GetAbsOrigin(creep),
        nil,
        Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_PASSED_UNIT_ONLY,
        unit,
        false,
        false,
        false,
        true,
        lasthit.split_attack_order_id,
        false
    )

    lasthit.split_attack_locks[unit_index] = {
        target_index = creep_index,
        until_time = now + lock_time
    }
    debug_log("SPLIT_READY_ATTACK", tostring(unit_index) .. ":" .. tostring(creep_index), ("unit=%s target=%s hp=%s damage=%s setup=%s overkill=%s lock_in=%s"):format(
        debug_unit(unit),
        debug_unit(creep),
        format_int(assignment and assignment.health or Entity.GetHealth(creep)),
        debug_number(assignment and assignment.damage or get_attack_damage_to_target(unit, creep, assignment and assignment.impact_time or nil, "split_fire"), 1),
        debug_number(assignment and assignment.setup_time or 0, 3),
        debug_number(assignment and assignment.overkill or 0, 1),
        debug_number(lock_time, 3)
    ))

    return true
end

function lasthit.QueueSplitSyncAttack(unit, creep, now, assignment, delay)
    if not unit or not creep or not assignment then return false end

    delay = tonumber(delay) or 0
    if delay <= lasthit.split_sync_issue_epsilon then return false end

    local unit_index = Entity.GetIndex(unit)
    local creep_index = Entity.GetIndex(creep)
    local release_delay = lasthit.GetOwnAttackReleaseDelay(unit)
    local lock_time = delay + math.max(lasthit.split_attack_order_interval, release_delay) + lasthit.split_attack_lock_buffer

    lasthit.split_sync_pending[unit_index] = {
        target_index = creep_index,
        issue_time = now + delay,
        expire_time = now + delay + 0.20,
        assignment = {
            health = assignment.health,
            damage = assignment.damage,
            setup_time = assignment.setup_time,
            impact_time = lasthit.GetSplitAttackImpactTime(unit, creep, now, assignment.setup_time, delay),
            overkill = assignment.overkill
        }
    }
    lasthit.split_attack_locks[unit_index] = {
        target_index = creep_index,
        until_time = now + lock_time
    }
    debug_log("SPLIT_SYNC_HOLD", tostring(unit_index) .. ":" .. tostring(creep_index), ("unit=%s target=%s delay=%s setup=%s lock_in=%s"):format(
        debug_unit(unit),
        debug_unit(creep),
        debug_number(delay, 3),
        debug_number(assignment.setup_time, 3),
        debug_number(lock_time, 3)
    ))

    return true
end

function lasthit.FireDueSplitSyncAttacks(player, now)
    if not lasthit.IsSplitSyncEnabled() then
        lasthit.split_sync_pending = {}
        return 0
    end

    local fired = 0
    for unit_index, pending in pairs(lasthit.split_sync_pending) do
        local unit = Entity.Get(unit_index)
        local creep = pending and pending.target_index and Entity.Get(pending.target_index) or nil
        if not pending
            or not unit
            or not creep
            or not Entity.IsAlive(unit)
            or not Entity.IsAlive(creep)
            or now > (pending.expire_time or 0) then
            lasthit.split_sync_pending[unit_index] = nil
            lasthit.split_attack_locks[unit_index] = nil
            debug_log("SPLIT_SYNC_ABORT", tostring(unit_index), "reason=expired_or_dead")
        elseif now >= (pending.issue_time or 0) then
            lasthit.split_sync_pending[unit_index] = nil
            local impact_time = lasthit.GetSplitAttackImpactTime(unit, creep, now, pending.assignment and pending.assignment.setup_time or 0)
            local damage = get_attack_damage_to_target(unit, creep, impact_time, "split_recheck")
            if Entity.GetAbsOrigin(unit):Distance2D(Entity.GetAbsOrigin(creep)) <= lasthit.GetSplitUnitWorkRadius(unit)
                and Entity.GetHealth(creep) <= damage then
                pending.assignment.damage = damage
                pending.assignment.impact_time = impact_time
                pending.assignment.health = Entity.GetHealth(creep)
                pending.assignment.overkill = damage - pending.assignment.health
                if lasthit.IssueSplitAttackOrder(player, unit, creep, now, pending.assignment) then
                    fired = fired + 1
                    debug_log("SPLIT_SYNC_FIRE", tostring(unit_index) .. ":" .. tostring(pending.target_index), ("unit=%s target=%s late=%s"):format(
                        debug_unit(unit),
                        debug_unit(creep),
                        debug_number(now - pending.issue_time, 3)
                    ))
                end
            else
                lasthit.split_attack_locks[unit_index] = nil
                debug_log("SPLIT_SYNC_ABORT", tostring(unit_index) .. ":" .. tostring(pending.target_index), ("reason=no_longer_ready unit=%s target=%s hp=%s damage=%s"):format(
                    debug_unit(unit),
                    debug_unit(creep),
                    format_int(Entity.GetHealth(creep)),
                    debug_number(damage, 1)
                ))
            end
        end
    end

    return fired
end

function lasthit.TrySplitReadyLastHits(player, hero, radius, now)
    if not target_enemy_enabled() then
        lasthit.split_sync_pending = {}
        return false
    end

    lasthit.PruneSplitAttackLocks(now)
    local fired_sync = lasthit.FireDueSplitSyncAttacks(player, now)

    local units = lasthit.CollectSplitAttackUnits(player, hero, now)
    if #units == 0 then return fired_sync > 0 end

    local creeps = lasthit.CollectSplitReadyCreeps(hero, units)
    if #creeps == 0 then return fired_sync > 0 end

    local all_units_mode = lasthit.IsSplitAllUnitsMode()
    local sync_enabled = lasthit.IsSplitSyncEnabled()
    local assignments = lasthit.BuildSplitAssignments(units, creeps, all_units_mode)
    if #assignments == 0 then return fired_sync > 0 end

    local max_setup_time = 0
    if sync_enabled and #assignments > 1 then
        for i = 1, #assignments do
            max_setup_time = math.max(max_setup_time, assignments[i].setup_time or 0)
        end
    end

    debug_log("SPLIT_READY_POOL", "pool", ("mode=%s sync=%s units=%s creeps=%s assignments=%s main_radius=%s max_setup=%s"):format(
        all_units_mode and SPLIT_ATTACK_MODE_ALL or SPLIT_ATTACK_MODE_NEEDED,
        tostring(sync_enabled),
        format_int(#units),
        format_int(#creeps),
        format_int(#assignments),
        debug_number(radius, 1),
        debug_number(max_setup_time, 3)
    ))

    local issued = 0
    local queued = 0
    for i = 1, #assignments do
        local assignment = assignments[i]
        if assignment.unit
            and assignment.creep
            and Entity.IsAlive(assignment.unit)
            and Entity.IsAlive(assignment.creep)
            and not lasthit.IsSplitUnitLocked(assignment.unit, now) then
            local impact_time = lasthit.GetSplitAttackImpactTime(assignment.unit, assignment.creep, now, assignment.setup_time)
            local damage = get_attack_damage_to_target(assignment.unit, assignment.creep, impact_time, "split_fire")
            if Entity.GetHealth(assignment.creep) <= damage then
                assignment.impact_time = impact_time
                assignment.damage = damage
                assignment.health = Entity.GetHealth(assignment.creep)
                assignment.overkill = damage - assignment.health
                local sync_delay = 0
                if sync_enabled and max_setup_time > 0 then
                    sync_delay = math.min(lasthit.split_sync_max_hold, math.max(0, max_setup_time - (assignment.setup_time or 0)))
                end

                if sync_delay > lasthit.split_sync_issue_epsilon and lasthit.QueueSplitSyncAttack(assignment.unit, assignment.creep, now, assignment, sync_delay) then
                    queued = queued + 1
                elseif lasthit.IssueSplitAttackOrder(player, assignment.unit, assignment.creep, now, assignment) then
                    issued = issued + 1
                end
            end
        end
    end

    if issued + queued <= 0 then return fired_sync > 0 end

    set_current_order("Lasthit", "Split Lasthit x" .. tostring(issued + queued))
    add_order_log("Split Lasthit x" .. tostring(issued + queued))
    return true
end

local function clean_creep_name(unit_name)
    return tostring(unit_name or "creep")
        :gsub("^npc_dota_", "")
        :gsub("^creep_", "")
        :gsub("^badguys", "dire")
        :gsub("^goodguys", "radiant")
        :gsub("_", " ")
end

local function get_healthbar_world_pos(unit)
    return Entity.GetAbsOrigin(unit) + Vector(0, 0, NPC.GetHealthBarOffset(unit, true))
end

local function get_ui_scale()
    local scale_percent = MENU_SCALE_BASE
    if Menu and Menu.Scale then
        scale_percent = tonumber(Menu.Scale()) or MENU_SCALE_BASE
    end
    if scale_percent <= 3 then
        scale_percent = scale_percent * MENU_SCALE_BASE
    end

    return math.max(UI_SCALE_MIN, math.min(UI_SCALE_MAX, scale_percent / MENU_SCALE_BASE))
end

local function get_screen_height()
    if not Render or not Render.ScreenSize then return 0 end

    local screen_size = Render.ScreenSize()
    return screen_size and tonumber(screen_size.y) or 0
end

local function get_resolution_scale_t()
    local height = get_screen_height()
    if height <= 0 then height = BASE_SCREEN_HEIGHT end
    local t = (height - BASE_SCREEN_HEIGHT) / BASE_SCREEN_HEIGHT

    return math.max(0, math.min(1, t))
end

local function get_hero_order_screen_scale()
    local t = get_resolution_scale_t()

    return HERO_ORDER_MIN_SCREEN_SCALE + (1 - HERO_ORDER_MIN_SCREEN_SCALE) * t
end

local function get_creep_box_layout()
    local scale = get_ui_scale() * (1 + get_resolution_scale_t() * 0.05)

    return {
        font_size = math.floor(CREEP_BOX_FONT_SIZE * scale + 0.5),
        line_height = math.floor(CREEP_BOX_LINE_HEIGHT * scale + 0.5),
        padding = math.floor(CREEP_BOX_PADDING * scale + 0.5),
        column_gap = math.floor(CREEP_BOX_COLUMN_GAP * scale + 0.5),
        screen_gap = math.floor(CREEP_BOX_SCREEN_GAP * scale + 0.5)
    }
end

local function update_creep_cache(hero, radius, now)
    if now < next_creep_scan_time then return end

    next_creep_scan_time = now + CREEP_SCAN_INTERVAL
    creep_cache = {}

    local hero_pos = Entity.GetAbsOrigin(hero)
    local team_num = Entity.GetTeamNum(hero)
    local units = lasthit.GetSupportedCreepsInRadius(hero_pos, radius, team_num, Enum.TeamType.TEAM_BOTH)

    for i = 1, #units do
        local unit = units[i]
        if lasthit.IsSupportedCreep(unit) then
            creep_cache[#creep_cache + 1] = Entity.GetIndex(unit)
        end
    end
end

local function is_lane_creep(unit)
    return lasthit.IsSupportedCreep(unit)
end

function lasthit.SetFocusTarget(target, objective)
    if not is_lane_creep(target) then return end

    lasthit.focus_target_index = Entity.GetIndex(target)
    lasthit.focus_target_objective = objective
end

function lasthit.GetFocusTarget()
    local target = lasthit.focus_target_index and Entity.Get(lasthit.focus_target_index) or nil
    if is_lane_creep(target) then return target end

    lasthit.ClearFocusTarget()
    return nil
end

local function is_ranged_lane_creep(unit)
    return is_lane_creep(unit) and NPC.IsRanged(unit)
end

local function is_melee_lane_creep(unit)
    return is_lane_creep(unit) and not NPC.IsRanged(unit)
end

local function is_attack_target_in_range(source, target)
    local attack_range = NPC.GetAttackRange(source) + NPC.GetAttackRangeBonus(source) + ATTACK_TARGET_EXTRA_RANGE

    return Entity.GetAbsOrigin(source):Distance2D(Entity.GetAbsOrigin(target)) <= attack_range
end

local function is_cached_prediction_outside_radius(hero, radius, info)
    if not hero or not radius or not info then return false end

    local target = Entity.Get(info.target_index)
    return not lasthit.IsUnitInsideWorkRadius(hero, radius, target)
end

local function clean_incoming_hits(now, hero, radius)
    for source_index, info in pairs(incoming_hits) do
        local source = Entity.Get(source_index)
        local target = Entity.Get(info.target_index)
        if is_cached_prediction_outside_radius(hero, radius, info) or not source or not target or not Entity.IsAlive(source) or not Entity.IsAlive(target) or not lasthit.IsTimeAfterNowByTick(info.impact_time, now) then
            incoming_hits[source_index] = nil
        end
    end
end

local function clean_future_hits(now, hero, radius)
    for source_index, info in pairs(future_hits) do
        local source = Entity.Get(source_index)
        local target = Entity.Get(info.target_index)
        if is_cached_prediction_outside_radius(hero, radius, info) or not source or not target or not Entity.IsAlive(source) or not Entity.IsAlive(target) or not info.ready_time or now > info.ready_time + FUTURE_ATTACK_READY_GRACE then
            future_hits[source_index] = nil
        end
    end
end

local function clean_debug_hits(now, hero, radius)
    for source_index, info in pairs(debug_hits) do
        local source = Entity.Get(source_index)
        local target = Entity.Get(info.target_index)
        local expire_time = info.impact_time or (info.release_time and info.release_time + 1.5)
        if is_cached_prediction_outside_radius(hero, radius, info) or not source or not target or not Entity.IsAlive(source) or not Entity.IsAlive(target) or not expire_time or expire_time < now then
            debug_hits[source_index] = nil
        end
    end
end

local function get_projectile_hit_distance(source, target, max_distance)
    local distance = Entity.GetAbsOrigin(source):Distance2D(Entity.GetAbsOrigin(target))
    local collision_size = NPC.GetProjectileCollisionSize(target) or NPC.GetHullRadius(target) or 0

    distance = math.max(0, distance - collision_size)
    if max_distance then
        distance = math.min(distance, max_distance)
    end

    return distance
end

local function get_projectile_travel_sample(source, target, max_distance, speed)
    local projectile_speed = tonumber(speed) or NPC.GetAttackProjectileSpeed(source)
    if not projectile_speed or projectile_speed <= 0 then return nil end

    local distance = get_projectile_hit_distance(source, target, max_distance)
    return distance / projectile_speed, distance, projectile_speed
end

local function get_projectile_travel_time(source, target, max_distance, speed)
    local travel = get_projectile_travel_sample(source, target, max_distance, speed)
    return travel
end

function lasthit.GetSplitAttackImpactTime(unit, creep, now, setup_time, issue_delay)
    if not unit or not creep then return nil end

    now = tonumber(now) or GlobalVars.GetCurTime()
    local impact_time = now
        + math.max(0, tonumber(issue_delay) or 0)
        + math.max(0, tonumber(setup_time) or 0)
        + lasthit.GetOwnAttackReleaseDelay(unit)

    if NPC.IsRanged(unit) then
        local projectile_travel = get_projectile_travel_time(unit, creep)
        if projectile_travel then
            impact_time = impact_time + projectile_travel
        end
    end

    return impact_time
end

function lasthit.RememberAttackProjectileImpact(source, target, projectile_time, move_speed, max_impact_time)
    if not source or not target or not NPC.IsRanged(source) then return end
    projectile_time = tonumber(projectile_time)
    max_impact_time = tonumber(max_impact_time)
    if not projectile_time or not max_impact_time or max_impact_time <= projectile_time then return end

    local predicted_travel = get_projectile_travel_time(source, target, nil, move_speed)
    if not predicted_travel then return end

    local observed_travel = max_impact_time - projectile_time
    if observed_travel <= 0 or observed_travel > 3 then return end

    local observed_bias = observed_travel - predicted_travel
    if observed_bias < PREDICT_ATTACK_TIMING.min_impact_bias or observed_bias > PREDICT_ATTACK_TIMING.max_impact_bias then return end

    PREDICT_ATTACK_TIMING.impact_bias = PREDICT_ATTACK_TIMING.impact_bias + (observed_bias - PREDICT_ATTACK_TIMING.impact_bias) * PREDICT_ATTACK_TIMING.impact_bias_alpha

    debug_log("ATTACK_PROJECTILE_TIMING", tostring(Entity.GetIndex(target)), ("target=%s predicted_travel=%s observed_travel=%s observed_bias=%s impact_bias=%s max_impact_in=%s"):format(
        debug_unit(target),
        debug_number(predicted_travel, 3),
        debug_number(observed_travel, 3),
        debug_number(observed_bias, 3),
        debug_number(PREDICT_ATTACK_TIMING.impact_bias, 3),
        debug_number(max_impact_time - projectile_time, 3)
    ))
end

local function estimate_projectile_impact_time_from_entities(data, projectile_time)
    local now = tonumber(projectile_time) or GlobalVars.GetCurTime()
    local max_impact_time = tonumber(data.maxImpactTime)
    local projectile_travel, projectile_distance, projectile_speed = get_projectile_travel_sample(data.source, data.target, nil, data.moveSpeed)

    if max_impact_time and max_impact_time > now and max_impact_time - now < 5 then
        return max_impact_time, max_impact_time - now, projectile_distance, projectile_speed, "api"
    end

    if not projectile_travel then return nil end

    return now + projectile_travel, projectile_travel, projectile_distance, projectile_speed, "calculated"
end

function lasthit.IsPredictDamageSourceValidForObjective(hero, source, target, objective)
    hero = hero or Heroes.GetLocal()
    if not hero or not Entity.IsAlive(hero) or not source or not target or not Entity.IsAlive(source) or not Entity.IsAlive(target) or not is_lane_creep(target) then return false end

    if objective == OBJECTIVE_LAST_HIT then
        if not target_enemy_enabled() or Entity.IsSameTeam(hero, target) then return false end
        if Entity.IsSameTeam(hero, source) and not Entity.IsSameTeam(source, target) then return true end
        if Entity.IsHero(source) and Entity.IsSameTeam(source, target) then return true end
        return false
    end

    if objective == OBJECTIVE_DENY then
        if not target_friendly_enabled() or not Entity.IsSameTeam(hero, target) or same_entity(hero, target) then return false end
        if not Entity.IsSameTeam(hero, source) and not Entity.IsSameTeam(source, target) then return true end
        if Entity.IsHero(source) and Entity.IsSameTeam(source, target) then return true end
        return false
    end

    return false
end

function lasthit.IsPredictTargetValidForObjective(hero, target, objective)
    hero = hero or Heroes.GetLocal()
    if not hero or not Entity.IsAlive(hero) or not target or not Entity.IsAlive(target) or not is_lane_creep(target) or not NPC.IsKillable(target) then return false end

    if objective == OBJECTIVE_LAST_HIT then
        return target_enemy_enabled() and not Entity.IsSameTeam(hero, target)
    end

    if objective == OBJECTIVE_DENY then
        return target_friendly_enabled() and Entity.IsSameTeam(hero, target) and not same_entity(hero, target)
    end

    return false
end

local function get_hit_objective(source, target)
    local hero = Heroes.GetLocal()
    if not hero or not Entity.IsAlive(hero) then return nil end

    if lasthit.IsPredictDamageSourceValidForObjective(hero, source, target, OBJECTIVE_LAST_HIT) then return OBJECTIVE_LAST_HIT end
    if lasthit.IsPredictDamageSourceValidForObjective(hero, source, target, OBJECTIVE_DENY) then return OBJECTIVE_DENY end
end

function lasthit.IsHeroAttackPredictionSource(source)
    if not source or not Entity.IsAlive(source) or not Entity.IsHero(source) then return false end

    local hero = Heroes.GetLocal()
    return not hero or not same_entity(source, hero)
end

function lasthit.FindHeroAttackCreepTarget(source)
    if not source or not Entity.IsAlive(source) then return nil end

    local search_range = NPC.GetAttackRange(source) + NPC.GetAttackRangeBonus(source) + ATTACK_TARGET_EXTRA_RANGE
    local target = NPC.FindFacingNPC(source, source, Enum.TeamType.TEAM_BOTH, PROJECTILE_FACE_ANGLE, search_range)
    if is_lane_creep(target) then return target end
end

function lasthit.IsHeroAttackStillValid(source, target, info)
    if not info or not lasthit.IsHeroAttackPredictionSource(source) or not is_lane_creep(target) then return false end
    if not lasthit.IsPredictDamageSourceValidForObjective(nil, source, target, info.objective) then return false end
    if not is_attack_target_in_range(source, target) then return false end

    return same_entity(lasthit.FindHeroAttackCreepTarget(source), target)
end

function lasthit.RememberHeroAttackAnimation(source, castpoint)
    if not lasthit.IsHeroAttackPredictionSource(source) then return end

    local source_index = Entity.GetIndex(source)
    local target = lasthit.FindHeroAttackCreepTarget(source)
    if not target then
        debug_log("PREDICT_REJECT", "hero_anim:no_target:" .. tostring(source_index), ("reason=no_hero_creep_target kind=hero_animation src=%s castpoint=%s"):format(
            debug_unit(source),
            debug_number(tonumber(castpoint), 3)
        ))
        return
    end
    if not lasthit.IsPredictionEventRelevant(source, target) then return end

    local release_delay = tonumber(castpoint) or NPC.GetAttackAnimPoint(source)
    if not release_delay or release_delay <= 0 then
        debug_log("PREDICT_REJECT", "hero_anim:no_release:" .. tostring(source_index) .. ":" .. tostring(Entity.GetIndex(target)), ("reason=no_release_delay kind=hero_animation src=%s target=%s"):format(
            debug_unit(source),
            debug_unit(target)
        ))
        return
    end

    local objective = get_hit_objective(source, target)
    if not objective then return end

    local now = GlobalVars.GetCurTime()
    local target_index = Entity.GetIndex(target)
    lasthit.pending_hero_attacks[source_index] = {
        target_index = target_index,
        release_time = now + release_delay,
        hit_type = NPC.IsRanged(source) and "ranged" or "melee",
        objective = objective
    }

    debug_log("PREDICT_SEEN_ATTACK", "hero_anim:" .. tostring(source_index) .. ":" .. tostring(target_index), ("kind=hero_animation src=%s target=%s obj=%s hit_type=%s release_in=%s hp=%s damage=%s"):format(
        debug_unit(source),
        debug_unit(target),
        tostring(objective),
        NPC.IsRanged(source) and "ranged" or "melee",
        debug_number(release_delay, 3),
        format_int(Entity.GetHealth(target)),
        debug_number(get_attack_damage_to_target(source, target, now + release_delay, "hero_animation"), 1)
    ))
end

function lasthit.CommitHeroAttackPrediction(source, target, impact_time, objective, hit_type, release_time, predicted)
    local source_index = Entity.GetIndex(source)
    local target_index = Entity.GetIndex(target)

    incoming_hits[source_index] = {
        target_index = target_index,
        release_time = release_time,
        impact_time = impact_time,
        hit_type = hit_type,
        objective = objective,
        predicted = predicted,
        hero_attack = true,
        projectile_confirmed = not predicted,
        base_damage = lasthit.GetAttackBaseDamage(source),
        context = "hero_attack"
    }
end

function lasthit.RememberHeroAttackProjectile(data)
    if not data or not data.isAttack or not lasthit.IsHeroAttackPredictionSource(data.source) or not is_lane_creep(data.target) then return end
    if not lasthit.IsPredictionEventRelevant(data.source, data.target) then return end

    local objective = get_hit_objective(data.source, data.target)
    if not objective then return end

    local impact_time, projectile_travel, projectile_distance, projectile_speed, impact_source = estimate_projectile_impact_time_from_entities(data)
    local source_index = Entity.GetIndex(data.source)
    local target_index = Entity.GetIndex(data.target)
    if not impact_time then
        debug_log("PREDICT_REJECT", "hero_projectile:no_travel:" .. tostring(source_index) .. ":" .. tostring(target_index), ("reason=no_projectile_travel kind=hero_projectile src=%s target=%s"):format(
            debug_unit(data.source),
            debug_unit(data.target)
        ))
        return
    end

    lasthit.pending_hero_attacks[source_index] = nil
    lasthit.CommitHeroAttackPrediction(data.source, data.target, impact_time, objective, "ranged", nil, false)

    local now = GlobalVars.GetCurTime()
    debug_log("PREDICT_SEEN_ATTACK", "hero_projectile:" .. tostring(source_index) .. ":" .. tostring(target_index), ("kind=hero_projectile src=%s target=%s obj=%s hit_type=ranged impact_in=%s travel=%s dist=%s speed=%s impact_src=%s hp=%s damage=%s"):format(
        debug_unit(data.source),
        debug_unit(data.target),
        tostring(objective),
        debug_number(impact_time - now, 3),
        debug_number(projectile_travel, 3),
        debug_number(projectile_distance, 1),
        debug_number(projectile_speed, 1),
        tostring(impact_source or "nil"),
        format_int(Entity.GetHealth(data.target)),
        debug_number(get_attack_damage_to_target(data.source, data.target, impact_time, "hero_projectile"), 1)
    ))
end

function lasthit.PromotePendingHeroAttacks(hero, radius, now)
    for source_index, info in pairs(lasthit.pending_hero_attacks) do
        local source = Entity.Get(source_index)
        local target = Entity.Get(info.target_index)
        if not source or not target or not Entity.IsAlive(source) or not Entity.IsAlive(target) or not info.release_time or not lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
            lasthit.pending_hero_attacks[source_index] = nil
        elseif info.release_time <= now then
            lasthit.pending_hero_attacks[source_index] = nil
        elseif info.release_time - now <= lasthit.hero_attack_release_lead then
            if not lasthit.IsHeroAttackStillValid(source, target, info) then
                debug_log("PREDICT_REJECT", "hero_pending:stale:" .. tostring(source_index) .. ":" .. tostring(info.target_index), ("reason=hero_pending_not_valid src=%s target=%s release_in=%s"):format(
                    debug_unit(source),
                    debug_unit(target),
                    debug_number(info.release_time - now, 3)
                ))
                lasthit.pending_hero_attacks[source_index] = nil
            else
                local hit_type = NPC.IsRanged(source) and "ranged" or "melee"
                local release_time = hit_type == "ranged" and info.release_time or nil
                local impact_time = info.release_time

                if hit_type == "ranged" then
                    local projectile_travel = get_projectile_travel_time(source, target)
                    if not projectile_travel then
                        lasthit.pending_hero_attacks[source_index] = nil
                    else
                        impact_time = info.release_time + projectile_travel
                    end
                end

                if impact_time then
                    lasthit.CommitHeroAttackPrediction(source, target, impact_time, info.objective, hit_type, release_time, true)
                    lasthit.pending_hero_attacks[source_index] = nil
                    debug_log("PREDICT_SEEN_ATTACK", "hero_pending:" .. tostring(source_index) .. ":" .. tostring(info.target_index), ("kind=hero_animation_confirm src=%s target=%s obj=%s hit_type=%s release_in=%s impact_in=%s hp=%s damage=%s"):format(
                        debug_unit(source),
                        debug_unit(target),
                        tostring(info.objective),
                        hit_type,
                        debug_number(info.release_time - now, 3),
                        debug_number(impact_time - now, 3),
                        format_int(Entity.GetHealth(target)),
                        debug_number(get_attack_damage_to_target(source, target, impact_time, "hero_pending"), 1)
                    ))
                end
            end
        end
    end
end

local function remember_ranged_projectile(data)
    if not data.source or not data.target or not is_ranged_lane_creep(data.source) then return end
    if not lasthit.IsPredictionEventRelevant(data.source, data.target) then return end

    local impact_time, projectile_travel, projectile_distance, projectile_speed, impact_source = estimate_projectile_impact_time_from_entities(data)
    local source_index = Entity.GetIndex(data.source)
    local target_index = Entity.GetIndex(data.target)
    if not impact_time then
        debug_log("PREDICT_REJECT", "projectile:no_travel:" .. tostring(source_index) .. ":" .. tostring(target_index), ("reason=no_projectile_travel kind=projectile src=%s target=%s"):format(
            debug_unit(data.source),
            debug_unit(data.target)
        ))
        return
    end

    local now = GlobalVars.GetCurTime()
    local objective = get_hit_objective(data.source, data.target)
    debug_log("PREDICT_SEEN_ATTACK", "projectile:" .. tostring(source_index) .. ":" .. tostring(target_index), ("kind=projectile src=%s target=%s obj=%s hit_type=ranged impact_in=%s travel=%s dist=%s speed=%s impact_src=%s hp=%s damage=%s"):format(
        debug_unit(data.source),
        debug_unit(data.target),
        tostring(objective),
        debug_number(impact_time - now, 3),
        debug_number(projectile_travel, 3),
        debug_number(projectile_distance, 1),
        debug_number(projectile_speed, 1),
        tostring(impact_source or "nil"),
        format_int(Entity.GetHealth(data.target)),
        debug_number(get_attack_damage_to_target(data.source, data.target, impact_time, "creep_projectile"), 1)
    ))

    if objective then
        incoming_hits[source_index] = {
            target_index = target_index,
            impact_time = impact_time,
            hit_type = "ranged",
            objective = objective,
            base_damage = lasthit.GetAttackBaseDamage(data.source),
            context = "creep_projectile"
        }
    end

    debug_hits[source_index] = {
        target_index = target_index,
        impact_time = impact_time,
        hit_type = "ranged"
    }
end

local function find_facing_target(creep)
    local search_range = NPC.GetAttackRange(creep) + NPC.GetAttackRangeBonus(creep) + ATTACK_TARGET_EXTRA_RANGE
    local target = NPC.FindFacingNPC(creep, creep, Enum.TeamType.TEAM_BOTH, PROJECTILE_FACE_ANGLE, search_range)

    if is_lane_creep(target) and not Entity.IsSameTeam(creep, target) then return target end
end

local function remember_future_attack(creep, target, castpoint, objective)
    local attack_interval = NPC.GetSecondsPerAttack(creep, false)
    if not attack_interval or attack_interval <= 0 then return end

    local now = GlobalVars.GetCurTime()
    local debug_impact_time = now + attack_interval + castpoint
    if NPC.IsRanged(creep) then
        local projectile_travel = get_projectile_travel_time(creep, target)
        if projectile_travel then
            debug_impact_time = debug_impact_time + projectile_travel
        end
    end

    future_hits[Entity.GetIndex(creep)] = {
        target_index = Entity.GetIndex(target),
        ready_time = now + attack_interval,
        castpoint = castpoint,
        hit_type = NPC.IsRanged(creep) and "ranged" or "melee",
        objective = objective,
        last_target_evidence_time = now
    }
    debug_log("FUTURE_TRACK", tostring(Entity.GetIndex(creep)) .. ":" .. tostring(Entity.GetIndex(target)), ("src=%s target=%s obj=%s hit_type=%s ready_in=%s castpoint=%s hp=%s damage=%s"):format(
        debug_unit(creep),
        debug_unit(target),
        tostring(objective),
        NPC.IsRanged(creep) and "ranged" or "melee",
        debug_number(attack_interval, 3),
        debug_number(castpoint, 3),
        format_int(Entity.GetHealth(target)),
        debug_number(get_attack_damage_to_target(creep, target, debug_impact_time, "future_track"), 1)
    ))
end

local function update_future_target_evidence(source, target, info, now)
    if same_entity(find_facing_target(source), target) then
        info.last_target_evidence_time = now
        return true
    end

    return false
end

local function has_recent_future_target_evidence(info, now)
    if not info or not info.last_target_evidence_time then return false end

    local evidence_age = now - info.last_target_evidence_time
    if evidence_age <= FUTURE_TARGET_EVIDENCE_GRACE then return true end

    return info.ready_time
        and now <= info.ready_time
        and evidence_age <= FUTURE_TARGET_PREFIRE_EVIDENCE_GRACE
end

local function is_future_hit_possible(source, target, info, now, update_evidence)
    if not source or not target or not Entity.IsAlive(source) or not Entity.IsAlive(target) then
        if info and info.objective then
            debug_log("FUTURE_REJECT", tostring(info.objective) .. ":dead:" .. tostring(info.target_index), ("reason=dead_entity obj=%s src=%s target=%s"):format(tostring(info.objective), debug_unit(source), debug_unit(target)))
        end
        return nil
    end
    if not is_attack_target_in_range(source, target) then
        debug_log("FUTURE_REJECT", tostring(info.objective) .. ":range:" .. tostring(Entity.GetIndex(source)) .. ":" .. tostring(Entity.GetIndex(target)), ("reason=source_target_out_of_range obj=%s src=%s target=%s"):format(tostring(info.objective), debug_unit(source), debug_unit(target)))
        return nil
    end
    if now > info.ready_time + FUTURE_ATTACK_READY_GRACE then
        debug_log("FUTURE_REJECT", tostring(info.objective) .. ":expired:" .. tostring(Entity.GetIndex(source)) .. ":" .. tostring(Entity.GetIndex(target)), ("reason=ready_expired obj=%s src=%s target=%s ready_age=%s grace=%s"):format(
            tostring(info.objective),
            debug_unit(source),
            debug_unit(target),
            debug_number(now - info.ready_time, 3),
            debug_number(FUTURE_ATTACK_READY_GRACE, 3)
        ))
        return nil
    end

    if update_evidence then
        update_future_target_evidence(source, target, info, now)
    elseif not same_entity(find_facing_target(source), target) and not has_recent_future_target_evidence(info, now) then
        debug_log("FUTURE_REJECT", tostring(info.objective) .. ":evidence:" .. tostring(Entity.GetIndex(source)) .. ":" .. tostring(Entity.GetIndex(target)), ("reason=no_target_evidence obj=%s src=%s target=%s ready_in=%s evidence_age=%s prefire_grace=%s"):format(
            tostring(info.objective),
            debug_unit(source),
            debug_unit(target),
            debug_number(info.ready_time - now, 3),
            debug_number(info.last_target_evidence_time and now - info.last_target_evidence_time or nil, 3),
            debug_number(FUTURE_TARGET_PREFIRE_EVIDENCE_GRACE, 3)
        ))
        return nil
    end

    return true
end

local function resolve_future_attack_impact_time(source, target, info, now, update_evidence)
    if not is_future_hit_possible(source, target, info, now, update_evidence) then return nil end

    local attack_start_time = info.ready_time
    if now > info.ready_time then
        if update_evidence then
            if not update_future_target_evidence(source, target, info, now) then return nil end
        elseif not same_entity(find_facing_target(source), target) and not has_recent_future_target_evidence(info, now) then
            return nil
        end

        attack_start_time = now
    end

    local impact_time = attack_start_time + info.castpoint

    if info.hit_type == "ranged" then
        local projectile_travel = get_projectile_travel_time(source, target)
        if not projectile_travel then
            debug_log("FUTURE_REJECT", tostring(info.objective) .. ":projectile:" .. tostring(Entity.GetIndex(source)) .. ":" .. tostring(Entity.GetIndex(target)), ("reason=no_projectile_travel obj=%s src=%s target=%s"):format(
                tostring(info.objective),
                debug_unit(source),
                debug_unit(target)
            ))
            return nil
        end

        impact_time = impact_time + projectile_travel
    end

    return impact_time
end

local function get_planned_future_attack_impact_time(source, target, info, now)
    return resolve_future_attack_impact_time(source, target, info, now, true)
end

local function get_visual_future_attack_impact_time(source, target, info, now)
    return resolve_future_attack_impact_time(source, target, info, now, false)
end

function lasthit.IsTowerSimulatorSource(source)
    return source and Entity.IsAlive(source) and NPC.IsTower and NPC.IsTower(source)
end

function lasthit.GetTowerAttackPoint(tower)
    local attack_point = tonumber(NPC.GetAttackAnimPoint(tower) or 0) or 0
    if attack_point <= 0 then attack_point = 0.50 end

    return math.max(PREDICT_ATTACK_TIMING.min_release_point, math.min(attack_point, PREDICT_ATTACK_TIMING.max_release_point))
end

function lasthit.GetTowerAttackInterval(tower)
    local interval = tonumber(NPC.GetSecondsPerAttack(tower, false) or 0) or 0
    if interval > 0 then return interval end

    interval = tonumber(NPC.GetAttackTime(tower) or 0) or 0
    if interval > 0 then return interval end

    return 1.0
end

function lasthit.GetTowerSimImpactTime(tower, target, launch_time)
    local travel = get_projectile_travel_time(tower, target)
    if not travel then return nil end

    return launch_time + travel, travel
end

function lasthit.RecordTowerSimHits(tower, target, state, now)
    if not state or not target or not Entity.IsAlive(target) then return end

    local tower_index = Entity.GetIndex(tower)
    local target_index = Entity.GetIndex(target)
    local attack_interval = lasthit.GetTowerAttackInterval(tower)
    local next_projectile_time = state.next_projectile_time
    if not next_projectile_time then
        next_projectile_time = now + lasthit.GetTowerAttackPoint(tower)
    end

    local roll_count = 0
    while attack_interval > 0 and next_projectile_time < now and roll_count < 6 do
        next_projectile_time = next_projectile_time + attack_interval
        roll_count = roll_count + 1
    end
    state.next_projectile_time = next_projectile_time

    local base_damage = lasthit.GetAttackBaseDamage(tower)
    local max_hits = math.max(1, math.floor(tonumber(lasthit.tower_setup_max_future_hits or 0) or 0))
    local first_impact_in = nil
    local last_impact_in = nil
    local first_damage = nil
    local last_damage = nil

    for hit_number = 1, max_hits do
        local launch_time = next_projectile_time + attack_interval * (hit_number - 1)
        local impact_time, travel = lasthit.GetTowerSimImpactTime(tower, target, launch_time)
        if impact_time and lasthit.IsTimeAfterNowByTick(impact_time, now) then
            local damage = get_attack_damage_to_target(tower, target, impact_time, "tower_sim", base_damage)
            local key = tostring(tower_index) .. ":" .. tostring(target_index) .. ":" .. tostring(hit_number)
            lasthit.tower_sim_hits[key] = {
                source_index = tower_index,
                target_index = target_index,
                launch_time = launch_time,
                impact_time = impact_time,
                damage = damage,
                base_damage = base_damage,
                context = "tower_sim",
                hit_type = "ranged",
                objective = state.objective,
                confirmed = false,
                future = true,
                tower_sim = true,
                tower_hit_number = hit_number,
                travel = travel
            }
            first_impact_in = first_impact_in or impact_time - now
            last_impact_in = impact_time - now
            first_damage = first_damage or damage
            last_damage = damage
        end
    end

    debug_log("TOWER_TRACK", tostring(tower_index) .. ":" .. tostring(target_index), ("tower=%s target=%s obj=%s damage=%s..%s next_launch_in=%s first_impact_in=%s last_impact_in=%s hits=%s"):format(
        debug_unit(tower),
        debug_unit(target),
        tostring(state.objective),
        debug_number(first_damage, 1),
        debug_number(last_damage, 1),
        debug_number(next_projectile_time - now, 3),
        debug_number(first_impact_in, 3),
        debug_number(last_impact_in, 3),
        tostring(max_hits)
    ))
end

function lasthit.UpdateTowerSimulator(hero, radius, now)
    lasthit.tower_sim_hits = {}
    if not Towers or not Towers.GetAll or not Tower or not Tower.GetAttackTarget then return end

    local towers = Towers.GetAll() or {}
    local seen_towers = {}

    for i = 1, #towers do
        local tower = towers[i]
        if lasthit.IsTowerSimulatorSource(tower) then
            local target = Tower.GetAttackTarget(tower)
            if target and Entity.IsAlive(target) and lasthit.IsUnitInsideWorkRadius(hero, radius, target) and lasthit.IsPredictTargetValidForObjective(hero, target, OBJECTIVE_LAST_HIT) then
                local objective = get_hit_objective(tower, target)
                if objective == OBJECTIVE_LAST_HIT then
                    local tower_index = Entity.GetIndex(tower)
                    local target_index = Entity.GetIndex(target)
                    local state = lasthit.tower_sim_states[tower_index]
                    if not state or state.target_index ~= target_index then
                        state = {
                            target_index = target_index,
                            first_seen_time = now,
                            next_projectile_time = now + lasthit.GetTowerAttackPoint(tower)
                        }
                    end

                    state.last_seen_time = now
                    state.objective = objective
                    lasthit.tower_sim_states[tower_index] = state
                    seen_towers[tower_index] = true
                    lasthit.RecordTowerSimHits(tower, target, state, now)
                end
            end
        end
    end

    for tower_index, state in pairs(lasthit.tower_sim_states) do
        local tower = Entity.Get(tower_index)
        local target = state and state.target_index and Entity.Get(state.target_index) or nil
        if not seen_towers[tower_index]
            and (not tower or not target or not Entity.IsAlive(tower) or not Entity.IsAlive(target) or not state.last_seen_time or now - state.last_seen_time > lasthit.tower_setup_target_grace) then
            lasthit.tower_sim_states[tower_index] = nil
        elseif not seen_towers[tower_index] and tower and target and Entity.IsAlive(tower) and Entity.IsAlive(target) then
            lasthit.RecordTowerSimHits(tower, target, state, now)
        end
    end
end

function lasthit.RememberTowerAttackProjectile(data)
    if not data or not data.isAttack or not lasthit.IsTowerSimulatorSource(data.source) or not is_lane_creep(data.target) then return end
    if not lasthit.IsPredictionEventRelevant(data.source, data.target) then return end

    local objective = get_hit_objective(data.source, data.target)
    if objective ~= OBJECTIVE_LAST_HIT then return end

    local impact_time, projectile_travel, projectile_distance, projectile_speed, impact_source = estimate_projectile_impact_time_from_entities(data)
    local source_index = Entity.GetIndex(data.source)
    local target_index = Entity.GetIndex(data.target)
    if not impact_time then
        debug_log("PREDICT_REJECT", "tower_projectile:no_travel:" .. tostring(source_index) .. ":" .. tostring(target_index), ("reason=no_projectile_travel kind=tower_projectile src=%s target=%s"):format(
            debug_unit(data.source),
            debug_unit(data.target)
        ))
        return
    end

    local now = GlobalVars.GetCurTime()
    local state = lasthit.tower_sim_states[source_index] or {}
    state.target_index = target_index
    state.last_seen_time = now
    state.objective = objective
    state.next_projectile_time = now + lasthit.GetTowerAttackInterval(data.source)
    lasthit.tower_sim_states[source_index] = state

    incoming_hits[source_index] = {
        target_index = target_index,
        impact_time = impact_time,
        hit_type = "ranged",
        objective = objective,
        base_damage = lasthit.GetAttackBaseDamage(data.source),
        context = "tower_projectile",
        tower_attack = true,
        projectile_confirmed = true
    }

    debug_hits[source_index] = {
        target_index = target_index,
        impact_time = impact_time,
        hit_type = "ranged",
        tower_attack = true
    }

    debug_log("PREDICT_SEEN_ATTACK", "tower_projectile:" .. tostring(source_index) .. ":" .. tostring(target_index), ("kind=tower_projectile src=%s target=%s obj=%s hit_type=ranged impact_in=%s travel=%s dist=%s speed=%s impact_src=%s next_launch_in=%s hp=%s damage=%s"):format(
        debug_unit(data.source),
        debug_unit(data.target),
        tostring(objective),
        debug_number(impact_time - now, 3),
        debug_number(projectile_travel, 3),
        debug_number(projectile_distance, 1),
        debug_number(projectile_speed, 1),
        tostring(impact_source or "nil"),
        debug_number(state.next_projectile_time - now, 3),
        format_int(Entity.GetHealth(data.target)),
        debug_number(get_attack_damage_to_target(data.source, data.target, impact_time, "tower_projectile"), 1)
    ))
end

local function remember_creep_attack_prediction(creep, castpoint)
    if not is_lane_creep(creep) then return end
    if not lasthit.IsPredictionEventRelevant(creep, nil) then return end

    local target = find_facing_target(creep)
    local source_index = Entity.GetIndex(creep)
    if not target then
        debug_log("PREDICT_REJECT", "anim:no_facing:" .. tostring(source_index), ("reason=no_facing_target kind=animation src=%s castpoint=%s"):format(
            debug_unit(creep),
            debug_number(tonumber(castpoint), 3)
        ))
        return
    end
    if not lasthit.IsPredictionEventRelevant(creep, target) then return end

    local release_delay = tonumber(castpoint) or NPC.GetAttackAnimPoint(creep)
    if not release_delay then
        debug_log("PREDICT_REJECT", "anim:no_release:" .. tostring(source_index) .. ":" .. tostring(Entity.GetIndex(target)), ("reason=no_release_delay kind=animation src=%s target=%s"):format(
            debug_unit(creep),
            debug_unit(target)
        ))
        return
    end

    local now = GlobalVars.GetCurTime()
    local release_time = now + release_delay
    local target_index = Entity.GetIndex(target)
    local objective = get_hit_objective(creep, target)

    if objective then
        remember_future_attack(creep, target, release_delay, objective)
    end

    if is_melee_lane_creep(creep) then
        if objective then
            incoming_hits[source_index] = {
                target_index = target_index,
                impact_time = release_time,
                hit_type = "melee",
                objective = objective,
                predicted = true,
                base_damage = lasthit.GetAttackBaseDamage(creep),
                context = "creep_animation"
            }
        end

        debug_hits[source_index] = {
            target_index = target_index,
            impact_time = release_time,
            hit_type = "melee"
        }
        debug_log("PREDICT_SEEN_ATTACK", "anim:" .. tostring(source_index) .. ":" .. tostring(target_index), ("kind=animation src=%s target=%s obj=%s hit_type=melee release_in=%s impact_in=%s hp=%s damage=%s"):format(
            debug_unit(creep),
            debug_unit(target),
            tostring(objective),
            debug_number(release_delay, 3),
            debug_number(release_time - now, 3),
            format_int(Entity.GetHealth(target)),
            debug_number(get_attack_damage_to_target(creep, target, release_time, "creep_animation"), 1)
        ))
        return
    end

    local projectile_travel = get_projectile_travel_time(creep, target)
    if not projectile_travel then
        debug_log("PREDICT_REJECT", "anim:no_projectile:" .. tostring(source_index) .. ":" .. tostring(target_index), ("reason=no_projectile_travel kind=animation src=%s target=%s release_in=%s"):format(
            debug_unit(creep),
            debug_unit(target),
            debug_number(release_delay, 3)
        ))
        return
    end

    if objective then
        incoming_hits[source_index] = {
            target_index = target_index,
            release_time = release_time,
            impact_time = release_time + projectile_travel,
            hit_type = "ranged",
            objective = objective,
            predicted = true,
            base_damage = lasthit.GetAttackBaseDamage(creep),
            context = "creep_animation"
        }
    end

    debug_hits[source_index] = {
        target_index = target_index,
        release_time = release_time,
        impact_time = release_time + projectile_travel,
        hit_type = "ranged"
    }
    debug_log("PREDICT_SEEN_ATTACK", "anim:" .. tostring(source_index) .. ":" .. tostring(target_index), ("kind=animation src=%s target=%s obj=%s hit_type=ranged release_in=%s travel=%s impact_in=%s hp=%s damage=%s"):format(
        debug_unit(creep),
        debug_unit(target),
        tostring(objective),
        debug_number(release_delay, 3),
        debug_number(projectile_travel, 3),
        debug_number(release_time + projectile_travel - now, 3),
        format_int(Entity.GetHealth(target)),
        debug_number(get_attack_damage_to_target(creep, target, release_time + projectile_travel, "creep_animation"), 1)
    ))
end

local function get_debug_hit_target_and_time(creep, now)
    local source_index = Entity.GetIndex(creep)
    local active = debug_hits[source_index]

    if active then
        local target = Entity.Get(active.target_index)
        if not target or not Entity.IsAlive(target) then
            debug_hits[source_index] = nil
            return nil, nil
        end

        if active.release_time and active.release_time > now then
            return target, active.release_time - now, "release"
        end

        if active.impact_time then
            if active.impact_time >= now then
                local timer_type = active.hit_type == "melee" and "melee" or "impact"
                return target, active.impact_time - now, timer_type
            end

            debug_hits[source_index] = nil
            return nil, nil
        end

        debug_hits[source_index] = nil
    end

    return nil, nil
end

local function get_future_hit_target_and_time(creep, now)
    local active = future_hits[Entity.GetIndex(creep)]
    if not active then return nil, nil end

    local target = Entity.Get(active.target_index)
    local impact_time = get_visual_future_attack_impact_time(creep, target, active, now)
    if not impact_time then return nil, nil end

    local timer_type = active.hit_type == "melee" and "future_melee" or "future_ranged"
    return target, impact_time - now, timer_type
end

local function refresh_predicted_incoming_hit(source, target, info, now)
    if not info.predicted then return true end
    if not source or not target or not Entity.IsAlive(source) or not Entity.IsAlive(target) then return false end

    if info.hit_type == "melee" then
        if info.impact_time and lasthit.IsTimeAfterNowByTick(info.impact_time, now) then
            local facing_target = info.hero_attack and lasthit.FindHeroAttackCreepTarget(source) or find_facing_target(source)
            if not is_attack_target_in_range(source, target) or not same_entity(facing_target, target) then return false end
        end
        return true
    end

    if info.hero_attack and not info.projectile_confirmed and info.release_time and now > info.release_time + lasthit.GetPredictionTickInterval() then
        return false
    end

    if info.release_time and info.release_time > now then
        local facing_target = info.hero_attack and lasthit.FindHeroAttackCreepTarget(source) or find_facing_target(source)
        if not same_entity(facing_target, target) then return false end

        local projectile_travel = get_projectile_travel_time(source, target)
        if not projectile_travel then return false end

        info.impact_time = info.release_time + projectile_travel
    end

    return true
end

function get_own_attack_hit_delay(hero, target, should_debug)
    local hero_pos = Entity.GetAbsOrigin(hero)
    local target_pos = Entity.GetAbsOrigin(target)
    local distance = hero_pos:Distance2D(target_pos)
    local attack_range = NPC.GetAttackRange(hero) + NPC.GetAttackRangeBonus(hero)
    local move_speed = NPC.GetMoveSpeed(hero)
    if move_speed <= 0 then return nil end

    local in_attack_range = NPC.IsEntityInRange(hero, target, attack_range)
    local move_distance = in_attack_range and 0 or math.max(0, distance - attack_range)
    local move_time = move_distance / move_speed
    local is_ranged = NPC.IsRanged(hero)
    local projectile_travel = 0

    if is_ranged then
        projectile_travel = get_projectile_travel_time(hero, target, attack_range)
        if not projectile_travel then return nil end
        projectile_travel = math.max(0, projectile_travel + lasthit.GetPredictedProjectileImpactBias(hero))
    end

    local face_time = NPC.GetTimeToFace(hero, target)
    local scaled_attack_point = lasthit.GetScaledAttackPoint(hero)
    local start_latency = lasthit.GetPredictedAttackStartLatency()
    local release_padding = lasthit.GetUncalibratedAttackReleasePadding(hero)
    local release_delay = scaled_attack_point + start_latency + release_padding
    local setup_delay = move_time + face_time
    local total_delay = setup_delay + release_delay + projectile_travel

    if should_debug ~= false and is_lane_creep(target) then
        debug_log("PREDICT_HIT_DELAY", Entity.GetIndex(target), ("target=%s dist=%s range=%s in_range=%s walk_dist=%s walk=%s face=%s point=%s start=%s start_ticks=%s pad=%s proj=%s total=%s"):format(
            debug_unit(target),
            debug_number(distance, 1),
            debug_number(attack_range, 1),
            tostring(in_attack_range),
            debug_number(move_distance, 1),
            debug_number(move_time, 3),
            debug_number(face_time, 3),
            debug_number(scaled_attack_point, 3),
            debug_number(start_latency, 3),
            debug_number(PREDICT_ATTACK_TIMING.start_latency_ticks, 2),
            debug_number(release_padding, 3),
            debug_number(projectile_travel, 3),
            debug_number(total_delay, 3)
        ))
    end

    return total_delay, setup_delay, move_time, face_time
end

function lasthit.ForEachTowerSimHit(target, objective, now, callback)
    if not target or not objective or not callback then return end

    local target_index = Entity.GetIndex(target)
    for _, info in pairs(lasthit.tower_sim_hits or {}) do
        if info.objective == objective and info.target_index == target_index and info.impact_time and lasthit.IsTimeAfterNowByTick(info.impact_time, now) then
            local source = Entity.Get(info.source_index)
            if source and Entity.IsAlive(source) and lasthit.IsPredictDamageSourceValidForObjective(nil, source, target, objective) then
                callback(info, source, info.impact_time, get_cached_hit_damage(source, target, info))
            end
        end
    end
end

local function refresh_and_get_known_incoming_damage_before(target, impact_time, now, objective, ignored_source_index)
    local damage = 0
    local latest_impact_time = nil
    local target_index = Entity.GetIndex(target)

    for source_index, info in pairs(incoming_hits) do
        if source_index ~= ignored_source_index and info.objective == objective and info.target_index == target_index and info.impact_time and lasthit.IsTimeAfterNowByTick(info.impact_time, now) and lasthit.IsTimeBeforeByTick(info.impact_time, impact_time) then
            local source = Entity.Get(source_index)
            if source and Entity.IsAlive(source) and lasthit.IsPredictDamageSourceValidForObjective(nil, source, target, objective)
                and refresh_predicted_incoming_hit(source, target, info, now)
                and info.impact_time and lasthit.IsTimeAfterNowByTick(info.impact_time, now) and lasthit.IsTimeBeforeByTick(info.impact_time, impact_time) then
                damage = damage + get_cached_hit_damage(source, target, info)
                if not latest_impact_time or info.impact_time > latest_impact_time then
                    latest_impact_time = info.impact_time
                end
            end
        end
    end

    return damage, latest_impact_time
end

function lasthit.RefreshAndGetKnownCreepDamageBefore(target, impact_time, now, objective, ignored_source_index)
    local target_index = Entity.GetIndex(target)
    local damage, latest_impact_time = refresh_and_get_known_incoming_damage_before(target, impact_time, now, objective, ignored_source_index)

    for source_index, info in pairs(future_hits) do
        if info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            local future_impact_time = get_visual_future_attack_impact_time(source, target, info, now)

            if source and Entity.IsAlive(source) and lasthit.IsPredictDamageSourceValidForObjective(nil, source, target, objective)
                and future_impact_time and lasthit.IsTimeAfterNowByTick(future_impact_time, now) and lasthit.IsTimeBeforeByTick(future_impact_time, impact_time) then
                damage = damage + get_attack_damage_to_target(source, target, future_impact_time, "future_before")
                if not latest_impact_time or future_impact_time > latest_impact_time then
                    latest_impact_time = future_impact_time
                end
            end
        end
    end

    lasthit.ForEachTowerSimHit(target, objective, now, function(info, source, tower_impact_time, tower_damage)
        if info.source_index ~= ignored_source_index and lasthit.IsTimeBeforeByTick(tower_impact_time, impact_time) then
            damage = damage + tower_damage
            if not latest_impact_time or tower_impact_time > latest_impact_time then
                latest_impact_time = tower_impact_time
            end
        end
    end)

    return damage, latest_impact_time
end

function lasthit.RefreshAndGetKnownCreepDamageAtArrival(target, arrival_time, now, objective)
    local target_index = Entity.GetIndex(target)
    local damage = 0
    local latest_impact_time = nil

    local function add_event(source, impact_time, damage_override)
        if not source or not Entity.IsAlive(source) or not lasthit.IsPredictDamageSourceValidForObjective(nil, source, target, objective) then return end
        if not impact_time or not lasthit.IsTimeAfterNowByTick(impact_time, now) or impact_time > arrival_time then return end

        damage = damage + (damage_override or get_attack_damage_to_target(source, target, impact_time, "arrival"))
        if not latest_impact_time or impact_time > latest_impact_time then
            latest_impact_time = impact_time
        end
    end

    for source_index, info in pairs(incoming_hits) do
        if info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            if source and refresh_predicted_incoming_hit(source, target, info, now) then
                add_event(source, info.impact_time, get_cached_hit_damage(source, target, info))
            end
        end
    end

    for source_index, info in pairs(future_hits) do
        if info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            add_event(source, get_visual_future_attack_impact_time(source, target, info, now))
        end
    end

    lasthit.ForEachTowerSimHit(target, objective, now, function(info, source, impact_time, damage)
        add_event(source, impact_time, damage)
    end)

    return damage, latest_impact_time
end

function lasthit.GetKnownCreepKillableOpenTimeBefore(target, impact_time, now, objective, own_kill_threshold, ignored_source_index)
    local projected_health = Entity.GetHealth(target)
    local target_index = Entity.GetIndex(target)
    local events = {}

    local function add_event(source_index, source, event_impact_time, damage, confirmed)
        if not source or not Entity.IsAlive(source) or not lasthit.IsPredictDamageSourceValidForObjective(nil, source, target, objective) then return end
        if not event_impact_time or not lasthit.IsTimeAfterNowByTick(event_impact_time, now) or not lasthit.IsTimeBeforeByTick(event_impact_time, impact_time) then return end

        events[#events + 1] = {
            source_index = source_index,
            impact_time = event_impact_time,
            damage = damage or get_attack_damage_to_target(source, target, event_impact_time, "open_time"),
            confirmed = confirmed == true
        }
    end

    for source_index, info in pairs(incoming_hits) do
        if source_index ~= ignored_source_index and info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            if source and refresh_predicted_incoming_hit(source, target, info, now) then
                add_event(source_index, source, info.impact_time, get_cached_hit_damage(source, target, info), true)
            end
        end
    end

    for source_index, info in pairs(future_hits) do
        if info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            local future_impact_time = get_visual_future_attack_impact_time(source, target, info, now)
            add_event(source_index, source, future_impact_time, nil, false)
        end
    end

    lasthit.ForEachTowerSimHit(target, objective, now, function(info, source, impact_time, damage)
        add_event(info.source_index, source, impact_time, damage, false)
    end)

    table.sort(events, function(a, b) return a.impact_time < b.impact_time end)

    local i = 1
    while i <= #events do
        local event = events[i]
        local tick_index = lasthit.GetPredictionTickIndex(event.impact_time)
        local group_damage = 0
        local group_source_index = event.source_index
        local group_time = event.impact_time
        local group_confirmed = true

        while i <= #events and lasthit.GetPredictionTickIndex(events[i].impact_time) == tick_index do
            group_damage = group_damage + events[i].damage
            group_time = math.max(group_time, events[i].impact_time)
            if not events[i].confirmed then
                group_confirmed = false
            end
            i = i + 1
        end

        projected_health = projected_health - group_damage
        if projected_health > 0 and projected_health <= own_kill_threshold then
            return group_time, projected_health, group_source_index, group_confirmed
        end
    end
end

function lasthit.GetPredictionTickInterval()
    local tick_interval = tonumber(GlobalVars.GetIntervalPerTick() or 0) or 0
    if tick_interval > 0 then return tick_interval end

    return FALLBACK_PREDICTION_TICK
end

function lasthit.GetPredictionTickIndex(time)
    local tick_interval = lasthit.GetPredictionTickInterval()
    if tick_interval <= 0 then return nil end

    return math.floor(time / tick_interval + 0.000001)
end

function lasthit.IsTimeBeforeByTick(left_time, right_time)
    if not left_time or not right_time then return false end

    local left_tick = lasthit.GetPredictionTickIndex(left_time)
    local right_tick = lasthit.GetPredictionTickIndex(right_time)
    if left_tick and right_tick then return left_tick < right_tick end

    return left_time < right_time
end

function lasthit.IsTimeAfterNowByTick(event_time, now)
    if not event_time or not now or event_time <= now then return false end

    local event_tick = lasthit.GetPredictionTickIndex(event_time)
    local now_tick = lasthit.GetPredictionTickIndex(now)
    if event_tick and now_tick then return event_tick > now_tick end

    return event_time > now
end

function lasthit.GetPredictOrderSendLead()
    local tick_interval = lasthit.GetPredictionTickInterval()
    if tick_interval <= 0 then return lasthit.predict_send_lead_max end

    return math.max(lasthit.predict_send_lead_min, math.min(tick_interval * lasthit.predict_send_lead_tick_scale, lasthit.predict_send_lead_max))
end

function lasthit.GetPredictArrivalEarlyLead()
    local scale = tonumber(lasthit.predict_arrival_early_lead_scale or 0) or 0
    local max_lead = tonumber(lasthit.predict_arrival_early_lead_max or 0) or 0

    return math.max(0, math.min(lasthit.GetPredictOrderSendLead() * scale, max_lead))
end

function lasthit.IsPredictIssuePending(issue_time, now)
    if not issue_time or not now then return false end

    return issue_time - lasthit.GetPredictOrderSendLead() > now
end

function lasthit.IsPredictArrivalTooEarly(arrival_time, desired_arrival_time)
    if not arrival_time or not desired_arrival_time then return false end

    return arrival_time + lasthit.GetPredictArrivalEarlyLead() < desired_arrival_time
end

function lasthit.GetPredictFireWindowGrace()
    return math.max(lasthit.GetPredictionTickInterval() * 2, 0.07)
end

function lasthit.GetPredictLateFireMax()
    local value = tonumber(lasthit.predict_late_fire_max or 0) or 0
    return math.max(lasthit.GetPredictFireWindowGrace(), value)
end

function lasthit.IsPredictPlanTowerSourced(plan)
    if not plan then return false end
    if plan.timeline_source_tower == true or plan.tower_attack == true or plan.tower_setup == true then return true end

    local source = plan.source_index and Entity.Get(plan.source_index) or nil
    if lasthit.IsTowerSimulatorSource(source) == true then return true end

    local deadline_source = plan.deadline_source_index and Entity.Get(plan.deadline_source_index) or nil
    return lasthit.IsTowerSimulatorSource(deadline_source) == true
end

function lasthit.GetPredictLateFireDeadlineSlack(plan)
    local tick_interval = lasthit.GetPredictionTickInterval()
    local scale = tonumber(lasthit.predict_late_fire_deadline_slack_tick_scale or 0) or 0
    local min_slack = tonumber(lasthit.predict_late_fire_deadline_slack_min or 0) or 0
    local max_slack = tonumber(lasthit.predict_late_fire_deadline_slack_max or 0) or 0
    local slack = min_slack

    if tick_interval > 0 and scale > 0 then
        slack = math.max(slack, tick_interval * scale)
    end
    if max_slack > 0 then
        slack = math.min(slack, max_slack)
    end

    if lasthit.IsPredictPlanTowerSourced(plan) then
        local tower_scale = tonumber(lasthit.predict_tower_late_fire_deadline_slack_tick_scale or 0) or 0
        local tower_min = tonumber(lasthit.predict_tower_late_fire_deadline_slack_min or 0) or 0
        local tower_max = tonumber(lasthit.predict_tower_late_fire_deadline_slack_max or 0) or 0
        local tower_slack = tower_min
        if tick_interval > 0 and tower_scale > 0 then
            tower_slack = math.max(tower_slack, tick_interval * tower_scale)
        end
        if tower_max > 0 then
            tower_slack = math.min(tower_slack, tower_max)
        end
        slack = math.max(slack, tower_slack)
    end

    return math.max(0, slack)
end

function lasthit.CanPredictLateFireBeforeDeadline(arrival_time, deadline_time, issue_late, plan)
    if not arrival_time or not deadline_time then return false end
    if lasthit.IsArrivalAfterDeadline(arrival_time, deadline_time) then return false end

    return deadline_time - arrival_time >= lasthit.GetPredictLateFireDeadlineSlack(plan)
end

function lasthit.CanPredictLateFireWithoutDeadline(objective, issue_late, deadline_time, projected_health, projected_kill_threshold)
    return false
end

function lasthit.CanLatePriorOpenLastHitReachDeadline(plan, arrival_time)
    if not plan or plan.objective ~= OBJECTIVE_LAST_HIT then return false end
    if not plan.prior_killable or not plan.prior_open_confirmed then return false end

    return lasthit.CanPredictLateFireBeforeDeadline(arrival_time, plan.deadline_time, nil, plan)
end

function lasthit.GetPredictProjectedKillSafety(own_damage)
    own_damage = tonumber(own_damage or 0) or 0
    local min_safety = tonumber(lasthit.predict_projected_kill_safety_min or 0) or 0
    local scale = tonumber(lasthit.predict_projected_kill_safety_scale or 0) or 0
    local max_safety = tonumber(lasthit.predict_projected_kill_safety_max or 0) or 0
    local scaled = own_damage * scale

    if max_safety > 0 then
        scaled = math.min(scaled, max_safety)
    end

    return math.max(0, math.max(min_safety, scaled))
end

function lasthit.GetPredictKillThreshold(own_damage, objective)
    own_damage = tonumber(own_damage or 0) or 0

    return own_damage + (objective == OBJECTIVE_LAST_HIT and lasthit.predict_damage_epsilon or 0)
end

function lasthit.GetPredictSafeKillThreshold(own_damage)
    own_damage = tonumber(own_damage or 0) or 0

    return math.max(0, own_damage - lasthit.GetPredictProjectedKillSafety(own_damage))
end

function lasthit.GetDirectIncomingSurvivalBuffer(own_damage)
    own_damage = tonumber(own_damage or 0) or 0

    local min_buffer = tonumber(lasthit.direct_incoming_survival_buffer_min or 0) or 0
    local scale = tonumber(lasthit.direct_incoming_survival_buffer_scale or 0) or 0
    local max_buffer = tonumber(lasthit.direct_incoming_survival_buffer_max or 0) or 0
    local buffer = math.max(min_buffer, own_damage * scale)

    if max_buffer > 0 then
        buffer = math.min(buffer, max_buffer)
    end

    return math.max(0, buffer)
end

function lasthit.IsPredictProjectedHealthCloseToKill(projected_health, kill_threshold)
    projected_health = tonumber(projected_health)
    kill_threshold = tonumber(kill_threshold)
    if not projected_health or not kill_threshold then return false end
    if projected_health <= 0 then return false end
    if projected_health <= kill_threshold then return true end

    return projected_health <= kill_threshold + lasthit.GetPredictProjectedKillSafety(kill_threshold)
end

function lasthit.IsPredictPlanStillKillableOnArrival(hero, target, plan, now, objective, arrival_time, current_health)
    if not hero or not target or not plan or not arrival_time or not current_health then return false, "missing_plan_state" end

    local known_damage = lasthit.RefreshAndGetKnownCreepDamageAtArrival(target, arrival_time, now, objective)
    local projected_health = current_health - (known_damage or 0)
    local own_damage = get_attack_damage_to_target(hero, target, arrival_time, "own_arrival")
    local safe_threshold = lasthit.GetPredictSafeKillThreshold(own_damage)
    local kill_threshold = lasthit.GetPredictKillThreshold(own_damage, objective)

    if projected_health <= 0 then
        return false, "projected_dead_before_arrival", projected_health, known_damage, kill_threshold, safe_threshold
    end
    if projected_health > kill_threshold then
        return false, "projected_arrival_not_killable", projected_health, known_damage, kill_threshold, safe_threshold
    end
    if objective == OBJECTIVE_DENY and not is_denyable_health(target, projected_health) then
        return false, "projected_deny_not_denyable", projected_health, known_damage, kill_threshold, safe_threshold
    end

    return true, nil, projected_health, known_damage, kill_threshold, safe_threshold
end

function lasthit.GetPredictAfterHitArrivalDelay()
    local tick_interval = lasthit.GetPredictionTickInterval()
    local scale = tonumber(lasthit.predict_after_hit_arrival_tick_scale or 0) or 0
    local min_delay = tonumber(lasthit.predict_after_hit_arrival_min or 0) or 0
    local max_delay = tonumber(lasthit.predict_after_hit_arrival_max or 0) or 0

    return math.max(min_delay, math.min(tick_interval * scale, max_delay))
end

function lasthit.GetPredictTowerAfterHitArrivalDelay()
    local tick_interval = lasthit.GetPredictionTickInterval()
    local scale = tonumber(lasthit.predict_tower_after_hit_arrival_tick_scale or 0) or 0
    local min_delay = tonumber(lasthit.predict_tower_after_hit_arrival_min or 0) or 0
    local max_delay = tonumber(lasthit.predict_tower_after_hit_arrival_max or 0) or 0
    local delay = min_delay

    if tick_interval > 0 and scale > 0 then
        delay = math.max(delay, tick_interval * scale)
    end
    if max_delay > 0 then
        delay = math.min(delay, max_delay)
    end

    return math.max(lasthit.GetPredictAfterHitArrivalDelay(), delay)
end

function lasthit.GetPredictAfterHitArrivalDelayForGroup(group)
    if group and group.tower then
        return lasthit.GetPredictTowerAfterHitArrivalDelay()
    end

    return lasthit.GetPredictAfterHitArrivalDelay()
end

function lasthit.GetPredictPriorOpenSafetyDelay()
    local tick_interval = lasthit.GetPredictionTickInterval()
    local scale = tonumber(lasthit.predict_prior_open_safety_tick_scale or 0) or 0
    local max_delay = tonumber(lasthit.predict_prior_open_safety_max or 0) or 0

    if tick_interval <= 0 then return 0 end
    return math.max(0, math.min(tick_interval * scale, max_delay))
end

function lasthit.GetPredictPriorOpenLateGrace()
    local max_grace = tonumber(lasthit.predict_prior_open_late_grace_max or 0) or 0
    local tick_interval = lasthit.GetPredictionTickInterval()
    local scale = tonumber(lasthit.predict_prior_open_late_grace_tick_scale or 0) or 0

    if tick_interval > 0 and scale > 0 then
        local tick_grace = tick_interval * scale
        if max_grace > 0 then
            tick_grace = math.min(tick_grace, max_grace)
        end

        return math.max(lasthit.GetPredictArrivalEarlyLead(), tick_grace)
    end

    return math.max(lasthit.GetPredictArrivalEarlyLead(), max_grace)
end

function lasthit.IsPredictFireWindowMissed(arrival_time, desired_arrival_time)
    if not arrival_time or not desired_arrival_time then return false end

    return arrival_time > desired_arrival_time + lasthit.GetPredictFireWindowGrace()
end

function lasthit.GetPredictDesiredArrivalTime(plan)
    if not plan then return nil end

    return plan.ideal_arrival_time or plan.arrival_time or (plan.impact_time and plan.impact_time + lasthit.GetPredictAfterHitArrivalDelay())
end

function lasthit.GetPredictScheduledIssueTime(plan, now)
    if not plan or not plan.issue_time then return nil end

    local issue_time = plan.issue_time
    local ready_time = lasthit.GetPredictReadyTime(now)
    if issue_time < ready_time then
        issue_time = ready_time
    end

    return issue_time
end

function lasthit.GetPredictScheduledArrivalTime(plan, now)
    local issue_time = lasthit.GetPredictScheduledIssueTime(plan, now)
    if not issue_time or not plan or not plan.hit_delay then return nil end

    return issue_time + plan.hit_delay
end

function lasthit.ValidatePredictPlan(hero, target, plan, now, objective, mode, current_health)
    local result = {
        mode = mode,
        objective = objective or (plan and plan.objective),
        ok = false,
        action = "reject"
    }

    if not plan or not plan.hit_delay then
        result.reason = "missing_stale_timing"
        result.stale_reason = result.reason
        return result
    end
    lasthit.SetPredictIssueWindow(plan)

    result.desired_arrival_time = lasthit.GetPredictDesiredArrivalTime(plan)
    result.open_time = plan.open_time or plan.prior_open_time or result.desired_arrival_time
    result.ideal_arrival_time = plan.ideal_arrival_time or result.desired_arrival_time
    result.latest_arrival_time = plan.latest_arrival_time or plan.deadline_time
    result.earliest_issue_time = plan.earliest_issue_time
    result.ideal_issue_time = plan.ideal_issue_time or plan.desired_issue_time or plan.issue_time
    result.latest_issue_time = plan.latest_issue_time
    result.scheduled_issue_time = lasthit.GetPredictScheduledIssueTime(plan, now)
    result.scheduled_arrival_time = lasthit.GetPredictScheduledArrivalTime(plan, now)
    result.actual_arrival_time = now and now + plan.hit_delay or nil
    result.early_arrival_margin = 0
    result.earliest_arrival_time = result.actual_arrival_time
    if hero and plan.timeline_slot and not plan.current_killable and result.actual_arrival_time then
        result.early_arrival_margin = lasthit.GetOwnAttackEarlyArrivalMargin(hero)
        if result.early_arrival_margin > 0 then
            result.earliest_arrival_time = result.actual_arrival_time - result.early_arrival_margin
        end
    end
    local no_deadline_late_grace = tonumber(lasthit.predict_no_deadline_late_grace or 0) or 0

    if not result.desired_arrival_time or not result.scheduled_arrival_time then
        result.reason = "missing_stale_timing"
        result.stale_reason = result.reason
        return result
    end

    result.issue_expired = mode ~= "direct" and mode ~= "direct_now" and mode ~= "projected_direct"
        and now and result.latest_issue_time
        and now > result.latest_issue_time
    if result.issue_expired then
        result.stale_reason = "issue_window_expired"
    end

    if lasthit.IsArrivalAfterDeadline(result.scheduled_arrival_time, plan.deadline_time) then
        result.stale_reason = "scheduled_after_deadline"
    elseif not plan.deadline_time and result.scheduled_arrival_time > result.desired_arrival_time + no_deadline_late_grace then
        result.scheduled_issue_late = result.scheduled_arrival_time - result.desired_arrival_time
        result.scheduled_no_deadline_late = true
        result.stale_reason = "scheduled_no_deadline_late"
    elseif lasthit.IsPredictFireWindowMissed(result.scheduled_arrival_time, result.desired_arrival_time) then
        result.scheduled_issue_late = result.scheduled_arrival_time - result.desired_arrival_time
        result.scheduled_late_before_deadline = false
        result.scheduled_late_without_deadline = false
        result.stale_reason = "scheduled_fire_window_missed"
    end

    result.too_late_to_fire = lasthit.IsArrivalAfterDeadline(result.actual_arrival_time, plan.deadline_time)
    result.issue_pending = lasthit.IsPredictIssuePending(plan.issue_time, now)
    result.arrival_too_early = lasthit.IsPredictPlanArrivalTooEarly(plan, result.actual_arrival_time, result.desired_arrival_time)
    result.earliest_arrival_too_early = result.earliest_arrival_time ~= result.actual_arrival_time
        and lasthit.IsPredictPlanArrivalTooEarly(plan, result.earliest_arrival_time, result.desired_arrival_time)
    if result.earliest_arrival_too_early and result.issue_pending then
        result.arrival_too_early = true
    end
    result.arrival_delta = result.actual_arrival_time and result.actual_arrival_time - result.desired_arrival_time or nil
    result.earliest_arrival_delta = result.earliest_arrival_time and result.earliest_arrival_time - result.desired_arrival_time or nil
    result.no_deadline_late = not plan.deadline_time and result.arrival_delta and result.arrival_delta > no_deadline_late_grace
    result.fire_window_missed = lasthit.IsPredictFireWindowMissed(result.actual_arrival_time, result.desired_arrival_time)

    if result.fire_window_missed then
        result.issue_late = result.actual_arrival_time - result.desired_arrival_time
        result.late_before_deadline = false
        result.late_without_deadline = false
        result.late_salvage = false
        result.fire_window_reject = true
    end

    result.late_prior_open_before_deadline = false
    result.prior_open_late = plan.prior_killable and plan.prior_open_confirmed and result.arrival_delta and result.arrival_delta > lasthit.GetPredictPriorOpenLateGrace() and not result.late_prior_open_before_deadline
    result.prior_open_unconfirmed = plan.prior_killable and not plan.prior_open_confirmed
    result.timeline_open_unconfirmed = plan.timeline_slot and not plan.current_killable and not plan.prior_open_confirmed

    if target and Entity.IsAlive(target) and hero then
        local health = current_health or Entity.GetHealth(target)
        local direct_arrival_time = result.actual_arrival_time or result.scheduled_arrival_time or result.earliest_arrival_time
        local own_damage = get_attack_damage_to_target(hero, target, direct_arrival_time, "validate_direct")
        local own_threshold = own_damage + (result.objective == OBJECTIVE_LAST_HIT and lasthit.predict_damage_epsilon or 0)
        result.own_damage = own_damage
        result.direct_attack_is_valid = result.objective ~= OBJECTIVE_DENY or is_denyable_health(target, health)
        result.direct_killable_now = result.direct_attack_is_valid and health <= own_damage
        result.current_health = health
        result.own_threshold = own_threshold
        if result.actual_arrival_time then
            result.still_killable, result.killable_reason, result.projected_health, result.known_damage, result.kill_threshold, result.safe_threshold = lasthit.IsPredictPlanStillKillableOnArrival(hero, target, plan, now, result.objective, result.actual_arrival_time, health)
        end
        if result.earliest_arrival_time and result.earliest_arrival_time ~= result.actual_arrival_time then
            result.earliest_still_killable, result.earliest_killable_reason, result.earliest_projected_health, result.earliest_known_damage, result.earliest_kill_threshold, result.earliest_safe_threshold = lasthit.IsPredictPlanStillKillableOnArrival(hero, target, plan, now, result.objective, result.earliest_arrival_time, health)
        end
        if result.scheduled_arrival_time then
            result.scheduled_still_killable, result.scheduled_killable_reason, result.scheduled_projected_health, result.scheduled_known_damage, result.scheduled_kill_threshold, result.scheduled_safe_threshold = lasthit.IsPredictPlanStillKillableOnArrival(hero, target, plan, now, result.objective, result.scheduled_arrival_time, health)
            result.scheduled_close_to_kill = lasthit.IsPredictProjectedHealthCloseToKill(result.scheduled_projected_health, result.scheduled_kill_threshold)
        end
        if (mode == "direct" or mode == "projected_direct") and (result.known_damage or 0) > 0 then
            result.direct_survival_buffer = plan.survival_buffer or lasthit.GetDirectIncomingSurvivalBuffer(own_damage)
            result.direct_survival_buffer_failed = result.projected_health
                and result.projected_health > 0
                and result.projected_health < result.direct_survival_buffer
            if result.direct_survival_buffer_failed then
                result.stale_reason = "incoming_buffer"
            end
        end
    end

    if result.scheduled_no_deadline_late then
        result.scheduled_late_without_deadline = false
        result.stale_reason = result.stale_reason or "scheduled_no_deadline_late"
    end

    if result.no_deadline_late then
        result.late_without_deadline = false
        result.no_deadline_late_salvage = false
    end

    local scheduled_late_can_fire = result.scheduled_issue_late
        and result.scheduled_still_killable == true
        and lasthit.CanPredictLateFireBeforeDeadline(result.scheduled_arrival_time, plan.deadline_time, result.scheduled_issue_late, plan)
    if scheduled_late_can_fire then
        result.scheduled_late_before_deadline = true
        result.scheduled_late_without_deadline = false
        if result.stale_reason == "scheduled_fire_window_missed" then
            result.stale_reason = nil
        end
    end

    local actual_late_can_fire = result.issue_late
        and result.still_killable == true
        and lasthit.CanPredictLateFireBeforeDeadline(result.actual_arrival_time, plan.deadline_time, result.issue_late, plan)
    if actual_late_can_fire then
        result.late_before_deadline = true
        result.late_without_deadline = false
        result.late_salvage = true
        result.fire_window_reject = false
        result.fire_window_missed = false
        if result.stale_reason == "scheduled_fire_window_missed" then
            result.stale_reason = nil
        end
    end

    result.early_arrival_can_fire = plan.timeline_slot == true
        and result.timeline_open_unconfirmed ~= true
        and result.issue_pending == true
        and result.arrival_too_early ~= true
        and result.still_killable == true
        and result.too_late_to_fire ~= true
        and result.issue_expired ~= true
        and result.fire_window_reject ~= true
        and not result.stale_reason
    local timeline_actual_commit_killable = result.early_arrival_can_fire == true
        or (result.issue_pending ~= true
            and result.arrival_too_early ~= true
            and result.still_killable == true)
    local timeline_scheduled_commit_killable = (result.issue_pending == true or result.arrival_too_early == true)
        and result.scheduled_projected_health
        and result.scheduled_kill_threshold
        and result.scheduled_projected_health > 0
        and (result.scheduled_still_killable == true or result.scheduled_close_to_kill == true)
    -- Uncalibrated own timing is already priced into earliest_arrival_time
    -- through early_arrival_margin. It should not block a valid timeline slot.
    result.timeline_unconfirmed_can_commit = result.timeline_open_unconfirmed == true
        and (timeline_actual_commit_killable == true or timeline_scheduled_commit_killable == true)
    result.timeline_open_unconfirmed_blocking = result.timeline_open_unconfirmed == true and result.timeline_unconfirmed_can_commit ~= true
    result.hold_for_issue_pending = result.issue_pending == true and result.early_arrival_can_fire ~= true
    result.hold_for_early_arrival = result.arrival_too_early == true and result.early_arrival_can_fire ~= true
    result.should_hold = not result.stale_reason and (result.hold_for_issue_pending or result.hold_for_early_arrival or result.timeline_open_unconfirmed_blocking)

    if result.fire_window_missed then
        result.late_without_deadline = false
        result.late_salvage = false
        result.fire_window_reject = true
    end

    if mode == "direct" then
        result.ok = result.too_late_to_fire ~= true
            and result.still_killable == true
            and result.direct_survival_buffer_failed ~= true
        result.action = result.ok and "fire" or "reject"
        if result.ok then
            result.reason = nil
        elseif result.too_late_to_fire then
            result.reason = "arrival_after_deadline"
        elseif result.direct_survival_buffer_failed then
            result.reason = "incoming_buffer"
        else
            result.reason = result.killable_reason or "direct_arrival_not_killable"
        end
    elseif result.too_late_to_fire then
        result.reason = "arrival_after_deadline"
    elseif result.issue_expired then
        result.reason = "issue_window_expired"
    elseif result.fire_window_reject then
        result.reason = "fire_window_missed"
    elseif result.no_deadline_late and result.no_deadline_late_salvage ~= true then
        result.reason = "no_deadline_late"
    elseif result.prior_open_late then
        result.reason = "prior_open_late"
    elseif result.hold_for_issue_pending or result.hold_for_early_arrival or result.timeline_open_unconfirmed_blocking then
        result.action = result.should_hold and "hold" or "reject"
        result.reason = result.should_hold and nil or (result.stale_reason or (result.timeline_open_unconfirmed_blocking and "timeline_open_unconfirmed" or "arrival_too_early"))
        result.ok = result.should_hold
    elseif result.prior_open_unconfirmed then
        result.reason = "prior_open_unconfirmed"
    elseif result.still_killable == false then
        result.reason = result.killable_reason
    else
        result.ok = not result.stale_reason
        result.action = result.ok and "fire" or "reject"
        result.reason = result.stale_reason
    end

    return result
end

function lasthit.GetPredictPlanStaleReason(plan, now, hero, target, current_health)
    return lasthit.ValidatePredictPlan(hero, target, plan, now, plan and plan.objective or nil, "stale", current_health).stale_reason
end

function lasthit.RejectStalePredictPlan(plan, now, reason)
    if not plan then return end

    local scheduled_issue_time = lasthit.GetPredictScheduledIssueTime(plan, now)
    local scheduled_arrival_time = lasthit.GetPredictScheduledArrivalTime(plan, now)
    local desired_arrival_time = lasthit.GetPredictDesiredArrivalTime(plan)
    local transaction = lasthit.attack_transaction
    local transaction_active = transaction and transaction.state ~= "DONE" and transaction.state ~= "CANCELLED"
    local attack_spent = transaction_active == true or ((next_attack_order_time or 0) > now)
    debug_log("PREDICT_REJECT", tostring(plan.objective) .. ":" .. tostring(reason) .. ":" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("reason=%s obj=%s src=%s target=%s future=%s attack_spent=%s cooldown_wait_in=%s scheduled_issue_in=%s scheduled_arrival_in=%s desired_arrival_in=%s issue_late=%s impact_in=%s scheduled_after_hit=%s desired_after_hit=%s deadline_in=%s arrival_in=%s prior_ready=%s open_confirmed=%s"):format(
        tostring(reason),
        tostring(plan.objective),
        debug_unit(Entity.Get(plan.source_index)),
        debug_unit(Entity.Get(plan.target_index)),
        tostring(plan.future),
        tostring(attack_spent),
        debug_number((next_attack_order_time or 0) > now and next_attack_order_time - now or nil, 3),
        debug_number(scheduled_issue_time and scheduled_issue_time - now, 3),
        debug_number(scheduled_arrival_time and scheduled_arrival_time - now, 3),
        debug_number(desired_arrival_time and desired_arrival_time - now, 3),
        debug_number(scheduled_arrival_time and desired_arrival_time and scheduled_arrival_time - desired_arrival_time or nil, 3),
        debug_number(plan.impact_time and plan.impact_time - now, 3),
        debug_number(scheduled_arrival_time and plan.impact_time and scheduled_arrival_time - plan.impact_time or nil, 3),
        debug_number(desired_arrival_time and plan.impact_time and desired_arrival_time - plan.impact_time or nil, 3),
        debug_number(plan.deadline_time and plan.deadline_time - now or nil, 3),
        debug_number(plan.arrival_time and plan.arrival_time - now, 3),
        tostring(plan.prior_killable),
        tostring(plan.prior_open_confirmed)
    ))
end

function lasthit.IsPredictPlanArrivalTooEarly(plan, arrival_time, desired_arrival_time)
    if not plan or not arrival_time then return lasthit.IsPredictArrivalTooEarly(arrival_time, desired_arrival_time) end
    if plan.objective ~= OBJECTIVE_DENY and plan.prior_killable and plan.prior_open_confirmed and plan.prior_open_time then
        return lasthit.IsPredictArrivalTooEarly(arrival_time, plan.prior_open_time + lasthit.GetPredictPriorOpenSafetyDelay())
    end

    return lasthit.IsPredictArrivalTooEarly(arrival_time, desired_arrival_time)
end

function lasthit.ConfirmPredictPriorOpenByFacing(plan, target, now, objective)
    if not plan or not plan.prior_killable or plan.prior_open_confirmed or not plan.prior_open_source_index then return false end
    if not target or not Entity.IsAlive(target) then return false end

    local open_source = Entity.Get(plan.prior_open_source_index)
    if not open_source or not Entity.IsAlive(open_source) then return false end
    if not lasthit.IsPredictDamageSourceValidForObjective(nil, open_source, target, objective) then return false end
    if not same_entity(find_facing_target(open_source), target) then return false end

    plan.prior_open_confirmed = true
    debug_log("PREDICT_REFRESH", tostring(objective) .. ":confirmed_prior_open:" .. tostring(plan.target_index), ("action=confirmed_prior_open_by_facing obj=%s target=%s open_src=%s open_in=%s"):format(
        tostring(objective),
        debug_unit(target),
        tostring(plan.prior_open_source_index),
        debug_number(plan.prior_open_time and plan.prior_open_time - now, 3)
    ))
    return true
end

function lasthit.IsArrivalAfterDeadline(arrival_time, deadline_time)
    if not arrival_time or not deadline_time then return false end

    local tick_interval = lasthit.GetPredictionTickInterval()
    if tick_interval <= 0 then return arrival_time > deadline_time end

    return lasthit.GetPredictionTickIndex(arrival_time) > lasthit.GetPredictionTickIndex(deadline_time)
end

function lasthit.CollectKnownTargetDamageEventsAfter(target, objective, after_time, now)
    local events = {}
    local target_index = Entity.GetIndex(target)

    local function add_event(source_index, source, impact_time, damage)
        if not source or not Entity.IsAlive(source) or not lasthit.IsPredictDamageSourceValidForObjective(nil, source, target, objective) then return end
        if not impact_time or not lasthit.IsTimeAfterNowByTick(impact_time, now) or impact_time <= after_time then return end

        events[#events + 1] = {
            source_index = source_index,
            impact_time = impact_time,
            damage = damage or get_attack_damage_to_target(source, target, impact_time, "events_after")
        }
    end

    for source_index, info in pairs(incoming_hits) do
        if info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            if source and refresh_predicted_incoming_hit(source, target, info, now) then
                add_event(source_index, source, info.impact_time, get_cached_hit_damage(source, target, info))
            end
        end
    end

    for source_index, info in pairs(future_hits) do
        if info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            local future_impact_time = get_visual_future_attack_impact_time(source, target, info, now)
            add_event(source_index, source, future_impact_time)
        end
    end

    lasthit.ForEachTowerSimHit(target, objective, now, function(info, source, impact_time, damage)
        add_event(info.source_index, source, impact_time, damage)
    end)

    table.sort(events, function(a, b) return a.impact_time < b.impact_time end)
    return events
end

function lasthit.GetKnownTargetDeathDeadlineAfter(target, objective, after_time, now, health)
    local projected_health = health
    local events = lasthit.CollectKnownTargetDamageEventsAfter(target, objective, after_time, now)

    for i = 1, #events do
        local event = events[i]
        projected_health = projected_health - event.damage
        if projected_health <= 0 then
            return event.impact_time, projected_health, event.source_index
        end
    end
end

function lasthit.CollectKnownTargetDamageTimelineEvents(target, objective, now)
    local events = {}
    local target_index = Entity.GetIndex(target)

    local function add_event(source_index, source, impact_time, damage, confirmed, future, tower, provenance, release_time)
        if not source or not Entity.IsAlive(source) or not lasthit.IsPredictDamageSourceValidForObjective(nil, source, target, objective) then return end
        if not impact_time or not lasthit.IsTimeAfterNowByTick(impact_time, now) then return end

        local confidence = confirmed == true and lasthit.EVENT_CONFIRMED or (tower == true and lasthit.EVENT_PREDICTED or lasthit.EVENT_SPECULATIVE)
        events[#events + 1] = lasthit.NewAttackEvent(
            source_index,
            target_index,
            objective,
            impact_time,
            damage or get_attack_damage_to_target(source, target, impact_time, "timeline"),
            provenance,
            confidence,
            future,
            tower,
            release_time
        )
    end

    for source_index, info in pairs(incoming_hits) do
        if info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            if source and refresh_predicted_incoming_hit(source, target, info, now) then
                local provenance = info.tower_attack == true and "tower_projectile"
                    or info.projectile_confirmed == true and "projectile"
                    or info.hero_attack == true and "hero_attack"
                    or "animation"
                add_event(source_index, source, info.impact_time, get_cached_hit_damage(source, target, info), true, false, info.tower_attack == true, provenance, info.release_time)
            end
        end
    end

    for source_index, info in pairs(future_hits) do
        if info.objective == objective and info.target_index == target_index then
            local source = Entity.Get(source_index)
            local future_impact_time = get_visual_future_attack_impact_time(source, target, info, now)
            add_event(source_index, source, future_impact_time, nil, false, true, false, "future", nil)
        end
    end

    lasthit.ForEachTowerSimHit(target, objective, now, function(info, source, impact_time, damage)
        add_event(info.source_index, source, impact_time, damage, false, true, true, "tower_sim", nil)
    end)

    table.sort(events, function(a, b)
        if a.impact_time ~= b.impact_time then return a.impact_time < b.impact_time end
        if a.future ~= b.future then return not a.future end
        return tostring(a.source_index) < tostring(b.source_index)
    end)

    return events
end

function lasthit.BuildKnownTargetDamageTimeline(target, objective, now)
    local events = lasthit.CollectKnownTargetDamageTimelineEvents(target, objective, now)
    local groups = {}
    local projected_health = Entity.GetHealth(target)
    local previous_impact_time = nil
    local i = 1

    while i <= #events do
        local event = events[i]
        local tick_index = lasthit.GetPredictionTickIndex(event.impact_time)
        local group_damage = 0
        local group_source_index = nil
        local group_source_future = false
        local group_time = event.impact_time
        local group_confirmed = true
        local group_tower = false
        local group_confidence = lasthit.EVENT_CONFIRMED
        local event_ids = {}
        local source_indexes = {}
        local provenances = {}

        while i <= #events and lasthit.GetPredictionTickIndex(events[i].impact_time) == tick_index do
            local grouped_event = events[i]
            group_damage = group_damage + grouped_event.damage
            group_time = math.max(group_time, grouped_event.impact_time)
            event_ids[#event_ids + 1] = grouped_event.event_id
            source_indexes[#source_indexes + 1] = grouped_event.source_index
            provenances[#provenances + 1] = grouped_event.provenance or "unknown"
            if not group_source_index or (group_source_future and not grouped_event.future) then
                group_source_index = grouped_event.source_index
                group_source_future = grouped_event.future
            end
            if not grouped_event.confirmed then
                group_confirmed = false
            end
            group_confidence = lasthit.MergeEventConfidence(group_confidence, grouped_event.confidence)
            if grouped_event.tower then
                group_tower = true
            end
            i = i + 1
        end

        local health_before = projected_health
        projected_health = projected_health - group_damage
        local slot_id = lasthit.BuildTimelineSlotId(Entity.GetIndex(target), objective, tick_index, event_ids)
        groups[#groups + 1] = {
            slot_id = slot_id,
            event_ids = event_ids,
            source_indexes = source_indexes,
            provenances = provenances,
            source_index = group_source_index,
            impact_time = group_time,
            previous_impact_time = previous_impact_time,
            damage = group_damage,
            health_before = health_before,
            health_after = projected_health,
            confirmed = group_confirmed,
            confidence = group_confidence,
            future = group_source_future,
            tower = group_tower
        }
        previous_impact_time = group_time
    end

    return groups
end

function lasthit.SelectPredictTimelineSlot(target, objective, now, projected_kill_threshold, kill_threshold_for_group, is_group_selectable)
    local groups = lasthit.BuildKnownTargetDamageTimeline(target, objective, now)
    local slot = nil
    local slot_index = nil
    local skipped_reason = nil
    local skipped_extra = nil

    for i = 1, #groups do
        local group = groups[i]
        local group_kill_threshold = kill_threshold_for_group and kill_threshold_for_group(group) or projected_kill_threshold
        if group.health_after <= 0 then
            break
        end
        if group.health_after <= group_kill_threshold and (objective ~= OBJECTIVE_DENY or is_denyable_health(target, group.health_after)) then
            local selectable = true
            local reason = nil
            local extra = nil
            if is_group_selectable then
                selectable, reason, extra = is_group_selectable(group, group_kill_threshold)
            end
            if selectable ~= false then
                slot = group
                slot_index = i
                break
            end
            skipped_reason = skipped_reason or reason
            skipped_extra = skipped_extra or extra
        end
    end

    if not slot then return nil, nil, nil, nil, skipped_reason, skipped_extra end

    local deadline_time = nil
    local deadline_health_after = nil
    local deadline_source_index = nil
    for i = slot_index + 1, #groups do
        local group = groups[i]
        if group.health_after <= 0 then
            deadline_time = group.impact_time
            deadline_health_after = group.health_after
            deadline_source_index = group.source_index
            break
        end
    end

    return slot, deadline_time, deadline_health_after, deadline_source_index
end

function lasthit.BuildTowerSetupPlanForTarget(hero, radius, target, now)
    if not lasthit.IsPredictTargetValidForObjective(hero, target, OBJECTIVE_LAST_HIT) then return nil end

    local distance = Entity.GetAbsOrigin(hero):Distance2D(Entity.GetAbsOrigin(target))
    if distance > radius then return nil end

    local hit_delay, setup_delay = get_own_attack_hit_delay(hero, target)
    if not hit_delay then return nil end

    local current_health = Entity.GetHealth(target)
    local setup_arrival_time = now + hit_delay
    local setup_damage = get_attack_damage_to_target(hero, target, setup_arrival_time, "tower_setup")
    local setup_kill_threshold = lasthit.GetPredictKillThreshold(setup_damage, OBJECTIVE_LAST_HIT)
    if current_health <= setup_damage then return nil end

    local attack_interval = tonumber(NPC.GetSecondsPerAttack(hero, false) or 0) or 0
    if attack_interval <= 0 then return nil end

    local groups = lasthit.BuildKnownTargetDamageTimeline(target, OBJECTIVE_LAST_HIT, now)
    local min_pre_hit_lead = math.max(lasthit.GetPredictionTickInterval(), tonumber(lasthit.tower_setup_min_pre_hit_lead or 0) or 0)
    local best_plan = nil

    for i = 1, #groups do
        local group = groups[i]
        if group.health_after <= 0 then break end
        if group.tower
            and group.health_after > setup_kill_threshold
            and setup_arrival_time + min_pre_hit_lead <= group.impact_time
            and group.health_before - setup_damage > 0 then
            local health_after_setup_tower = group.health_after - setup_damage
            if health_after_setup_tower > 0 then
                local deadline_time = nil
                local deadline_health_after = nil
                local deadline_source_index = nil
                for j = i + 1, #groups do
                    local after_setup_health = groups[j].health_after - setup_damage
                    if after_setup_health <= 0 then
                        deadline_time = groups[j].impact_time
                        deadline_health_after = after_setup_health
                        deadline_source_index = groups[j].source_index
                        break
                    end
                end

                if deadline_time then
                    local next_ready_time = now + (setup_delay or 0) + lasthit.GetOwnAttackReleaseDelay(hero) + attack_interval
                    local group_after_hit_delay = lasthit.GetPredictAfterHitArrivalDelayForGroup(group)
                    local desired_last_hit_arrival_time = group.impact_time + group_after_hit_delay
                    local desired_last_hit_issue_time = desired_last_hit_arrival_time - hit_delay
                    local scheduled_last_hit_issue_time = math.max(next_ready_time, desired_last_hit_issue_time)
                    local scheduled_last_hit_arrival_time = scheduled_last_hit_issue_time + hit_delay
                    local last_hit_damage = get_attack_damage_to_target(hero, target, scheduled_last_hit_arrival_time, "tower_setup_last_hit")
                    local last_hit_kill_threshold = lasthit.GetPredictKillThreshold(last_hit_damage, OBJECTIVE_LAST_HIT)

                    if health_after_setup_tower > last_hit_kill_threshold then
                        debug_log("TOWER_SETUP_REJECT", "not_killable:" .. tostring(group.source_index) .. ":" .. tostring(Entity.GetIndex(target)), ("reason=setup_after_tower_not_lasthittable tower=%s target=%s setup_arrival_in=%s tower_hit_in=%s hp_after_setup_tower=%s setup_damage=%s last_hit_damage=%s kill_threshold=%s"):format(
                            debug_unit(Entity.Get(group.source_index)),
                            debug_unit(target),
                            debug_number(setup_arrival_time - now, 3),
                            debug_number(group.impact_time - now, 3),
                            debug_number(health_after_setup_tower, 1),
                            debug_number(setup_damage, 1),
                            debug_number(last_hit_damage, 1),
                            debug_number(last_hit_kill_threshold, 1)
                        ))
                    elseif not lasthit.IsArrivalAfterDeadline(scheduled_last_hit_arrival_time, deadline_time) then
                        local plan = {
                            tower_setup = true,
                            objective = OBJECTIVE_LAST_HIT,
                            source_index = group.source_index,
                            target_index = Entity.GetIndex(target),
                            issue_time = now,
                            setup_arrival_time = setup_arrival_time,
                            hit_delay = hit_delay,
                            setup_delay = setup_delay,
                            attack_interval = attack_interval,
                            tower_impact_time = group.impact_time,
                            tower_damage = group.damage,
                            health_before_tower = group.health_before,
                            health_after_tower = group.health_after,
                            health_after_setup_tower = health_after_setup_tower,
                            setup_damage = setup_damage,
                            last_hit_damage = last_hit_damage,
                            kill_threshold = last_hit_kill_threshold,
                            setup_kill_threshold = setup_kill_threshold,
                            deadline_time = deadline_time,
                            deadline_health_after = deadline_health_after,
                            deadline_source_index = deadline_source_index,
                            next_ready_time = next_ready_time,
                            desired_last_hit_issue_time = desired_last_hit_issue_time,
                            scheduled_last_hit_issue_time = scheduled_last_hit_issue_time,
                            scheduled_last_hit_arrival_time = scheduled_last_hit_arrival_time
                        }

                        if not best_plan
                            or plan.deadline_time < best_plan.deadline_time
                            or (plan.deadline_time == best_plan.deadline_time and plan.health_after_setup_tower < best_plan.health_after_setup_tower) then
                            best_plan = plan
                        end
                    else
                        debug_log("TOWER_SETUP_REJECT", "cooldown:" .. tostring(group.source_index) .. ":" .. tostring(Entity.GetIndex(target)), ("reason=next_attack_after_deadline tower=%s target=%s setup_arrival_in=%s tower_hit_in=%s next_ready_in=%s last_hit_arrival_in=%s deadline_in=%s hp_after_setup_tower=%s own=%s"):format(
                            debug_unit(Entity.Get(group.source_index)),
                            debug_unit(target),
                            debug_number(setup_arrival_time - now, 3),
                            debug_number(group.impact_time - now, 3),
                            debug_number(next_ready_time - now, 3),
                            debug_number(scheduled_last_hit_arrival_time - now, 3),
                            debug_number(deadline_time and deadline_time - now or nil, 3),
                            debug_number(health_after_setup_tower, 1),
                            debug_number(setup_damage, 1)
                        ))
                    end
                end
            end
        end
    end

    return best_plan
end

function lasthit.BuildTowerSetupPlan(hero, radius, now)
    if not target_enemy_enabled() then return nil end

    local best_plan = nil
    local seen_targets = {}

    local function consider_target_index(target_index)
        if not target_index or seen_targets[target_index] then return end
        seen_targets[target_index] = true

        local target = Entity.Get(target_index)
        if not target or not Entity.IsAlive(target) then return end

        local plan = lasthit.BuildTowerSetupPlanForTarget(hero, radius, target, now)
        if plan and (not best_plan
            or plan.deadline_time < best_plan.deadline_time
            or (plan.deadline_time == best_plan.deadline_time and plan.health_after_setup_tower < best_plan.health_after_setup_tower)) then
            best_plan = plan
        end
    end

    for _, info in pairs(lasthit.tower_sim_hits or {}) do
        consider_target_index(info.target_index)
    end

    for _, info in pairs(incoming_hits) do
        if info.tower_attack then
            consider_target_index(info.target_index)
        end
    end

    return best_plan
end

function lasthit.BuildTimelineAttackPlan(hero, radius, target, now, objective)
    local function reject(reason, extra)
        debug_log("PREDICT_REJECT", tostring(objective) .. ":" .. reason .. ":timeline:" .. tostring(target and Entity.GetIndex(target)), ("reason=%s obj=%s src=%s target=%s impact_in=%s %s"):format(
            reason,
            tostring(objective),
            "timeline",
            debug_unit(target),
            "nil",
            extra or ""
        ))
        return nil
    end

    if not lasthit.IsPredictTargetValidForObjective(hero, target, objective) then return reject("invalid_target") end
    local distance = Entity.GetAbsOrigin(hero):Distance2D(Entity.GetAbsOrigin(target))
    if distance > radius then
        return reject("out_of_radius", ("distance=%s radius=%s"):format(debug_number(distance, 1), debug_number(radius, 1)))
    end

    local hit_delay = get_own_attack_hit_delay(hero, target)
    if not hit_delay then return reject("no_own_hit_delay") end

    local current_health = Entity.GetHealth(target)
    local earliest_arrival_time = now + hit_delay
    local own_damage = get_attack_damage_to_target(hero, target, earliest_arrival_time, "timeline_own")
    local direct_kill_threshold = own_damage
    local projected_kill_threshold = lasthit.GetPredictKillThreshold(own_damage, objective)
    local safe_kill_threshold = lasthit.GetPredictSafeKillThreshold(own_damage)
    local direct_attack_is_valid = objective ~= OBJECTIVE_DENY or is_denyable_health(target, current_health)
    local own_timing_calibrated = lasthit.IsOwnAttackTimingCalibrated(hero)

    -- Current-HP attacks are handled by BuildDirectAttackPlan so timeline plans
    -- never mutate into direct fallback shots.
    if direct_attack_is_valid and current_health <= direct_kill_threshold then
        return nil
    end

    local ready_time = lasthit.GetPredictReadyTime(now)
    local group_timing_cache = {}
    local function get_group_timing(group)
        if not group then return nil end
        if group_timing_cache[group] then return group_timing_cache[group] end

        local group_after_hit_delay = lasthit.GetPredictAfterHitArrivalDelayForGroup(group)
        local desired_arrival_time = group and group.impact_time and group.impact_time + group_after_hit_delay or earliest_arrival_time
        local desired_issue_time = desired_arrival_time - hit_delay
        local issue_time = desired_issue_time
        if issue_time < ready_time then
            issue_time = ready_time
        end
        if issue_time < now then
            issue_time = now
        end

        local temp_plan = {
            source_index = group.source_index,
            issue_time = issue_time,
            desired_issue_time = desired_issue_time,
            ideal_issue_time = desired_issue_time,
            deadline_time = nil,
            timeline_source_tower = group.tower == true
        }
        lasthit.SetPredictIssueWindow(temp_plan)

        local timing = {
            after_hit_delay = group_after_hit_delay,
            desired_arrival_time = desired_arrival_time,
            desired_issue_time = desired_issue_time,
            issue_time = issue_time,
            latest_issue_time = temp_plan.latest_issue_time
        }
        group_timing_cache[group] = timing
        return timing
    end

    local slot, deadline_time, _, deadline_source_index, skipped_reason, skipped_extra = lasthit.SelectPredictTimelineSlot(target, objective, now, projected_kill_threshold, function(group)
        local timing = get_group_timing(group)
        local group_damage = get_attack_damage_to_target(hero, target, timing and timing.desired_arrival_time or earliest_arrival_time, "timeline_slot")
        return lasthit.GetPredictKillThreshold(group_damage, objective)
    end, function(group)
        local timing = get_group_timing(group)
        if not timing then return true end
        if timing.latest_issue_time and now > timing.latest_issue_time then
            return false, "timeline_slot_issue_window_expired", ("hp=%s own=%s kill_own=%s safe_own=%s impact_in=%s desired_issue_in=%s latest_issue_in=%s hit_delay=%s"):format(
                format_int(current_health),
                debug_number(own_damage, 1),
                debug_number(direct_kill_threshold, 1),
                debug_number(safe_kill_threshold, 1),
                debug_number(group.impact_time and group.impact_time - now, 3),
                debug_number(timing.desired_issue_time and timing.desired_issue_time - now, 3),
                debug_number(timing.latest_issue_time and timing.latest_issue_time - now, 3),
                debug_number(hit_delay, 3)
            )
        end

        return true
    end)
    if not slot then
        return reject(skipped_reason or "timeline_no_killable_slot", skipped_extra or ("hp=%s own=%s kill_own=%s safe_own=%s"):format(format_int(current_health), debug_number(own_damage, 1), debug_number(direct_kill_threshold, 1), debug_number(safe_kill_threshold, 1)))
    end

    local source = Entity.Get(slot.source_index)
    if not source or not Entity.IsAlive(source) then return reject("dead_slot_source") end

    local timing = get_group_timing(slot)
    local after_hit_delay = timing and timing.after_hit_delay or lasthit.GetPredictAfterHitArrivalDelayForGroup(slot)
    local open_time = slot.impact_time
    local arrival_time = timing and timing.desired_arrival_time or (slot.impact_time + after_hit_delay)
    local ideal_arrival_time = arrival_time
    local latest_arrival_time = deadline_time
    local desired_issue_time = timing and timing.desired_issue_time or (arrival_time - hit_delay)
    local issue_time = timing and timing.issue_time or desired_issue_time

    local prior_damage = current_health - slot.health_before
    debug_log("PREDICT_PLAN", tostring(objective) .. ":" .. tostring(slot.source_index) .. ":" .. tostring(Entity.GetIndex(target)), ("obj=%s src=%s target=%s hp=%s prior=%s incoming=%s after=%s own=%s impact_in=%s prior_impact_in=%s open_in=%s open_src=%s open_confirmed=%s arrival_in=%s issue_in=%s hit_delay=%s after_hit=%s deadline_in=%s prior_ready=%s calibrated=%s err=%s"):format(
        tostring(objective),
        debug_unit(source),
        debug_unit(target),
        format_int(slot.health_before),
        debug_number(prior_damage, 1),
        debug_number(slot.damage, 1),
        debug_number(slot.health_after, 1),
        debug_number(own_damage, 1),
        debug_number(slot.impact_time - now, 3),
        debug_number(slot.previous_impact_time and slot.previous_impact_time - now or nil, 3),
        "nil",
        "nil",
        tostring(slot.confirmed),
        debug_number(arrival_time - now, 3),
        debug_number(issue_time - now, 3),
        debug_number(hit_delay, 3),
        debug_number(after_hit_delay, 3),
        debug_number(deadline_time and deadline_time - now or nil, 3),
        "timeline",
        tostring(own_timing_calibrated),
        debug_number(issue_time + hit_delay - arrival_time, 3)
    ))

    return {
        kind = "timeline",
        slot_id = slot.slot_id,
        event_ids = slot.event_ids,
        slot_confidence = slot.confidence,
        source_index = slot.source_index,
        target_index = Entity.GetIndex(target),
        impact_time = slot.impact_time,
        open_time = open_time,
        ideal_arrival_time = ideal_arrival_time,
        latest_arrival_time = latest_arrival_time,
        arrival_time = arrival_time,
        desired_issue_time = desired_issue_time,
        ideal_issue_time = desired_issue_time,
        issue_time = issue_time,
        hit_delay = hit_delay,
        deadline_time = deadline_time,
        deadline_source_index = deadline_source_index,
        objective = objective,
        health_after_incoming = slot.health_after,
        projected_kill_threshold = projected_kill_threshold,
        prior_killable = false,
        prior_open_time = nil,
        prior_open_source_index = nil,
        prior_open_confirmed = slot.confirmed,
        future = slot.future,
        timeline_slot = true,
        timeline_source_tower = slot.tower == true,
        state = slot.confirmed and lasthit.PLAN_STATE_ARMED or lasthit.PLAN_STATE_WATCHING,
        own_timing_calibrated = own_timing_calibrated
    }
end

local function is_harras_blocked_by_creep(hero, creep, now, attack_ready_time)
    if not lasthit.IsSupportedCreep(creep) or not NPC.IsKillable(creep) then return false end

    local objective = nil
    if target_enemy_enabled() and not Entity.IsSameTeam(hero, creep) then
        objective = OBJECTIVE_LAST_HIT
    elseif target_friendly_enabled() and Entity.IsSameTeam(hero, creep) and not same_entity(hero, creep) then
        objective = OBJECTIVE_DENY
    else
        return false
    end

    local health = Entity.GetHealth(creep)
    local hit_delay = get_own_attack_hit_delay(hero, creep)
    if not hit_delay then return true end

    local arrival_time = attack_ready_time + hit_delay
    local damage = get_attack_damage_to_target(hero, creep, arrival_time, "spend_attack_reserve")
    local projected_health = health - lasthit.RefreshAndGetKnownCreepDamageBefore(creep, arrival_time, now, objective)

    if objective == OBJECTIVE_DENY and not is_denyable_health(creep, math.min(health, projected_health)) then return false end

    if projected_health <= damage * SPEND_ATTACK_PROTECT_HITS then
        debug_log("HARRAS_SKIPPED_FOR_CREEP", tostring(objective) .. ":" .. tostring(Entity.GetIndex(creep)), ("reason=reserve_attack_for_creep obj=%s creep=%s hp=%s projected=%s own=%s attack_ready_in=%s hit_delay=%s"):format(
            tostring(objective),
            debug_unit(creep),
            format_int(health),
            debug_number(projected_health, 1),
            debug_number(damage, 1),
            debug_number(attack_ready_time - now, 3),
            debug_number(hit_delay, 3)
        ))
        return true
    end

    return false
end

is_harras_safe_for_creeps = function(hero, radius, now)
    local hero_pos = Entity.GetAbsOrigin(hero)
    local team_num = Entity.GetTeamNum(hero)
    local creeps = lasthit.GetSupportedCreepsInRadius(hero_pos, radius, team_num, Enum.TeamType.TEAM_BOTH)
    local attack_ready_time = lasthit.GetNextIssueTimeAfterSpendingAttack(hero, now, 0)
    if not attack_ready_time then return false end

    for i = 1, #creeps do
        if is_harras_blocked_by_creep(hero, creeps[i], now, attack_ready_time) then return false end
    end

    return true
end

local function is_last_hit_reserved_after_spending_attack(hero, creep, now, attack_ready_time)
    if not lasthit.IsLastHitTargetCreep(hero, creep) then return false end

    local health = Entity.GetHealth(creep)
    local hit_delay = get_own_attack_hit_delay(hero, creep)
    local damage = get_attack_damage_to_target(hero, creep, hit_delay and attack_ready_time + hit_delay or nil, "deny_reserve")
    if health <= damage then
        debug_log("DENY_BLOCKED_BY_LASTHIT", "now:" .. tostring(Entity.GetIndex(creep)), ("reason=enemy_killable_now creep=%s hp=%s own=%s"):format(
            debug_unit(creep),
            format_int(health),
            debug_number(damage, 1)
        ))
        return true
    end

    if not hit_delay then
        debug_log("DENY_BLOCKED_BY_LASTHIT", "no_delay:" .. tostring(Entity.GetIndex(creep)), ("reason=no_hit_delay creep=%s hp=%s own=%s"):format(
            debug_unit(creep),
            format_int(health),
            debug_number(damage, 1)
        ))
        return true
    end

    local arrival_time = attack_ready_time + hit_delay
    damage = get_attack_damage_to_target(hero, creep, arrival_time, "deny_reserve")
    local projected_health = health - lasthit.RefreshAndGetKnownCreepDamageBefore(creep, arrival_time, now, OBJECTIVE_LAST_HIT)
    if projected_health <= damage * SPEND_ATTACK_PROTECT_HITS then
        debug_log("DENY_BLOCKED_BY_LASTHIT", "projected:" .. tostring(Entity.GetIndex(creep)), ("reason=enemy_reserved creep=%s hp=%s projected=%s own=%s attack_ready_in=%s hit_delay=%s"):format(
            debug_unit(creep),
            format_int(health),
            debug_number(projected_health, 1),
            debug_number(damage, 1),
            debug_number(attack_ready_time - now, 3),
            debug_number(hit_delay, 3)
        ))
        return true
    end

    return false
end

local function is_deny_safe_for_last_hits(hero, radius, now)
    if not target_enemy_enabled() then return true end

    local hero_pos = Entity.GetAbsOrigin(hero)
    local team_num = Entity.GetTeamNum(hero)
    local creeps = lasthit.GetSupportedCreepsInRadius(hero_pos, radius, team_num, Enum.TeamType.TEAM_BOTH)
    local attack_ready_time = lasthit.GetNextIssueTimeAfterSpendingAttack(hero, now, 0)
    if not attack_ready_time then return false end

    for i = 1, #creeps do
        if is_last_hit_reserved_after_spending_attack(hero, creeps[i], now, attack_ready_time) then return false end
    end

    return true
end

function lasthit.IsPredictPlanTooLateToFire(plan, now)
    return lasthit.ValidatePredictPlan(nil, nil, plan, now, plan and plan.objective or nil, "deadline").too_late_to_fire == true
end

function lasthit.RejectLatePredictPlan(plan, now)
    if not plan then return end

    debug_log("PREDICT_REJECT", tostring(plan.objective) .. ":arrival_after_deadline:" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("reason=arrival_after_deadline obj=%s src=%s target=%s issue_late=%s arrival_if_now_in=%s deadline_in=%s deadline_src=%s impact_in=%s arrival_in=%s"):format(
        tostring(plan.objective),
        debug_unit(Entity.Get(plan.source_index)),
        debug_unit(Entity.Get(plan.target_index)),
        debug_number(now - plan.issue_time, 3),
        debug_number(plan.hit_delay, 3),
        debug_number(plan.deadline_time and plan.deadline_time - now or nil, 3),
        tostring(plan.deadline_source_index),
        debug_number(plan.impact_time and plan.impact_time - now, 3),
        debug_number(plan.arrival_time and plan.arrival_time - now, 3)
    ))
end

function lasthit.IsBetterPredictPlan(plan, best_plan)
    if not best_plan then return true end

    local plan_deadline = plan.deadline_time or math.huge
    local best_deadline = best_plan.deadline_time or math.huge
    if plan_deadline ~= best_deadline then return plan_deadline < best_deadline end

    return plan.issue_time < best_plan.issue_time
end

function lasthit.IsPredictPlanInCommitWindow(plan, now)
    if not plan or not plan.issue_time or not now then return false end

    lasthit.SetPredictIssueWindow(plan)
    local earliest_issue_time = plan.earliest_issue_time or (plan.issue_time - lasthit.GetPredictOrderSendLead())
    local latest_issue_time = plan.latest_issue_time or (plan.issue_time + lasthit.GetPredictIssueGrace(plan))

    return now >= earliest_issue_time and now <= latest_issue_time
end

function lasthit.GetPredictCommitProtectWindow()
    local tick_interval = lasthit.GetPredictionTickInterval()
    local send_lead = lasthit.GetPredictOrderSendLead()

    return math.max(ATTACK_CHECK_INTERVAL + send_lead, tick_interval * 4)
end

function lasthit.IsPredictPlanNearIssueWindow(plan, now)
    if not plan or not plan.issue_time or not now then return false end

    lasthit.SetPredictIssueWindow(plan)
    local latest_issue_time = plan.latest_issue_time or (plan.issue_time + lasthit.GetPredictIssueGrace(plan))
    if now > latest_issue_time then return false end

    return plan.issue_time - now <= lasthit.GetPredictCommitProtectWindow()
end

function lasthit.IsPredictValidationTooLateForCommit(validation)
    if not validation then return true end
    if validation.too_late_to_fire == true or validation.issue_expired == true then return true end
    if validation.reason == "arrival_after_deadline"
        or validation.reason == "fire_window_missed"
        or validation.reason == "no_deadline_late" then
        return true
    end
    if validation.stale_reason == "scheduled_after_deadline"
        or validation.stale_reason == "scheduled_fire_window_missed"
        or validation.stale_reason == "scheduled_no_deadline_late" then
        return true
    end
    if validation.scheduled_still_killable == false and validation.scheduled_close_to_kill ~= true then return true end

    return false
end

function lasthit.ShouldKeepEarlierPredictPlan(committed_plan, updated_plan, validation, now)
    if not committed_plan or not updated_plan then return false end
    if committed_plan.target_index ~= updated_plan.target_index or committed_plan.objective ~= updated_plan.objective then return false end
    if not committed_plan.issue_time or not updated_plan.issue_time then return false end
    if not lasthit.IsPredictPlanNearIssueWindow(committed_plan, now) then return false end
    if lasthit.IsPredictValidationTooLateForCommit(validation) then return false end

    local switch_margin = math.max(lasthit.GetPredictOrderSendLead(), lasthit.GetPredictionTickInterval())
    return committed_plan.issue_time <= updated_plan.issue_time + switch_margin
end

function lasthit.RefreshPredictPlanOwnTiming(hero, target, plan, now)
    if not hero or not target or not plan or not now then return plan end

    local refreshed = lasthit.CopyPlan(plan)
    local hit_delay = get_own_attack_hit_delay(hero, target)
    local desired_arrival_time = lasthit.GetPredictDesiredArrivalTime(plan)
    if not hit_delay or not desired_arrival_time then return refreshed end

    refreshed.hit_delay = hit_delay
    refreshed.desired_issue_time = desired_arrival_time - hit_delay
    refreshed.ideal_issue_time = refreshed.desired_issue_time
    refreshed.issue_time = refreshed.desired_issue_time
    local ready_time = lasthit.GetPredictReadyTime(now)
    if refreshed.issue_time < ready_time then
        refreshed.issue_time = ready_time
    end
    refreshed.own_timing_calibrated = lasthit.IsOwnAttackTimingCalibrated(hero)
    lasthit.SetPredictIssueWindow(refreshed)

    return refreshed
end

function lasthit.IsSamePredictTimelineSlot(left, right)
    if not left or not right then return false end
    if left.slot_id and right.slot_id then
        return left.target_index == right.target_index
            and left.objective == right.objective
            and left.slot_id == right.slot_id
    end
    if left.target_index ~= right.target_index or left.source_index ~= right.source_index then return false end
    if not left.impact_time or not right.impact_time then return false end

    return lasthit.GetPredictionTickIndex(left.impact_time) == lasthit.GetPredictionTickIndex(right.impact_time)
end

function lasthit.IsPredictCommittedValidationUsable(validation)
    if not validation then return false end
    if validation.too_late_to_fire or validation.stale_reason then return false end

    if validation.action == "hold" then
        if validation.reason and validation.reason ~= "timeline_open_unconfirmed" then return false end
        return validation.scheduled_still_killable ~= false
            or validation.timeline_unconfirmed_can_commit == true
            or validation.scheduled_close_to_kill == true
    end
    if validation.reason then return false end
    if validation.still_killable == false then return false end

    return validation.action == "fire"
end

function lasthit.IsPredictCommittedValidationProtectable(validation)
    if not validation or validation.too_late_to_fire then return false end
    if validation.stale_reason then return false end
    if validation.scheduled_still_killable == false and validation.scheduled_close_to_kill ~= true then return false end
    if validation.reason == "arrival_after_deadline" or validation.reason == "fire_window_missed" or validation.reason == "no_deadline_late" then return false end

    if validation.action == "hold" or validation.action == "fire" then return true end

    return validation.scheduled_still_killable == true
end

function lasthit.IsPredictCommittedValidationActualProtectable(validation)
    if not validation then return false end
    if validation.too_late_to_fire == true then return false end
    if validation.issue_expired == true then return false end
    if validation.fire_window_reject == true then return false end
    if validation.stale_reason then return false end
    if validation.still_killable ~= true then return false end
    if validation.action ~= "hold" and validation.action ~= "fire" then return false end
    if validation.reason and validation.reason ~= "timeline_open_unconfirmed" and validation.reason ~= "arrival_too_early" then return false end

    return true
end

local function find_incoming_hit_attack_plan(hero, radius, now, objective)
    clean_incoming_hits(now, hero, radius)
    clean_future_hits(now, hero, radius)

    if planned_attack and planned_attack.objective == objective then
        local target = Entity.Get(planned_attack.target_index)
        local committed_plan = planned_attack
        if target then
            committed_plan = lasthit.RefreshPredictPlanOwnTiming(hero, target, planned_attack, now)
        end
        local updated = target and lasthit.BuildTimelineAttackPlan(hero, radius, target, now, objective) or nil

        if updated then
            debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept obj=%s target=%s future=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s issue_clamped=%s"):format(
                tostring(objective),
                debug_unit(target),
                tostring(updated.future),
                debug_number(planned_attack.issue_time and planned_attack.issue_time - now, 3),
                debug_number(updated.issue_time - now, 3),
                debug_number(planned_attack.impact_time and planned_attack.impact_time - now, 3),
                debug_number(updated.impact_time - now, 3),
                "timeline"
            ))
            local committed_validation = nil
            local committed_usable = false
            local committed_protectable = false
            local committed_near_protectable = false
            local committed_actual_protectable = false
            if target and Entity.IsAlive(target) then
                committed_validation = lasthit.ValidatePredictPlan(hero, target, committed_plan, now, objective, "stale", Entity.GetHealth(target))
                committed_usable = lasthit.IsPredictCommittedValidationUsable(committed_validation)
                committed_protectable = committed_usable or lasthit.IsPredictCommittedValidationProtectable(committed_validation)
                committed_near_protectable = lasthit.ShouldKeepEarlierPredictPlan(committed_plan, updated, committed_validation, now)
                committed_actual_protectable = lasthit.IsPredictCommittedValidationActualProtectable(committed_validation)
            end
            if committed_validation
                and committed_validation.too_late_to_fire ~= true
                and committed_validation.issue_expired ~= true
                and lasthit.IsPredictPlanInCommitWindow(committed_plan, now) then
                debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept_committed obj=%s target=%s old_src=%s new_src=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s reason=active_commit_window validation=%s stale=%s scheduled_killable=%s scheduled_projected=%s"):format(
                    tostring(objective),
                    debug_unit(target),
                    tostring(planned_attack.source_index),
                    tostring(updated.source_index),
                    debug_number(committed_plan.issue_time and committed_plan.issue_time - now, 3),
                    debug_number(updated.issue_time - now, 3),
                    debug_number(committed_plan.impact_time and committed_plan.impact_time - now, 3),
                    debug_number(updated.impact_time - now, 3),
                    tostring(committed_validation and committed_validation.action or nil),
                    tostring(committed_validation and committed_validation.stale_reason or committed_validation and committed_validation.reason or nil),
                    tostring(committed_validation and committed_validation.scheduled_still_killable or nil),
                    debug_number(committed_validation and committed_validation.scheduled_projected_health or nil, 1)
                ))
                return committed_plan
            end
            local later_refresh_slip = committed_plan.issue_time and updated.issue_time
                and updated.issue_time - committed_plan.issue_time > math.max(lasthit.GetPredictCommitProtectWindow(), lasthit.GetPredictionTickInterval() * 2)
            if committed_actual_protectable and later_refresh_slip and lasthit.IsPredictPlanNearIssueWindow(committed_plan, now) then
                debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept_committed obj=%s target=%s old_src=%s new_src=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s reason=avoid_later_refresh validation=%s stale=%s actual_killable=%s actual_projected=%s scheduled_killable=%s scheduled_projected=%s"):format(
                    tostring(objective),
                    debug_unit(target),
                    tostring(planned_attack.source_index),
                    tostring(updated.source_index),
                    debug_number(committed_plan.issue_time and committed_plan.issue_time - now, 3),
                    debug_number(updated.issue_time - now, 3),
                    debug_number(committed_plan.impact_time and committed_plan.impact_time - now, 3),
                    debug_number(updated.impact_time - now, 3),
                    tostring(committed_validation and committed_validation.action or nil),
                    tostring(committed_validation and committed_validation.stale_reason or committed_validation and committed_validation.reason or nil),
                    tostring(committed_validation and committed_validation.still_killable or nil),
                    debug_number(committed_validation and committed_validation.projected_health or nil, 1),
                    tostring(committed_validation and committed_validation.scheduled_still_killable or nil),
                    debug_number(committed_validation and committed_validation.scheduled_projected_health or nil, 1)
                ))
                return committed_plan
            end
            if committed_near_protectable and not lasthit.IsSamePredictTimelineSlot(committed_plan, updated) then
                debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept_committed obj=%s target=%s old_src=%s new_src=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s reason=near_earlier_issue validation=%s stale=%s scheduled_killable=%s scheduled_projected=%s"):format(
                    tostring(objective),
                    debug_unit(target),
                    tostring(planned_attack.source_index),
                    tostring(updated.source_index),
                    debug_number(committed_plan.issue_time and committed_plan.issue_time - now, 3),
                    debug_number(updated.issue_time - now, 3),
                    debug_number(committed_plan.impact_time and committed_plan.impact_time - now, 3),
                    debug_number(updated.impact_time - now, 3),
                    tostring(committed_validation and committed_validation.action or nil),
                    tostring(committed_validation and committed_validation.stale_reason or committed_validation and committed_validation.reason or nil),
                    tostring(committed_validation and committed_validation.scheduled_still_killable or nil),
                    debug_number(committed_validation and committed_validation.scheduled_projected_health or nil, 1)
                ))
                return committed_plan
            end
            local issue_protect_window = math.max(lasthit.GetPredictOrderSendLead(), lasthit.GetPredictionTickInterval())
            local old_issue_is_not_later = committed_plan.issue_time and updated.issue_time and committed_plan.issue_time <= updated.issue_time + issue_protect_window
            if committed_protectable and old_issue_is_not_later and not lasthit.IsSamePredictTimelineSlot(committed_plan, updated) then
                debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept_committed obj=%s target=%s old_src=%s new_src=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s reason=earlier_issue validation=%s stale=%s scheduled_killable=%s scheduled_projected=%s"):format(
                    tostring(objective),
                    debug_unit(target),
                    tostring(planned_attack.source_index),
                    tostring(updated.source_index),
                    debug_number(planned_attack.issue_time and planned_attack.issue_time - now, 3),
                    debug_number(updated.issue_time - now, 3),
                    debug_number(planned_attack.impact_time and planned_attack.impact_time - now, 3),
                    debug_number(updated.impact_time - now, 3),
                    tostring(committed_validation and committed_validation.action or nil),
                    tostring(committed_validation and committed_validation.stale_reason or committed_validation and committed_validation.reason or nil),
                    tostring(committed_validation and committed_validation.scheduled_still_killable or nil),
                    debug_number(committed_validation and committed_validation.scheduled_projected_health or nil, 1)
                ))
                return committed_plan
            end
            if committed_protectable and lasthit.IsPredictPlanInCommitWindow(committed_plan, now) and not lasthit.IsSamePredictTimelineSlot(committed_plan, updated) then
                debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept_committed obj=%s target=%s old_src=%s new_src=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s reason=commit_window validation=%s stale=%s scheduled_killable=%s scheduled_projected=%s"):format(
                        tostring(objective),
                        debug_unit(target),
                        tostring(planned_attack.source_index),
                        tostring(updated.source_index),
                        debug_number(planned_attack.issue_time and planned_attack.issue_time - now, 3),
                        debug_number(updated.issue_time - now, 3),
                        debug_number(planned_attack.impact_time and planned_attack.impact_time - now, 3),
                        debug_number(updated.impact_time - now, 3),
                        tostring(committed_validation and committed_validation.action or nil),
                        tostring(committed_validation and committed_validation.stale_reason or committed_validation and committed_validation.reason or nil),
                        tostring(committed_validation and committed_validation.scheduled_still_killable or nil),
                        debug_number(committed_validation and committed_validation.scheduled_projected_health or nil, 1)
                ))
                return committed_plan
            end
            if lasthit.IsPredictPlanTooLateToFire(updated, now) then
                lasthit.RejectLatePredictPlan(updated, now)
                if committed_protectable then
                    debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept_committed obj=%s target=%s old_src=%s new_src=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s reason=updated_too_late validation=%s stale=%s scheduled_killable=%s scheduled_projected=%s"):format(
                        tostring(objective),
                        debug_unit(target),
                        tostring(planned_attack.source_index),
                        tostring(updated.source_index),
                        debug_number(planned_attack.issue_time and planned_attack.issue_time - now, 3),
                        debug_number(updated.issue_time - now, 3),
                        debug_number(planned_attack.impact_time and planned_attack.impact_time - now, 3),
                        debug_number(updated.impact_time - now, 3),
                        tostring(committed_validation and committed_validation.action or nil),
                        tostring(committed_validation and committed_validation.stale_reason or committed_validation and committed_validation.reason or nil),
                        tostring(committed_validation and committed_validation.scheduled_still_killable or nil),
                        debug_number(committed_validation and committed_validation.scheduled_projected_health or nil, 1)
                    ))
                    return committed_plan
                else
                    clear_planned_attack()
                end
            else
                local stale_reason = lasthit.GetPredictPlanStaleReason(updated, now, hero, target)
                if stale_reason then
                    lasthit.RejectStalePredictPlan(updated, now, stale_reason)
                    if committed_protectable then
                        debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept_committed obj=%s target=%s old_src=%s new_src=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s reason=updated_stale_%s validation=%s stale=%s scheduled_killable=%s scheduled_projected=%s"):format(
                            tostring(objective),
                            debug_unit(target),
                            tostring(planned_attack.source_index),
                            tostring(updated.source_index),
                            debug_number(planned_attack.issue_time and planned_attack.issue_time - now, 3),
                            debug_number(updated.issue_time - now, 3),
                            debug_number(planned_attack.impact_time and planned_attack.impact_time - now, 3),
                            debug_number(updated.impact_time - now, 3),
                            tostring(stale_reason),
                            tostring(committed_validation and committed_validation.action or nil),
                            tostring(committed_validation and committed_validation.stale_reason or committed_validation and committed_validation.reason or nil),
                            tostring(committed_validation and committed_validation.scheduled_still_killable or nil),
                            debug_number(committed_validation and committed_validation.scheduled_projected_health or nil, 1)
                        ))
                        return committed_plan
                    else
                        clear_planned_attack()
                    end
                else
                    return updated
                end
            end

        else
            local committed_validation = nil
            local committed_usable = false
            local committed_protectable = false
            local committed_actual_protectable = false
            if target and Entity.IsAlive(target) and lasthit.IsPredictTargetValidForObjective(hero, target, objective) and lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
                committed_validation = lasthit.ValidatePredictPlan(hero, target, committed_plan, now, objective, "stale", Entity.GetHealth(target))
                committed_usable = lasthit.IsPredictCommittedValidationUsable(committed_validation)
                committed_protectable = committed_usable or lasthit.IsPredictCommittedValidationProtectable(committed_validation)
                committed_actual_protectable = lasthit.IsPredictCommittedValidationActualProtectable(committed_validation)
                if committed_protectable or committed_actual_protectable then
                    local keep_reason = committed_protectable and "no_timeline_slot_validated" or "no_timeline_slot_actual_killable"
                    debug_log("PREDICT_REFRESH", tostring(objective) .. ":" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=kept_committed obj=%s target=%s old_src=%s new_src=%s old_issue_in=%s new_issue_in=%s old_impact_in=%s new_impact_in=%s reason=%s validation=%s usable=%s protectable=%s actual_protectable=%s scheduled_killable=%s scheduled_projected=%s scheduled_threshold=%s scheduled_close=%s actual_killable=%s actual_projected=%s"):format(
                        tostring(objective),
                        debug_unit(target),
                        tostring(planned_attack.source_index),
                        "nil",
                        debug_number(planned_attack.issue_time and planned_attack.issue_time - now, 3),
                        "nil",
                        debug_number(planned_attack.impact_time and planned_attack.impact_time - now, 3),
                        "nil",
                        tostring(keep_reason),
                        tostring(committed_validation.action),
                        tostring(committed_usable),
                        tostring(committed_protectable),
                        tostring(committed_actual_protectable),
                        tostring(committed_validation.scheduled_still_killable),
                        debug_number(committed_validation.scheduled_projected_health, 1),
                        debug_number(committed_validation.scheduled_kill_threshold, 1),
                        tostring(committed_validation.scheduled_close_to_kill),
                        tostring(committed_validation.still_killable),
                        debug_number(committed_validation.projected_health, 1)
                    ))
                    return committed_plan
                end
            end
            debug_log("PREDICT_REFRESH", tostring(objective) .. ":cleared:" .. tostring(planned_attack.source_index) .. ":" .. tostring(planned_attack.target_index), ("action=cleared obj=%s old_target=%s old_issue_in=%s old_impact_in=%s reason=no_timeline_slot validation=%s validation_reason=%s stale=%s too_late=%s usable=%s protectable=%s scheduled_killable=%s scheduled_projected=%s scheduled_threshold=%s scheduled_close=%s actual_killable=%s actual_projected=%s"):format(
                tostring(objective),
                debug_unit(target),
                debug_number(planned_attack.issue_time and planned_attack.issue_time - now, 3),
                debug_number(planned_attack.impact_time and planned_attack.impact_time - now, 3),
                tostring(committed_validation and committed_validation.action or nil),
                tostring(committed_validation and committed_validation.reason or nil),
                tostring(committed_validation and committed_validation.stale_reason or nil),
                tostring(committed_validation and committed_validation.too_late_to_fire or nil),
                tostring(committed_usable),
                tostring(committed_protectable),
                tostring(committed_validation and committed_validation.scheduled_still_killable or nil),
                debug_number(committed_validation and committed_validation.scheduled_projected_health or nil, 1),
                debug_number(committed_validation and committed_validation.scheduled_kill_threshold or nil, 1),
                tostring(committed_validation and committed_validation.scheduled_close_to_kill or nil),
                tostring(committed_validation and committed_validation.still_killable or nil),
                debug_number(committed_validation and committed_validation.projected_health or nil, 1)
            ))
            clear_planned_attack()
        end
    end

    local best_plan = nil
    local seen_targets = {}

    local function consider_target(target)
        if not target or not Entity.IsAlive(target) then return end
        local target_index = Entity.GetIndex(target)
        if seen_targets[target_index] then return end
        seen_targets[target_index] = true

        local plan = lasthit.BuildTimelineAttackPlan(hero, radius, target, now, objective)
        local stale_reason = plan and lasthit.GetPredictPlanStaleReason(plan, now, hero, target)
        if plan and lasthit.IsPredictPlanTooLateToFire(plan, now) then
            lasthit.RejectLatePredictPlan(plan, now)
        elseif plan and stale_reason then
            lasthit.RejectStalePredictPlan(plan, now, stale_reason)
        elseif plan and lasthit.IsBetterPredictPlan(plan, best_plan) then
            best_plan = plan
        end
    end

    for source_index, info in pairs(incoming_hits) do
        local source = Entity.Get(source_index)
        local target = Entity.Get(info.target_index)

        if info.objective == objective then
            if refresh_predicted_incoming_hit(source, target, info, now) then
                consider_target(target)
            else
                incoming_hits[source_index] = nil
            end
        end
    end

    for source_index, info in pairs(future_hits) do
        local source = Entity.Get(source_index)
        local target = Entity.Get(info.target_index)
        if info.objective == objective and is_future_hit_possible(source, target, info, now, false) then
            consider_target(target)
        end
    end

    return best_plan
end

local function try_predicted_attack(player, hero, radius, now, objective, order_name, current_order)
    local had_planned_objective = planned_attack and planned_attack.objective == objective
    local plan = find_incoming_hit_attack_plan(hero, radius, now, objective)
    if not plan then
        local objective_incoming, objective_future = lasthit.CountPredictObjectiveEvents(objective)
        local block_direct = false
        debug_log("PREDICT_NO_PLAN", tostring(objective), ("obj=%s incoming=%s future=%s obj_incoming=%s obj_future=%s had_plan=%s block_direct=%s planned=%s next_attack_in=%s"):format(
            tostring(objective),
            debug_count(incoming_hits),
            debug_count(future_hits),
            tostring(objective_incoming),
            tostring(objective_future),
            tostring(had_planned_objective),
            tostring(block_direct),
            tostring(planned_attack and planned_attack.objective or nil),
            debug_number(next_attack_order_time - now, 3)
        ))
        return false, false, block_direct
    end

    local target = Entity.Get(plan.target_index)
    if not target or not Entity.IsAlive(target) then
        clear_planned_attack()
        return false, false, false
    end

    local desired_arrival_time = lasthit.GetPredictDesiredArrivalTime(plan)
    local fresh_hit_delay = get_own_attack_hit_delay(hero, target)
    if not desired_arrival_time or not fresh_hit_delay then
        clear_planned_attack()
        return false, false, false
    end

    local current_health = Entity.GetHealth(target)

    lasthit.ConfirmPredictPriorOpenByFacing(plan, target, now, objective)

    plan = lasthit.CopyPlan(plan)
    plan.hit_delay = fresh_hit_delay
    plan.desired_issue_time = desired_arrival_time - plan.hit_delay
    plan.ideal_issue_time = plan.desired_issue_time
    plan.issue_time = plan.desired_issue_time
    local ready_time = lasthit.GetPredictReadyTime(now)
    if plan.issue_time < ready_time then
        plan.issue_time = ready_time
    end
    lasthit.SetPredictIssueWindow(plan)

    local validation = lasthit.ValidatePredictPlan(hero, target, plan, now, objective, "fire", current_health)
    plan.state = lasthit.GetPredictPlanState(plan, now, validation)

    if validation.too_late_to_fire then
        lasthit.RejectLatePredictPlan(plan, now)
        if planned_attack and planned_attack.target_index == plan.target_index then
            clear_planned_attack()
        end
        return false, false, false
    end

    if validation.issue_expired then
        lasthit.RejectStalePredictPlan(plan, now, "issue_window_expired")
        if planned_attack and planned_attack.target_index == plan.target_index then
            clear_planned_attack()
        end
        return false, false, false
    end

    local attack_arrival_time = validation.actual_arrival_time
    if validation.fire_window_missed then
        debug_log("PREDICT_REJECT", tostring(objective) .. ":fire_window_missed:" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("reason=fire_window_missed obj=%s src=%s target=%s hp=%s impact_in=%s issue_late=%s max_late=%s arrival_if_ordered_in=%s earliest_arrival_in=%s early_margin=%s desired_arrival_in=%s open_confirmed=%s earliest_killable=%s earliest_reason=%s deadline_in=%s deadline_slack=%s"):format(
            tostring(objective),
            debug_unit(Entity.Get(plan.source_index)),
            debug_unit(target),
            format_int(current_health),
            debug_number(plan.impact_time and plan.impact_time - now, 3),
            debug_number(validation.issue_late, 3),
            debug_number(lasthit.GetPredictLateFireMax(), 3),
            debug_number(attack_arrival_time - now, 3),
            debug_number(validation.earliest_arrival_time and validation.earliest_arrival_time - now or nil, 3),
            debug_number(validation.early_arrival_margin, 3),
            debug_number(desired_arrival_time - now, 3),
            tostring(plan.prior_open_confirmed),
            tostring(validation.earliest_still_killable),
            tostring(validation.earliest_killable_reason),
            debug_number(plan.deadline_time and plan.deadline_time - now or nil, 3),
            debug_number(plan.deadline_time and plan.deadline_time - attack_arrival_time or nil, 3)
        ))
        if planned_attack and planned_attack.target_index == plan.target_index then
            clear_planned_attack()
        end
        return false, false, false
    end

    local arrival_delta = validation.arrival_delta
    if validation.prior_open_late then
        debug_log("PREDICT_REJECT", tostring(objective) .. ":prior_open_late:" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("reason=prior_open_late obj=%s target=%s hp=%s impact_in=%s open_in=%s open_src=%s arrival_in=%s arrival_delta=%s grace=%s hit_delay=%s"):format(
            tostring(objective),
            debug_unit(target),
            format_int(current_health),
            debug_number(plan.impact_time and plan.impact_time - now, 3),
            debug_number(plan.prior_open_time and plan.prior_open_time - now, 3),
            tostring(plan.prior_open_source_index),
            debug_number(desired_arrival_time - now, 3),
            debug_number(arrival_delta, 3),
            debug_number(lasthit.GetPredictPriorOpenLateGrace(), 3),
            debug_number(plan.hit_delay, 3)
        ))
        if planned_attack and planned_attack.target_index == plan.target_index then
            clear_planned_attack()
        end
        return false, false, false
    end

    local arrival_too_early = validation.arrival_too_early
    local issue_pending = validation.issue_pending
    local hold_for_issue_pending = validation.hold_for_issue_pending
    local hold_for_early_arrival = validation.hold_for_early_arrival
    local timeline_open_unconfirmed = validation.timeline_open_unconfirmed_blocking
    if hold_for_issue_pending or hold_for_early_arrival or timeline_open_unconfirmed then
        local should_hold = validation.should_hold
        local hold_stale_reason = validation.stale_reason
        debug_log("PREDICT_HOLD", tostring(objective) .. ":" .. tostring(plan.target_index), ("obj=%s target=%s state=%s plan_id=%s slot=%s future=%s prior_ready=%s open_in=%s open_src=%s open_confirmed=%s open_unconfirmed=%s open_blocking=%s open_commit=%s issue_in=%s latest_issue_in=%s impact_in=%s arrival_in=%s earliest_arrival_in=%s early_margin=%s hit_delay=%s deadline_in=%s arrival_delta=%s earliest_delta=%s send_lead=%s arrival_lead=%s arrival_too_early=%s earliest_too_early=%s issue_pending=%s should_hold=%s next_attack_in=%s"):format(
            tostring(objective),
            debug_unit(target),
            tostring(plan.state),
            tostring(plan.plan_id),
            tostring(plan.slot_id),
            tostring(plan.future),
            tostring(plan.prior_killable),
            debug_number(plan.prior_open_time and plan.prior_open_time - now, 3),
            tostring(plan.prior_open_source_index),
            tostring(plan.prior_open_confirmed),
            tostring(validation.timeline_open_unconfirmed),
            tostring(validation.timeline_open_unconfirmed_blocking),
            tostring(validation.timeline_unconfirmed_can_commit),
            debug_number(plan.issue_time - now, 3),
            debug_number(plan.latest_issue_time and plan.latest_issue_time - now, 3),
            debug_number(plan.impact_time - now, 3),
            debug_number(desired_arrival_time - now, 3),
            debug_number(validation.earliest_arrival_time and validation.earliest_arrival_time - now or nil, 3),
            debug_number(validation.early_arrival_margin, 3),
            debug_number(plan.hit_delay, 3),
            debug_number(plan.deadline_time and plan.deadline_time - now or nil, 3),
            debug_number(arrival_delta, 3),
            debug_number(validation.earliest_arrival_delta, 3),
            debug_number(lasthit.GetPredictOrderSendLead(), 3),
            debug_number(lasthit.GetPredictArrivalEarlyLead(), 3),
            tostring(arrival_too_early),
            tostring(validation.earliest_arrival_too_early),
            tostring(issue_pending),
            tostring(should_hold),
            debug_number(next_attack_order_time - now, 3)
        ))
        if should_hold then
            lasthit.SetFocusTarget(target, objective)
            planned_attack = lasthit.PrepareCommittedPlan(plan, now, validation)
            return false, true, true
        end

        if hold_for_issue_pending or hold_for_early_arrival or timeline_open_unconfirmed then
            if hold_stale_reason then
                lasthit.RejectStalePredictPlan(plan, now, hold_stale_reason)
            end
            if planned_attack and planned_attack.target_index == plan.target_index then
                clear_planned_attack()
            end
            return false, false, false
        end
    end

    if validation.prior_open_unconfirmed then
        debug_log("PREDICT_REJECT", tostring(objective) .. ":prior_open_unconfirmed:" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("reason=prior_open_unconfirmed obj=%s target=%s hp=%s impact_in=%s open_in=%s open_src=%s arrival_in=%s issue_late=%s hit_delay=%s"):format(
            tostring(objective),
            debug_unit(target),
            format_int(current_health),
            debug_number(plan.impact_time and plan.impact_time - now, 3),
            debug_number(plan.prior_open_time and plan.prior_open_time - now, 3),
            tostring(plan.prior_open_source_index),
            debug_number(desired_arrival_time - now, 3),
            debug_number(now - plan.desired_issue_time, 3),
            debug_number(plan.hit_delay, 3)
        ))
        if planned_attack and planned_attack.target_index == plan.target_index then
            clear_planned_attack()
        end
        return false, false, false
    end

    if not validation.still_killable then
        debug_log("PREDICT_REJECT", tostring(objective) .. ":" .. tostring(validation.killable_reason) .. ":" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("reason=%s obj=%s target=%s hp=%s projected=%s known_before=%s kill_own=%s safe_own=%s arrival_in=%s impact_in=%s hit_delay=%s"):format(
            tostring(validation.killable_reason),
            tostring(objective),
            debug_unit(target),
            format_int(current_health),
            debug_number(validation.projected_health, 1),
            debug_number(validation.known_damage, 1),
            debug_number(validation.kill_threshold, 1),
            debug_number(validation.safe_threshold, 1),
            debug_number(attack_arrival_time - now, 3),
            debug_number(plan.impact_time and plan.impact_time - now, 3),
            debug_number(plan.hit_delay, 3)
        ))
        if planned_attack and planned_attack.target_index == plan.target_index then
            clear_planned_attack()
        end
        return false, false, false
    end

    if validation.ok ~= true or validation.action ~= "fire" then
        debug_log("PREDICT_REJECT", tostring(objective) .. ":validator_reject:" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("reason=%s action=%s obj=%s target=%s hp=%s impact_in=%s arrival_in=%s hit_delay=%s deadline_in=%s"):format(
            tostring(validation.reason or "validator_reject"),
            tostring(validation.action),
            tostring(objective),
            debug_unit(target),
            format_int(current_health),
            debug_number(plan.impact_time and plan.impact_time - now, 3),
            debug_number(attack_arrival_time and attack_arrival_time - now or nil, 3),
            debug_number(plan.hit_delay, 3),
            debug_number(plan.deadline_time and plan.deadline_time - now or nil, 3)
        ))
        if planned_attack and planned_attack.target_index == plan.target_index then
            clear_planned_attack()
        end
        return false, false, false
    end

    if objective == OBJECTIVE_DENY and not is_deny_safe_for_last_hits(hero, radius, now) then
        debug_log("PREDICT_REJECT", tostring(objective) .. ":last_hit_reserved:" .. tostring(plan.source_index) .. ":" .. tostring(plan.target_index), ("reason=last_hit_reserved obj=%s target=%s hp=%s issue_in=%s arrival_in=%s hit_delay=%s"):format(
            tostring(objective),
            debug_unit(target),
            format_int(current_health),
            debug_number(plan.issue_time and plan.issue_time - now, 3),
            debug_number(attack_arrival_time and attack_arrival_time - now or nil, 3),
            debug_number(plan.hit_delay, 3)
        ))
        if planned_attack and planned_attack.target_index == plan.target_index then
            clear_planned_attack()
        end
        return false, false, false
    end

    plan = lasthit.PrepareCommittedPlan(plan, now, validation) or plan
    plan.state = lasthit.PLAN_STATE_ISSUED
    clear_planned_attack()
    debug_log("PREDICT_FIRE", tostring(objective) .. ":" .. tostring(plan.target_index), ("obj=%s target=%s state=%s plan_id=%s slot=%s future=%s prior_ready=%s open_in=%s open_src=%s open_confirmed=%s open_unconfirmed=%s open_commit=%s early_fire=%s hp=%s issue_late=%s desired_issue_late=%s latest_issue_in=%s impact_in=%s desired_arrival_in=%s arrival_if_ordered_in=%s arrival_after_hit=%s desired_after_hit=%s model_delta=%s hit_delay=%s deadline_in=%s deadline_slack=%s"):format(
        tostring(objective),
        debug_unit(target),
        tostring(plan.state),
        tostring(plan.plan_id),
        tostring(plan.slot_id),
        tostring(plan.future),
        tostring(plan.prior_killable),
        debug_number(plan.prior_open_time and plan.prior_open_time - now, 3),
        tostring(plan.prior_open_source_index),
        tostring(plan.prior_open_confirmed),
        tostring(validation.timeline_open_unconfirmed),
        tostring(validation.timeline_unconfirmed_can_commit),
        tostring(validation.early_arrival_can_fire),
        format_int(current_health),
        debug_number(now - plan.issue_time, 3),
        debug_number(plan.desired_issue_time and now - plan.desired_issue_time or nil, 3),
        debug_number(plan.latest_issue_time and plan.latest_issue_time - now, 3),
        debug_number(plan.impact_time - now, 3),
        debug_number(desired_arrival_time - now, 3),
        debug_number(attack_arrival_time and attack_arrival_time - now or nil, 3),
        debug_number(attack_arrival_time and plan.impact_time and attack_arrival_time - plan.impact_time or nil, 3),
        debug_number(desired_arrival_time and plan.impact_time and desired_arrival_time - plan.impact_time or nil, 3),
        debug_number(arrival_delta, 3),
        debug_number(plan.hit_delay, 3),
        debug_number(plan.deadline_time and plan.deadline_time - now or nil, 3),
        debug_number(plan.deadline_time and attack_arrival_time and plan.deadline_time - attack_arrival_time or nil, 3)
    ))
    issue_attack_order(player, hero, target, now, order_name, current_order)
    return true, false, true
end

local function draw_incoming_hit_box(target, hit_in, timer_type, layout)
    local screen_pos, visible = Render.WorldToScreen(get_healthbar_world_pos(target))
    if not visible then return end

    local label = "Снаряд через"
    if timer_type == "release" then
        label = "Выпуск через"
    elseif timer_type == "melee" then
        label = "Удар через"
    elseif timer_type == "future_melee" then
        label = "Следующий удар через"
    elseif timer_type == "future_ranged" then
        label = "Следующий снаряд через"
    end
    local text = ("%s %.2f"):format(label, math.max(0, hit_in))
    local text_size = Render.TextSize(ORDER_TEXT_FONT, layout.font_size, text)
    local width = text_size.x + layout.padding * 2
    local height = layout.line_height + layout.padding * 2
    local x = math.floor(screen_pos.x - width * 0.5)
    local y = math.floor(screen_pos.y - height - layout.screen_gap - layout.line_height * 3)

    Render.FilledRect(Vec2(x, y), Vec2(x + width, y + height), PROJECTILE_BOX_BG)
    Render.Rect(Vec2(x, y), Vec2(x + width, y + height), PROJECTILE_BOX_BORDER)
    Render.Text(ORDER_TEXT_FONT, layout.font_size, text, Vec2(x + layout.padding, y + layout.padding), PROJECTILE_TEXT)
end

local function should_replace_target_hit(current, hit_in, timer_type)
    if not current then return true end

    local function priority(value)
        if value == "melee" or value == "impact" then return 3 end
        if value == "release" then return 2 end

        return 1
    end

    local hit_priority = priority(timer_type)
    local current_priority = priority(current.timer_type)
    if hit_priority ~= current_priority then return hit_priority > current_priority end

    return hit_in < current.hit_in
end

local function draw_incoming_hit_debug(hero, radius, now, layout)
    update_creep_cache(hero, radius, now)
    clean_debug_hits(now, hero, radius)
    clean_future_hits(now, hero, radius)

    local target_hits = {}

    for i = 1, #creep_cache do
        local creep = Entity.Get(creep_cache[i])
        if is_lane_creep(creep) then
            local target, hit_in, timer_type = get_debug_hit_target_and_time(creep, now)
            if not target then
                target, hit_in, timer_type = get_future_hit_target_and_time(creep, now)
            end

            if target and hit_in and lasthit.IsUnitInsideWorkRadius(hero, radius, creep) and lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
                local start_pos, start_visible = Render.WorldToScreen(get_healthbar_world_pos(creep))
                local end_pos, end_visible = Render.WorldToScreen(get_healthbar_world_pos(target))

                if start_visible and end_visible then
                    Render.Line(start_pos, end_pos, PROJECTILE_LINE_COLOR, 1)

                    local target_index = Entity.GetIndex(target)
                    if should_replace_target_hit(target_hits[target_index], hit_in, timer_type) then
                        target_hits[target_index] = {
                            hit_in = hit_in,
                            timer_type = timer_type
                        }
                    end
                end
            end
        end
    end

    for target_index, info in pairs(target_hits) do
        local target = Entity.Get(target_index)
        if target and Entity.IsAlive(target) then
            draw_incoming_hit_box(target, info.hit_in, info.timer_type, layout)
        end
    end
end

local function draw_creep_box(hero, creep, layout)
    if not Entity.IsAlive(creep) then return end

    local health = Entity.GetHealth(creep)
    local max_health = Entity.GetMaxHealth(creep)
    local last_hit_damage = get_last_hit_damage(hero, creep)
    local damage_text = ("Мин:%s"):format(format_int(last_hit_damage))
    local healthbar_pos = get_healthbar_world_pos(creep)
    local screen_pos, visible = Render.WorldToScreen(healthbar_pos)

    if not visible then return end

    local name_text = clean_creep_name(NPC.GetUnitName(creep))
    local health_text = ("%s/%s"):format(format_int(health), format_int(max_health))
    local name_size = Render.TextSize(ORDER_TEXT_FONT, layout.font_size, name_text)
    local damage_size = Render.TextSize(ORDER_TEXT_FONT, layout.font_size, damage_text)
    local health_size = Render.TextSize(ORDER_TEXT_FONT, layout.font_size, health_text)
    local top_width = name_size.x + layout.column_gap + damage_size.x
    local width = math.max(top_width, health_size.x) + layout.padding * 2
    local height = layout.padding * 2 + layout.line_height * 2
    local x = math.floor(screen_pos.x - width * 0.5)
    local y = math.floor(screen_pos.y - height - layout.screen_gap)
    local start_pos = Vec2(x, y)
    local end_pos = Vec2(x + width, y + height)
    local border = Entity.IsSameTeam(hero, creep) and CREEP_BOX_FRIEND or CREEP_BOX_ENEMY
    local health_color = health <= last_hit_damage and CREEP_BOX_KILLABLE or CREEP_BOX_TEXT

    Render.FilledRect(start_pos, end_pos, CREEP_BOX_BG)
    Render.Rect(start_pos, end_pos, border)
    Render.Text(ORDER_TEXT_FONT, layout.font_size, name_text, Vec2(x + layout.padding, y + layout.padding), border)
    Render.Text(ORDER_TEXT_FONT, layout.font_size, damage_text, Vec2(x + width - layout.padding - damage_size.x, y + layout.padding), CREEP_BOX_TEXT)
    Render.Text(ORDER_TEXT_FONT, layout.font_size, health_text, Vec2(x + layout.padding, y + layout.padding + layout.line_height), health_color)
end

local function draw_creep_boxes(hero, radius, now)
    update_creep_cache(hero, radius, now)

    local layout = get_creep_box_layout()

    for i = 1, #creep_cache do
        local creep = Entity.Get(creep_cache[i])
        if creep and ((Entity.IsSameTeam(hero, creep) and target_friendly_enabled()) or (not Entity.IsSameTeam(hero, creep) and target_enemy_enabled())) then
            draw_creep_box(hero, creep, layout)
        end
    end
end

function lasthit.GetSelectedTargetMarkerParticle()
    local index = lasthit.target_marker_particle:Get() + 1
    local particle = lasthit.target_marker_particles[index]
    if not particle then
        particle = lasthit.target_marker_particles[1]
        index = 1
    end

    return particle, index
end

function lasthit.GetTargetMarkerAttachment(particle)
    local particle_attachment = Enum and Enum.ParticleAttachment
    if not particle_attachment then return 0 end

    if particle and particle.attach == "overhead" then
        return particle_attachment.PATTACH_OVERHEAD_FOLLOW
            or particle_attachment.PATTACH_ABSORIGIN_FOLLOW
            or 0
    end

    return particle_attachment.PATTACH_ABSORIGIN_FOLLOW or 0
end

function lasthit.GetTargetMarkerControlPosition(target, particle)
    local pos = target and Entity.GetAbsOrigin(target)
    if not pos then return nil end

    local ground_z = tonumber(World.GetGroundZ(pos.x, pos.y) or pos.z) or pos.z
    local z = math.max(pos.z or ground_z, ground_z) + (tonumber(particle and particle.cp2_offset or 0) or 0)
    return Vector(pos.x, pos.y, z)
end

function lasthit.GetTargetMarkerRuntimePath(particle)
    if not particle or type(particle.path) ~= "string" then return nil end

    local path = particle.path
    local particle_path = path:match(":(particles/.*)$")
    if particle_path then path = particle_path end
    path = path:gsub("%.vpcf_c$", ".vpcf")

    return path
end

function lasthit.GetTargetMarkerTarget(hero, radius)
    local target = lasthit.GetFocusTarget()
    if target then return target end

    target = attack_target_index and Entity.Get(attack_target_index) or nil
    if is_lane_creep(target) and lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
        lasthit.SetFocusTarget(target, current_order_name)
        return target
    end

    target = protected_order_target_index and Entity.Get(protected_order_target_index) or nil
    if is_lane_creep(target) and lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
        lasthit.SetFocusTarget(target, current_order_name)
        return target
    end

    target = planned_attack and Entity.Get(planned_attack.target_index) or nil
    if is_lane_creep(target) and lasthit.IsUnitInsideWorkRadius(hero, radius, target) then
        lasthit.SetFocusTarget(target, planned_attack.objective)
        return target
    end

    if target_enemy_enabled() then
        target = find_last_hit_target(hero, radius)
        if is_lane_creep(target) then
            lasthit.SetFocusTarget(target, OBJECTIVE_LAST_HIT)
            return target
        end
    end

    if target_friendly_enabled() then
        target = find_deny_target(hero, radius)
        if is_lane_creep(target) then
            lasthit.SetFocusTarget(target, OBJECTIVE_DENY)
            return target
        end
    end

    return nil
end

function lasthit.UpdateTargetMarkerParticle(hero, radius)
    if not lasthit.visualize_target:Get() then
        lasthit.DestroyTargetMarkerParticle()
        return
    end

    if not Particle or not Particle.Create then
        lasthit.DestroyTargetMarkerParticle()
        return
    end

    local target = lasthit.GetTargetMarkerTarget(hero, radius)
    if not target then
        lasthit.DestroyTargetMarkerParticle()
        return
    end

    local particle, particle_index = lasthit.GetSelectedTargetMarkerParticle()
    local particle_path = lasthit.GetTargetMarkerRuntimePath(particle)
    if not particle_path or particle_path == "" then
        lasthit.DestroyTargetMarkerParticle()
        return
    end

    local target_index = Entity.GetIndex(target)
    local attachment = lasthit.GetTargetMarkerAttachment(particle)
    if lasthit.target_marker_particle_handle
        and (lasthit.target_marker_target_index ~= target_index
            or lasthit.target_marker_particle_index ~= particle_index
            or lasthit.target_marker_particle_path ~= particle_path
            or lasthit.target_marker_attachment ~= attachment) then
        lasthit.DestroyTargetMarkerParticle()
    end

    if not lasthit.target_marker_particle_handle then
        local ok, fx = pcall(Particle.Create, particle_path, attachment, target)
        if not ok then fx = nil end
        if not fx then
            local now = GlobalVars.GetCurTime()
            if (lasthit.target_marker_fail_log_until or 0) <= now then
                lasthit.target_marker_fail_log_until = now + 1.0
                debug_log("TARGET_MARKER_FAIL", tostring(target_index), ("target=%s particle=%s path=%s attachment=%s"):format(
                    debug_unit(target),
                    tostring(particle.name),
                    tostring(particle_path),
                    tostring(attachment)
                ))
            end
            return
        end

        lasthit.target_marker_particle_handle = fx
        lasthit.target_marker_target_index = target_index
        lasthit.target_marker_particle_index = particle_index
        lasthit.target_marker_particle_path = particle_path
        lasthit.target_marker_attachment = attachment
    end

    local marker_pos = lasthit.GetTargetMarkerControlPosition(target, particle)
    if marker_pos and Particle.SetControlPoint then
        Particle.SetControlPoint(lasthit.target_marker_particle_handle, 2, marker_pos)
    end
end

local function draw_current_order_box(hero, layout)
    if not lasthit.work_indicator:Get() then return end

    local show_status = lasthit.work_status_indicator:Get()
    local show_cooldown = lasthit.cooldown_indicator:Get()
    if not show_status and not show_cooldown then return end

    local cooldown_progress = get_attack_cooldown_progress(GlobalVars.GetCurTime(), hero)
    local order_name = lasthit.current_order_display_name or lasthit.attack_cooldown_display_name or current_order_name or attack_cooldown_order_name

    local screen_pos, visible = Render.WorldToScreen(get_healthbar_world_pos(hero))
    if not visible then return end

    local scale = get_hero_order_screen_scale() * get_ui_scale()
    local font_size = math.max(10, math.floor(HERO_ORDER_TARGET_TEXT_SIZE * scale + 0.5))
    local line_height = math.max(8, HERO_ORDER_TARGET_LINE_HEIGHT * scale)
    local resolution_t = get_resolution_scale_t()
    local up_nudge = HERO_ORDER_1080_UP_NUDGE + (HERO_ORDER_4K_UP_NUDGE - HERO_ORDER_1080_UP_NUDGE) * resolution_t
    local screen_gap = math.max(4, HERO_ORDER_TARGET_SCREEN_GAP * scale) + up_nudge
    local text_offset = HERO_ORDER_TARGET_TEXT_OFFSET_LINES
    local bar_offset = HERO_ORDER_TARGET_BAR_OFFSET_LINES
    local text_y = math.floor(screen_pos.y - screen_gap - line_height * text_offset - HERO_ORDER_TEXT_UP_NUDGE - HERO_ORDER_4K_TEXT_UP_NUDGE * resolution_t)
    local bar_base_y = math.floor(screen_pos.y - screen_gap - line_height * bar_offset)

    if show_status and order_name then
        local text_size = Render.TextSize(ORDER_TEXT_FONT, font_size, order_name)
        local x = math.floor(screen_pos.x - text_size.x * 0.5)
        Render.Text(ORDER_TEXT_FONT, font_size, order_name, Vec2(x, text_y), HERO_ORDER_TEXT_COLOR)
    end

    if not show_cooldown then return end

    cooldown_progress = cooldown_progress or 1

    local width_trim = HERO_ORDER_1080_WIDTH_TRIM * (1 - resolution_t)
    local bar_width = math.max(80, HERO_ORDER_TARGET_BAR_WIDTH * scale - width_trim)
    local bar_height = math.max(3, HERO_ORDER_TARGET_BAR_HEIGHT * scale)
    local base_bar_height = math.max(3, HERO_ORDER_BASE_BAR_HEIGHT * scale)
    local bar_gap = math.max(3, HERO_ORDER_TARGET_BAR_GAP * scale)
    local bar_x = math.floor(screen_pos.x - bar_width * 0.5)
    local bar_y = bar_base_y + font_size + bar_gap - math.max(0, (bar_height - base_bar_height) * 0.5) - HERO_ORDER_THICK_BAR_UP_NUDGE - HERO_ORDER_4K_BAR_UP_NUDGE * resolution_t + HERO_ORDER_1080_BAR_DOWN_NUDGE * (1 - resolution_t)
    local fill_width = bar_width * cooldown_progress

    Render.FilledRect(Vec2(bar_x, bar_y), Vec2(bar_x + bar_width, bar_y + bar_height), HERO_ORDER_BAR_BG)
    if fill_width > 0 then
        Render.Gradient(
            Vec2(bar_x, bar_y),
            Vec2(bar_x + fill_width, bar_y + bar_height),
            HERO_ORDER_BAR_FILL_LEFT,
            HERO_ORDER_BAR_FILL_RIGHT,
            HERO_ORDER_BAR_FILL_LEFT,
            HERO_ORDER_BAR_FILL_RIGHT
        )
    end
    Render.Rect(Vec2(bar_x, bar_y), Vec2(bar_x + bar_width, bar_y + bar_height), HERO_ORDER_BAR_OUTLINE, nil, nil, 1.5)
end

function lasthit.OnUpdate()
    if not is_work_active() then
        next_move_order_time = 0
        next_attack_order_time = 0
        reset_work_hold()
        clear_current_order()
        if not cooldown_show_always_enabled() then
            clear_attack_cooldown()
        end
        incoming_hits = {}
        future_hits = {}
        debug_hits = {}
        lasthit.ClearPendingHeroAttacks()
        lasthit.ClearAttackTransaction()
        lasthit.ClearTowerSimulator()
        lasthit.split_attack_locks = {}
        lasthit.split_sync_pending = {}
        clear_planned_attack()
        clear_attack_lock()
        lasthit.ClearFocusTarget()
        return
    end

    begin_work_hold()

    local now = GlobalVars.GetCurTime()

    local player = Players.GetLocal()

    if not player then return end

    local hero = Heroes.GetLocal()

    if not hero or not Entity.IsAlive(hero) then
        incoming_hits = {}
        future_hits = {}
        debug_hits = {}
        lasthit.ClearPendingHeroAttacks()
        lasthit.ClearAttackTransaction()
        lasthit.ClearTowerSimulator()
        lasthit.split_attack_locks = {}
        lasthit.split_sync_pending = {}
        clear_current_order()
        clear_attack_cooldown()
        clear_planned_attack()
        clear_attack_lock()
        lasthit.ClearFocusTarget()
        return
    end

    local hero_attack_locked = is_attack_locked(now)
    lasthit.PruneSplitAttackLocks(now)
    local hero_split_locked = lasthit.IsSplitUnitLocked(hero, now)

    local radius = get_work_radius(hero)
    lasthit.PrunePredictionsOutsideRadius(hero, radius)
    lasthit.PromotePendingHeroAttacks(hero, radius, now)
    lasthit.UpdateTowerSimulator(hero, radius, now)
    local has_enemy_creep = target_enemy_enabled() and lasthit.HasObjectiveCreepInRadius(hero, radius, OBJECTIVE_LAST_HIT)
    local has_friendly_creep = target_friendly_enabled() and lasthit.HasObjectiveCreepInRadius(hero, radius, OBJECTIVE_DENY)
    local prediction_hold_for_move = false

    lasthit.TrySplitReadyLastHits(player, hero, radius, now)

    if has_enemy_creep and not hero_attack_locked and not hero_split_locked then
        local did_predict_attack, holding_predict_attack, block_direct_attack = try_predicted_attack(player, hero, radius, now, OBJECTIVE_LAST_HIT, "Прогноз ластхита", "Lasthit")
        if did_predict_attack then return end
        if holding_predict_attack then
            prediction_hold_for_move = true
        elseif block_direct_attack then
            prediction_hold_for_move = true
            debug_log("DIRECT_BLOCKED_BY_PREDICT", tostring(OBJECTIVE_LAST_HIT), ("obj=%s reason=timeline_path planned=%s"):format(
                tostring(OBJECTIVE_LAST_HIT),
                tostring(planned_attack and planned_attack.objective or nil)
            ))
        elseif try_attack_last_hit(player, hero, radius, now) then
            return
        elseif try_tower_setup_attack(player, hero, radius, now) then
            return
        end

    elseif not has_enemy_creep and planned_attack and planned_attack.objective == OBJECTIVE_LAST_HIT then
        clear_planned_attack()
    end

    local last_hit_plan_pending = lasthit.IsPredictPlanBlockingObjective(planned_attack, OBJECTIVE_LAST_HIT)
    if not prediction_hold_for_move and not hero_attack_locked and not hero_split_locked then
        if has_friendly_creep and not last_hit_plan_pending and is_deny_safe_for_last_hits(hero, radius, now) then
            local did_predict_deny, holding_predict_deny, block_direct_deny = try_predicted_attack(player, hero, radius, now, OBJECTIVE_DENY, "Прогноз деная", "Deny")
            if did_predict_deny then return end
            if holding_predict_deny then
                prediction_hold_for_move = true
            elseif block_direct_deny then
                prediction_hold_for_move = true
                debug_log("DIRECT_BLOCKED_BY_PREDICT", tostring(OBJECTIVE_DENY), ("obj=%s reason=timeline_path planned=%s"):format(
                    tostring(OBJECTIVE_DENY),
                    tostring(planned_attack and planned_attack.objective or nil)
                ))
            elseif try_attack_deny(player, hero, radius, now) then
                return
            end

        elseif planned_attack and planned_attack.objective == OBJECTIVE_DENY then
            clear_planned_attack()
        elseif last_hit_plan_pending then
            debug_log("DENY_BLOCKED_BY_LASTHIT", "planned:" .. tostring(planned_attack.target_index), ("reason=planned_last_hit target=%s issue_in=%s impact_in=%s"):format(
                debug_unit(Entity.Get(planned_attack.target_index)),
                debug_number(planned_attack.issue_time and planned_attack.issue_time - now, 3),
                debug_number(planned_attack.impact_time and planned_attack.impact_time - now, 3)
            ))
        end
    end

    if not prediction_hold_for_move and not hero_attack_locked and not hero_split_locked and try_attack_harras(player, hero, now) then return end

    if not lasthit.move_to_cursor:Get() then return end
    if now < next_move_order_time then return end

    local cursor_pos = Input.GetWorldCursorPos()

    if not cursor_pos then return end

    local issuer_units = Player.GetSelectedUnits(player)
    issuer_units = lasthit.FilterSplitUnlockedUnits(issuer_units, now)

    if not issuer_units or #issuer_units == 0 then return end

    Player.PrepareUnitOrders(
        player,
        Enum.UnitOrder.DOTA_UNIT_ORDER_MOVE_TO_POSITION,
        nil,
        cursor_pos,
        nil,
        Enum.PlayerOrderIssuer.DOTA_ORDER_ISSUER_SELECTED_UNITS,
        issuer_units,
        false,
        true,
        true,
        false,
        nil,
        false
    )

    next_move_order_time = now + MOVE_ORDER_INTERVAL
    set_current_order("Move", "Движение")
    add_order_log("Движение")
end

function lasthit.OnDraw()
    draw_order_log()

    if not is_work_active() then
        local show_cooldown_always = cooldown_show_always_enabled()
        reset_work_hold()
        clear_attack_lock()
        clear_current_order()
        if not show_cooldown_always then
            clear_attack_cooldown()
        end
        creep_cache = {}
        incoming_hits = {}
        future_hits = {}
        debug_hits = {}
        lasthit.ClearPendingHeroAttacks()
        lasthit.ClearAttackTransaction()
        lasthit.ClearTowerSimulator()
        lasthit.split_attack_locks = {}
        lasthit.split_sync_pending = {}
        clear_planned_attack()
        lasthit.ClearFocusTarget()
        next_creep_scan_time = 0
        destroy_range_particle()
        lasthit.DestroyTargetMarkerParticle()
        if show_cooldown_always then
            local hero = Heroes.GetLocal()
            if hero and Entity.IsAlive(hero) then
                draw_current_order_box(hero, get_creep_box_layout())
            end
        end
        return
    end

    begin_work_hold()

    local hero = Heroes.GetLocal()

    if not hero or not Entity.IsAlive(hero) then
        creep_cache = {}
        incoming_hits = {}
        future_hits = {}
        debug_hits = {}
        lasthit.ClearPendingHeroAttacks()
        lasthit.ClearAttackTransaction()
        lasthit.ClearTowerSimulator()
        lasthit.split_attack_locks = {}
        lasthit.split_sync_pending = {}
        clear_current_order()
        clear_attack_cooldown()
        clear_planned_attack()
        clear_attack_lock()
        lasthit.ClearFocusTarget()
        destroy_range_particle()
        lasthit.DestroyTargetMarkerParticle()
        return
    end

    local hero_index = Entity.GetIndex(hero)
    local radius = get_work_radius(hero)
    local now = GlobalVars.GetCurTime()
    local layout = get_creep_box_layout()

    draw_current_order_box(hero, layout)
    lasthit.UpdateTargetMarkerParticle(hero, radius)
    if lasthit.overhead_display:Get() then
        draw_creep_boxes(hero, radius, now)
    end

    if lasthit.projectile_debug:Get() then
        draw_incoming_hit_debug(hero, radius, now, layout)
    end

    if range_particle and range_particle_hero_index ~= hero_index then destroy_range_particle() end
    if range_particle then
        Particle.SetControlPoint(range_particle, 0, get_range_particle_center(hero))
        Particle.SetControlPoint(range_particle, 2, Vector(radius, 255, 0))
        return
    end

    if not held_particle_path then return end

    range_particle = Particle.Create(held_particle_path, Enum.ParticleAttachment.PATTACH_WORLDORIGIN)
    if not range_particle then return end

    range_particle_hero_index = hero_index
    Particle.SetControlPoint(range_particle, 0, get_range_particle_center(hero))
    Particle.SetControlPoint(range_particle, 1, RANGE_COLOR)
    Particle.SetControlPoint(range_particle, 2, Vector(radius, 255, 0))
    Particle.SetControlPoint(range_particle, 3, Vector(1, 0, 0))
end

function lasthit.OnUnitAnimation(data)
    if not data or not data.unit then return end

    local sequence_name = tostring(data.sequenceName or ""):lower()
    local is_attack_sequence = sequence_name:find("attack", 1, true)

    if should_track_incoming_hits() and is_attack_sequence then
        remember_creep_attack_prediction(data.unit, data.castpoint)
        lasthit.RememberHeroAttackAnimation(data.unit, data.castpoint)
    end

    local hero = Heroes.GetLocal()
    if not hero or not same_entity(data.unit, hero) or not is_attack_sequence then return end

    local now = GlobalVars.GetCurTime()
    local animation_tick = lasthit.GetServerTickSafe()
    local timing_sample = lasthit.attack_timing_sample
    local attack_point = tonumber(data.castpoint) or lasthit.GetScaledAttackPoint(hero)
    lasthit.RememberScaledAttackPoint(attack_point)
    if not timing_sample.last_order_consumed
        and timing_sample.last_order_hero_index == Entity.GetIndex(hero)
        and timing_sample.last_order_target_index
        and attack_target_index
        and timing_sample.last_order_target_index == attack_target_index
        and timing_sample.last_order_expire_time
        and now <= timing_sample.last_order_expire_time then
        lasthit.RememberAttackStartLatency(timing_sample.last_order_time or last_attack_order_time, now, timing_sample.last_order_tick, animation_tick, timing_sample.last_order_setup_delay)
        timing_sample.last_order_consumed = true
    end
    timing_sample.last_animation_time = now
    timing_sample.last_animation_tick = animation_tick
    timing_sample.last_animation_target_index = attack_target_index
    start_attack_cooldown(hero, now, attack_point)
    lasthit.MarkAttackTransactionAnimated(hero, attack_target_index, now, attack_point)
    debug_log("ATTACK_ANIM", tostring(attack_target_index or "manual"), ("hero=%s target_index=%s sequence=%s castpoint=%s order_setup=%s start_latency=%s start_ticks=%s cooldown_end_in=%s"):format(
        debug_unit(hero),
        tostring(attack_target_index),
        tostring(data.sequenceName),
        debug_number(attack_point, 3),
        debug_number(timing_sample.last_order_setup_delay, 3),
        debug_number(lasthit.GetPredictedAttackStartLatency(), 3),
        debug_number(PREDICT_ATTACK_TIMING.start_latency_ticks, 2),
        debug_number(lasthit.attack_cooldown_pending_end - now, 3)
    ))

    if not attack_target_index then return end

    attack_started = true
    attack_lock_until = now + attack_point + ATTACK_LOCK_BUFFER
    protect_orders_for_target(attack_target_index, attack_lock_until)
end

function lasthit.OnProjectile(data)
    if not data or not data.isAttack then return end

    local hero = Heroes.GetLocal()
    if hero and same_entity(data.source, hero) then
        local now = GlobalVars.GetCurTime()
        local projectile_tick = lasthit.GetServerTickSafe()
        local timing_sample = lasthit.attack_timing_sample
        local projectile_target_index = data.target and Entity.GetIndex(data.target) or nil
        local launch_tick = tonumber(data.launch_tick or 0) or 0
        local max_impact_time = tonumber(data.maxImpactTime)
        local max_impact_in = max_impact_time and max_impact_time > now and max_impact_time - now or nil
        local impact_time, projectile_travel, projectile_distance, projectile_speed, impact_source = nil, nil, nil, nil, nil
        if launch_tick <= 0 then launch_tick = projectile_tick end
        if projectile_target_index
            and timing_sample.last_order_hero_index == Entity.GetIndex(hero)
            and timing_sample.last_animation_target_index == projectile_target_index then
            lasthit.RememberAttackProjectileRelease(timing_sample.last_animation_time, now, timing_sample.last_animation_tick, launch_tick)
        end
        if data.target then
            impact_time, projectile_travel, projectile_distance, projectile_speed, impact_source = estimate_projectile_impact_time_from_entities(data, now)
            lasthit.RememberAttackProjectileImpact(hero, data.target, now, data.moveSpeed, data.maxImpactTime)
        end
        lasthit.MarkAttackTransactionReleased(hero, projectile_target_index, now, impact_time, now)
        confirm_attack_cooldown_release(hero, now)
        debug_log("ATTACK_PROJECTILE", tostring(projectile_target_index or "nil"), ("hero=%s target=%s launch_tick=%s release_point=%s release_ticks=%s travel=%s dist=%s speed=%s impact_in=%s impact_src=%s impact_bias=%s max_impact_in=%s cooldown_left=%s"):format(
            debug_unit(hero),
            debug_unit(data.target),
            tostring(launch_tick or "nil"),
            debug_number(lasthit.GetScaledAttackPoint(hero), 3),
            debug_number(PREDICT_ATTACK_TIMING.release_ticks, 2),
            debug_number(projectile_travel, 3),
            debug_number(projectile_distance, 1),
            debug_number(projectile_speed, 1),
            debug_number(impact_time and impact_time - now, 3),
            tostring(impact_source or "nil"),
            debug_number(PREDICT_ATTACK_TIMING.impact_bias, 3),
            debug_number(max_impact_in, 3),
            debug_number(attack_cooldown_end - now, 3)
        ))
    end

    if attack_target_index and same_entity(data.source, hero) and data.target and Entity.GetIndex(data.target) == attack_target_index then finish_attack_lock(true) end

    if should_track_incoming_hits() then
        lasthit.RememberTowerAttackProjectile(data)
        remember_ranged_projectile(data)
        lasthit.RememberHeroAttackProjectile(data)
    end
end

function lasthit.OnPrepareUnitOrders(data)
    if not data or not lasthit.cancel_user_action:Get() then return true end

    local now = GlobalVars.GetCurTime()
    if now >= protected_order_until then
        clear_order_protection()
        return true
    end

    if not is_work_active() then
        clear_order_protection()
        return true
    end

    local player = Players.GetLocal()
    local hero = Heroes.GetLocal()
    if data.player and player and not same_entity(data.player, player) then return true end

    local protected_target = protected_order_target_index and Entity.Get(protected_order_target_index)
    if not protected_target or not Entity.IsAlive(protected_target) then
        clear_order_protection()
        return true
    end

    if data.order == Enum.UnitOrder.DOTA_UNIT_ORDER_ATTACK_TARGET
        and data.target and Entity.GetIndex(data.target) == protected_order_target_index
        and hero and data.npc and same_entity(data.npc, hero) then
        return true
    end

    return false
end

return lasthit
