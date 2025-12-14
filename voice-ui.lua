-- voice-ui.lua - Voice recording UI components (mini/dot modes)
-- Uses panel-base for consistent styling
--
-- Usage:
--   local voiceUI = require("voice-ui")
--   voiceUI.show("mini")  -- or "dot"
--   voiceUI.hide("mini")
--   voiceUI.setTranscribing("mini")

local Panel = require("panel-base")

local M = {}

-- Status files for communication with Python scripts
M.statusFile = os.getenv("HOME") .. "/.recordings/status"
M.levelFile = os.getenv("HOME") .. "/.recordings/level"
M.partialFile = os.getenv("HOME") .. "/.recordings/partial"
M.transcribeStatusFile = os.getenv("HOME") .. "/.recordings/transcribe_status"
M.silenceFile = os.getenv("HOME") .. "/.recordings/silence"

-- State
M.canvas = nil
M.timers = {}
M.levelHistory = {}
M.maxHistoryLength = 60

-- Read a status file safely
function M.readFile(path)
    local f = io.open(path, "r")
    if f then
        local content = f:read("*a")
        f:close()
        return content
    end
    return nil
end

-- Clean up status files
function M.cleanupFiles()
    os.remove(M.statusFile)
    os.remove(M.levelFile)
    os.remove(M.partialFile)
    os.remove(M.transcribeStatusFile)
    os.remove(M.silenceFile)
end

-----------------------------------------------------------
-- MINI UI - Compact overlay with waveform and silence bar
-----------------------------------------------------------

function M.showMini()
    if M.canvas then return end

    local screen = hs.screen.mainScreen():fullFrame()
    local uiWidth = 280
    local uiHeight = 100

    M.canvas = hs.canvas.new({x = screen.w - uiWidth - 20, y = 40, w = uiWidth, h = uiHeight})
    M.canvas:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)
    M.canvas:level(hs.canvas.windowLevels.overlay)

    -- Background
    M.canvas[1] = {
        type = "rectangle",
        fillColor = Panel.colors.background,
        roundedRectRadii = {xRadius = 12, yRadius = 12},
    }

    -- Border glow
    M.canvas[2] = {
        type = "rectangle",
        strokeColor = Panel.colors.border,
        strokeWidth = 1,
        fillColor = Panel.colors.transparent,
        roundedRectRadii = {xRadius = 12, yRadius = 12},
    }

    -- Recording dot
    M.canvas[3] = {
        type = "circle",
        center = {x = 20, y = 20},
        radius = 6,
        fillColor = Panel.colors.recording,
        strokeColor = Panel.withAlpha(Panel.colors.recording, 0.5),
        strokeWidth = 2,
    }

    -- Status text
    M.canvas[4] = {
        type = "text",
        text = hs.styledtext.new("Recording", {
            font = Panel.fonts.body,
            color = Panel.colors.text,
        }),
        frame = {x = 35, y = 10, w = 100, h = 20},
    }

    -- Waveform background
    M.canvas[5] = {
        type = "rectangle",
        frame = {x = 15, y = 38, w = uiWidth - 30, h = 24},
        fillColor = Panel.colors.waveformBg,
        roundedRectRadii = Panel.radii.gauge,
    }

    -- Waveform bars (indices 6-25, 20 bars)
    local barCount = 20
    local barWidth = (uiWidth - 40) / barCount
    for i = 1, barCount do
        M.canvas[5 + i] = {
            type = "rectangle",
            frame = {x = 18 + (i-1) * barWidth, y = 45, w = barWidth - 2, h = 10},
            fillColor = Panel.colors.accent,
            roundedRectRadii = Panel.radii.small,
        }
    end

    -- Silence label
    M.canvas[26] = {
        type = "text",
        text = hs.styledtext.new("Silence", {
            font = Panel.fonts.tiny,
            color = Panel.colors.textDim,
        }),
        frame = {x = 15, y = 68, w = 50, h = 15},
    }

    -- Silence bar background
    M.canvas[27] = {
        type = "rectangle",
        frame = {x = 60, y = 70, w = uiWidth - 80, h = 10},
        fillColor = Panel.colors.gaugeBg,
        roundedRectRadii = {xRadius = 5, yRadius = 5},
    }

    -- Silence bar fill
    M.canvas[28] = {
        type = "rectangle",
        frame = {x = 60, y = 70, w = 0, h = 10},
        fillColor = Panel.colors.success,
        roundedRectRadii = {xRadius = 5, yRadius = 5},
    }

    M.canvas:show()

    -- Initialize level history
    M.levelHistory = {}

    -- Start update timer
    local alpha = 1.0
    local dir = -1
    M.timers.mini = hs.timer.doEvery(0.03, function()
        if not M.canvas then return end

        -- Pulse the recording dot
        alpha = alpha + (dir * 0.04)
        if alpha <= 0.3 then dir = 1 elseif alpha >= 1.0 then dir = -1 end
        M.canvas[3].fillColor = Panel.withAlpha(Panel.colors.recording, alpha)
        M.canvas[3].strokeColor = Panel.withAlpha(Panel.colors.recording, alpha * 0.5)

        -- Read and update waveform
        local levelStr = M.readFile(M.levelFile)
        if levelStr then
            local level = tonumber(levelStr) or 0
            table.insert(M.levelHistory, level)
            if #M.levelHistory > 20 then
                table.remove(M.levelHistory, 1)
            end

            local barCount = 20
            local barWidth = (uiWidth - 40) / barCount
            local centerY = 50
            local maxBarHeight = 18

            for i = 1, barCount do
                local histIndex = math.min(i, #M.levelHistory)
                local barLevel = M.levelHistory[histIndex] or 0.02
                local amplifiedLevel = math.min(1.0, barLevel * 10)
                local barHeight = math.max(3, amplifiedLevel * maxBarHeight)
                local topY = centerY - barHeight / 2

                M.canvas[5 + i].frame = {x = 18 + (i-1) * barWidth, y = topY, w = barWidth - 2, h = barHeight}
                M.canvas[5 + i].fillColor = Panel.getLevelColor(amplifiedLevel)
            end
        end

        -- Read and update silence bar
        local silenceStr = M.readFile(M.silenceFile)
        if silenceStr then
            local silence = tonumber(silenceStr) or 0
            local barWidth = (uiWidth - 80) * silence
            M.canvas[28].frame = {x = 60, y = 70, w = barWidth, h = 10}
            M.canvas[28].fillColor = Panel.getProgressColor(silence, false)
        end
    end)
end

function M.hideMini()
    if M.timers.mini then M.timers.mini:stop(); M.timers.mini = nil end
    if M.canvas then M.canvas:delete(); M.canvas = nil end
    M.levelHistory = {}
end

-- Update mini UI to show transcribing state
function M.setMiniTranscribing()
    if M.canvas then
        -- Change dot to orange
        M.canvas[3].fillColor = Panel.colors.transcribing
        M.canvas[3].strokeColor = Panel.withAlpha(Panel.colors.transcribing, 0.5)
        -- Update text
        M.canvas[4].text = hs.styledtext.new("Transcribing", {
            font = Panel.fonts.body,
            color = Panel.colors.text,
        })
        -- Stop pulsing
        if M.timers.mini then M.timers.mini:stop(); M.timers.mini = nil end
    end
end

-----------------------------------------------------------
-- DOT UI - Just a pulsating dot
-----------------------------------------------------------

function M.showDot()
    if M.canvas then return end

    local screen = hs.screen.mainScreen():fullFrame()
    M.canvas = hs.canvas.new({x = screen.w - 50, y = 40, w = 30, h = 30})
    M.canvas:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)
    M.canvas:level(hs.canvas.windowLevels.overlay)

    M.canvas[1] = {
        type = "circle",
        center = {x = 15, y = 15},
        radius = 12,
        fillColor = Panel.colors.recording,
        strokeColor = Panel.withAlpha(Panel.colors.recording, 0.5),
        strokeWidth = 3,
    }

    M.canvas:show()

    local alpha = 1.0
    local dir = -1
    M.timers.dot = hs.timer.doEvery(0.05, function()
        alpha = alpha + (dir * 0.04)
        if alpha <= 0.3 then dir = 1 elseif alpha >= 1.0 then dir = -1 end
        if M.canvas then
            M.canvas[1].fillColor = Panel.withAlpha(Panel.colors.recording, alpha)
            M.canvas[1].strokeColor = Panel.withAlpha(Panel.colors.recording, alpha * 0.5)
        end
    end)
end

function M.hideDot()
    if M.timers.dot then M.timers.dot:stop(); M.timers.dot = nil end
    if M.canvas then M.canvas:delete(); M.canvas = nil end
end

function M.setDotTranscribing()
    if M.canvas then
        M.canvas[1].fillColor = Panel.colors.transcribing
        M.canvas[1].strokeColor = Panel.withAlpha(Panel.colors.transcribing, 0.5)
        if M.timers.dot then M.timers.dot:stop(); M.timers.dot = nil end
    end
end

-----------------------------------------------------------
-- Generic hide/show based on mode
-----------------------------------------------------------

function M.show(mode)
    if mode == "mini" then
        M.showMini()
    elseif mode == "dot" then
        M.showDot()
    end
end

function M.hide(mode)
    if mode == "mini" then
        M.hideMini()
    elseif mode == "dot" then
        M.hideDot()
    end
    M.cleanupFiles()
end

function M.setTranscribing(mode)
    if mode == "mini" then
        M.setMiniTranscribing()
    elseif mode == "dot" then
        M.setDotTranscribing()
    end
end

return M
