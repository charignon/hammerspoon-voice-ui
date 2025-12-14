-- panel-base.lua - Shared UI components for Hammerspoon panels
-- Provides consistent styling, colors, fonts, and reusable components
--
-- Usage:
--   local Panel = require("panel-base")
--   local panel = Panel.new({ width = 400, height = 600, title = "My Panel" })
--   panel:addButton({ label = "Click Me", y = 100, onClick = function() ... end })
--   panel:show()

local M = {}

-----------------------------------------------------------
-- DESIGN TOKENS - Single source of truth for all styling
-----------------------------------------------------------

M.colors = {
    -- Backgrounds
    background = {red = 0.06, green = 0.06, blue = 0.1, alpha = 0.95},
    backgroundLight = {red = 0.08, green = 0.08, blue = 0.12, alpha = 0.95},
    backgroundDark = {red = 0.04, green = 0.04, blue = 0.08, alpha = 0.98},

    -- Borders & Lines
    border = {red = 0.2, green = 0.4, blue = 0.8, alpha = 0.3},
    separator = {red = 0.2, green = 0.3, blue = 0.5, alpha = 0.5},

    -- Text
    text = {red = 1, green = 1, blue = 1, alpha = 0.95},
    textDim = {red = 0.5, green = 0.6, blue = 0.7, alpha = 0.8},
    textMuted = {red = 0.4, green = 0.5, blue = 0.6, alpha = 0.7},

    -- Accent colors
    accent = {red = 0.2, green = 0.5, blue = 0.8, alpha = 0.9},
    accentHover = {red = 0.3, green = 0.6, blue = 0.9, alpha = 1.0},
    accentPressed = {red = 0.15, green = 0.4, blue = 0.7, alpha = 1.0},

    -- Status colors
    success = {red = 0.3, green = 0.8, blue = 0.4, alpha = 0.9},
    successBright = {red = 0.3, green = 0.9, blue = 0.4, alpha = 1},
    warning = {red = 0.9, green = 0.7, blue = 0.2, alpha = 0.9},
    warningBright = {red = 1, green = 0.8, blue = 0.2, alpha = 1},
    danger = {red = 0.9, green = 0.3, blue = 0.3, alpha = 0.9},
    dangerBright = {red = 1, green = 0.4, blue = 0.4, alpha = 1},

    -- Recording states
    recording = {red = 1, green = 0.15, blue = 0.15, alpha = 1},
    transcribing = {red = 1, green = 0.7, blue = 0.1, alpha = 1},

    -- UI elements
    gaugeBg = {red = 0.1, green = 0.1, blue = 0.15, alpha = 1},
    gaugeFill = {red = 0.2, green = 0.5, blue = 0.8, alpha = 0.9},
    waveformBg = {red = 0.08, green = 0.08, blue = 0.15, alpha = 1},

    -- Button variants
    buttonNormal = {red = 0.2, green = 0.5, blue = 0.8, alpha = 0.9},
    buttonHover = {red = 0.3, green = 0.6, blue = 0.9, alpha = 1.0},
    buttonPressed = {red = 0.15, green = 0.4, blue = 0.7, alpha = 1.0},
    buttonDisabled = {red = 0.3, green = 0.3, blue = 0.4, alpha = 0.6},

    buttonRed = {red = 0.8, green = 0.2, blue = 0.2, alpha = 0.9},
    buttonRedHover = {red = 0.9, green = 0.3, blue = 0.3, alpha = 1.0},
    buttonGreen = {red = 0.2, green = 0.6, blue = 0.3, alpha = 0.9},
    buttonGreenHover = {red = 0.3, green = 0.7, blue = 0.4, alpha = 1.0},
    buttonOrange = {red = 0.9, green = 0.5, blue = 0.1, alpha = 0.9},
    buttonOrangeHover = {red = 1.0, green = 0.6, blue = 0.2, alpha = 1.0},

    -- Toggle/Switch
    toggleOff = {red = 0.25, green = 0.25, blue = 0.3, alpha = 1},
    toggleOn = {red = 0.2, green = 0.6, blue = 0.3, alpha = 1},
    toggleKnob = {red = 1, green = 1, blue = 1, alpha = 0.95},

    -- Transparent
    transparent = {red = 0, green = 0, blue = 0, alpha = 0},
}

M.fonts = {
    title = {name = "Atkinson Hyperlegible Mono", size = 24},
    main = {name = "Atkinson Hyperlegible Mono", size = 18},
    body = {name = "Atkinson Hyperlegible Mono", size = 14},
    small = {name = "Atkinson Hyperlegible Mono", size = 12},
    tiny = {name = "Atkinson Hyperlegible Mono", size = 10},
    mono = {name = "SF Mono", size = 12},
}

M.radii = {
    panel = {xRadius = 16, yRadius = 16},
    button = {xRadius = 8, yRadius = 8},
    gauge = {xRadius = 4, yRadius = 4},
    small = {xRadius = 2, yRadius = 2},
}

M.spacing = {
    panelPadding = 20,
    elementGap = 16,
    buttonPadding = 12,
}

-----------------------------------------------------------
-- UTILITY FUNCTIONS
-----------------------------------------------------------

-- Deep copy a color table
function M.copyColor(color)
    return {red = color.red, green = color.green, blue = color.blue, alpha = color.alpha}
end

-- Modify alpha of a color
function M.withAlpha(color, alpha)
    return {red = color.red, green = color.green, blue = color.blue, alpha = alpha}
end

-- Interpolate between two colors
function M.lerpColor(c1, c2, t)
    return {
        red = c1.red + (c2.red - c1.red) * t,
        green = c1.green + (c2.green - c1.green) * t,
        blue = c1.blue + (c2.blue - c1.blue) * t,
        alpha = c1.alpha + (c2.alpha - c1.alpha) * t,
    }
end

-- Get color for a progress value (green -> yellow -> red)
function M.getProgressColor(value, reverse)
    if reverse then value = 1 - value end
    if value > 0.8 then
        return M.colors.danger
    elseif value > 0.5 then
        return M.colors.warning
    else
        return M.colors.success
    end
end

-- Get color for a level value (used for waveforms, gauges)
function M.getLevelColor(level)
    if level > 0.7 then
        return {red = 0.7, green = 0.3, blue = 0.9, alpha = 0.9}  -- Purple for high amplitude
    elseif level > 0.5 then
        return {red = 0.5, green = 0.9, blue = 0.7, alpha = 0.8}
    elseif level > 0.3 then
        return {red = 0.3, green = 0.7, blue = 0.9, alpha = 0.8}
    else
        return {red = 0.2, green = 0.5, blue = 0.8, alpha = 0.6}
    end
end

-----------------------------------------------------------
-- PANEL CLASS
-----------------------------------------------------------

local Panel = {}
Panel.__index = Panel

function M.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Panel)

    self.width = opts.width or 400
    self.height = opts.height or 600
    self.title = opts.title
    self.position = opts.position or "right"  -- right, left, center
    self.canvas = nil
    self.elements = {}  -- Track elements by name
    self.buttons = {}   -- Track clickable buttons
    self.nextIndex = 1  -- Next canvas element index
    self.timers = {}    -- Track timers for cleanup
    self.visible = false
    self.onShow = opts.onShow
    self.onHide = opts.onHide

    return self
end

function Panel:_getPosition()
    local screen = hs.screen.mainScreen():fullFrame()
    local x, y

    if self.position == "right" then
        x = screen.x + screen.w - self.width
    elseif self.position == "left" then
        x = screen.x
    else  -- center
        x = screen.x + (screen.w - self.width) / 2
    end

    y = screen.y
    return x, y, screen
end

function Panel:_createCanvas()
    if self.canvas then
        self.canvas:delete()
    end

    local x, y, screen = self:_getPosition()
    local h = self.height == "full" and screen.h or self.height

    self.canvas = hs.canvas.new({x = x, y = y, w = self.width, h = h})
    self.canvas:behavior(hs.canvas.windowBehaviors.canJoinAllSpaces)
    self.canvas:level(hs.canvas.windowLevels.overlay)

    -- Background
    self.canvas[1] = {
        type = "rectangle",
        fillColor = M.colors.background,
        roundedRectRadii = M.radii.panel,
    }
    self.nextIndex = 2

    -- Border
    self.canvas[2] = {
        type = "rectangle",
        strokeColor = M.colors.border,
        strokeWidth = 1,
        fillColor = M.colors.transparent,
        roundedRectRadii = M.radii.panel,
    }
    self.nextIndex = 3

    -- Title if provided
    if self.title then
        self.canvas[3] = {
            type = "text",
            text = hs.styledtext.new(self.title, {
                font = M.fonts.title,
                color = M.colors.text,
            }),
            frame = {x = M.spacing.panelPadding, y = M.spacing.panelPadding, w = self.width - 40, h = 30},
        }
        self.nextIndex = 4
    end

    -- Enable mouse events
    self.canvas:canvasMouseEvents(true, true)
    self.canvas:clickActivating(false)

    -- Set up mouse callback
    self.canvas:mouseCallback(function(canvas, event, id, x, y)
        self:_handleMouse(event, x, y)
    end)
end

function Panel:_handleMouse(event, x, y)
    for _, btn in ipairs(self.buttons) do
        local inBounds = x >= btn.x and x <= btn.x + btn.w and y >= btn.y and y <= btn.y + btn.h

        if event == "mouseEnter" or event == "mouseMove" then
            if inBounds and not btn.disabled then
                self.canvas[btn.bgIndex].fillColor = btn.hoverColor or M.colors.buttonHover
            end
        elseif event == "mouseExit" then
            if not btn.disabled then
                self.canvas[btn.bgIndex].fillColor = btn.normalColor or M.colors.buttonNormal
            end
        elseif event == "mouseDown" then
            if inBounds and not btn.disabled then
                self.canvas[btn.bgIndex].fillColor = btn.pressedColor or M.colors.buttonPressed
            end
        elseif event == "mouseUp" then
            if inBounds and not btn.disabled and btn.onClick then
                self.canvas[btn.bgIndex].fillColor = btn.hoverColor or M.colors.buttonHover
                btn.onClick()
            elseif not btn.disabled then
                self.canvas[btn.bgIndex].fillColor = btn.normalColor or M.colors.buttonNormal
            end
        end
    end
end

-----------------------------------------------------------
-- COMPONENT METHODS
-----------------------------------------------------------

-- Add a text label
function Panel:addText(opts)
    local idx = self.nextIndex
    self.nextIndex = self.nextIndex + 1

    self.canvas[idx] = {
        type = "text",
        text = hs.styledtext.new(opts.text or "", {
            font = opts.font or M.fonts.body,
            color = opts.color or M.colors.text,
            paragraphStyle = opts.align and {alignment = opts.align} or nil,
        }),
        frame = {
            x = opts.x or M.spacing.panelPadding,
            y = opts.y or 0,
            w = opts.width or (self.width - M.spacing.panelPadding * 2),
            h = opts.height or 24,
        },
    }

    if opts.name then
        self.elements[opts.name] = idx
    end

    return idx
end

-- Update text content
function Panel:setText(nameOrIdx, text, opts)
    local idx = type(nameOrIdx) == "string" and self.elements[nameOrIdx] or nameOrIdx
    if self.canvas and self.canvas[idx] then
        opts = opts or {}
        self.canvas[idx].text = hs.styledtext.new(text, {
            font = opts.font or self.canvas[idx].text:fontAt(1),
            color = opts.color or M.colors.text,
            paragraphStyle = opts.align and {alignment = opts.align} or nil,
        })
    end
end

-- Add a button
function Panel:addButton(opts)
    local bgIdx = self.nextIndex
    local labelIdx = self.nextIndex + 1
    self.nextIndex = self.nextIndex + 2

    local x = opts.x or M.spacing.panelPadding
    local y = opts.y or 0
    local w = opts.width or (self.width - M.spacing.panelPadding * 2)
    local h = opts.height or 40

    -- Button background
    self.canvas[bgIdx] = {
        type = "rectangle",
        frame = {x = x, y = y, w = w, h = h},
        fillColor = opts.disabled and M.colors.buttonDisabled or (opts.color or M.colors.buttonNormal),
        roundedRectRadii = M.radii.button,
    }

    -- Button label
    self.canvas[labelIdx] = {
        type = "text",
        text = hs.styledtext.new(opts.label or "Button", {
            font = opts.font or M.fonts.body,
            color = opts.labelColor or M.colors.text,
            paragraphStyle = {alignment = "center"},
        }),
        frame = {x = x, y = y + (h - 20) / 2, w = w, h = 24},
    }

    -- Track button for click handling
    local btn = {
        bgIndex = bgIdx,
        labelIndex = labelIdx,
        x = x, y = y, w = w, h = h,
        onClick = opts.onClick,
        disabled = opts.disabled,
        normalColor = opts.color or M.colors.buttonNormal,
        hoverColor = opts.hoverColor or M.colors.buttonHover,
        pressedColor = opts.pressedColor or M.colors.buttonPressed,
    }
    table.insert(self.buttons, btn)

    if opts.name then
        self.elements[opts.name] = bgIdx
        self.elements[opts.name .. "_label"] = labelIdx
    end

    return bgIdx, labelIdx
end

-- Add a horizontal separator line
function Panel:addSeparator(y)
    local idx = self.nextIndex
    self.nextIndex = self.nextIndex + 1

    self.canvas[idx] = {
        type = "rectangle",
        frame = {x = M.spacing.panelPadding, y = y, w = self.width - M.spacing.panelPadding * 2, h = 1},
        fillColor = M.colors.separator,
    }

    return idx
end

-- Add a gauge/progress bar
function Panel:addGauge(opts)
    local bgIdx = self.nextIndex
    local fillIdx = self.nextIndex + 1
    local labelIdx = opts.label and (self.nextIndex + 2) or nil
    self.nextIndex = self.nextIndex + (opts.label and 3 or 2)

    local x = opts.x or M.spacing.panelPadding
    local y = opts.y or 0
    local w = opts.width or (self.width - M.spacing.panelPadding * 2)
    local h = opts.height or 8

    -- Background
    self.canvas[bgIdx] = {
        type = "rectangle",
        frame = {x = x, y = y, w = w, h = h},
        fillColor = M.colors.gaugeBg,
        roundedRectRadii = M.radii.gauge,
    }

    -- Fill
    local value = opts.value or 0
    self.canvas[fillIdx] = {
        type = "rectangle",
        frame = {x = x, y = y, w = w * value, h = h},
        fillColor = opts.color or M.colors.gaugeFill,
        roundedRectRadii = M.radii.gauge,
    }

    -- Optional label
    if opts.label then
        self.canvas[labelIdx] = {
            type = "text",
            text = hs.styledtext.new(opts.label, {
                font = M.fonts.tiny,
                color = M.colors.textDim,
            }),
            frame = {x = x, y = y - 15, w = 60, h = 15},
        }
    end

    if opts.name then
        self.elements[opts.name .. "_bg"] = bgIdx
        self.elements[opts.name .. "_fill"] = fillIdx
        if labelIdx then self.elements[opts.name .. "_label"] = labelIdx end
    end

    return bgIdx, fillIdx
end

-- Update gauge value
function Panel:setGaugeValue(name, value, color)
    local fillIdx = self.elements[name .. "_fill"]
    local bgIdx = self.elements[name .. "_bg"]
    if self.canvas and fillIdx and bgIdx then
        local bgFrame = self.canvas[bgIdx].frame
        self.canvas[fillIdx].frame = {x = bgFrame.x, y = bgFrame.y, w = bgFrame.w * value, h = bgFrame.h}
        if color then
            self.canvas[fillIdx].fillColor = color
        end
    end
end

-- Add a toggle switch
function Panel:addToggle(opts)
    local bgIdx = self.nextIndex
    local knobIdx = self.nextIndex + 1
    local labelIdx = self.nextIndex + 2
    self.nextIndex = self.nextIndex + 3

    local x = opts.x or (self.width - M.spacing.panelPadding - 50)
    local y = opts.y or 0
    local w = 50
    local h = 26
    local isOn = opts.value or false

    -- Track background
    self.canvas[bgIdx] = {
        type = "rectangle",
        frame = {x = x, y = y, w = w, h = h},
        fillColor = isOn and M.colors.toggleOn or M.colors.toggleOff,
        roundedRectRadii = {xRadius = h/2, yRadius = h/2},
    }

    -- Knob
    local knobX = isOn and (x + w - h + 3) or (x + 3)
    self.canvas[knobIdx] = {
        type = "circle",
        center = {x = knobX + (h-6)/2, y = y + h/2},
        radius = (h - 6) / 2,
        fillColor = M.colors.toggleKnob,
    }

    -- Label
    self.canvas[labelIdx] = {
        type = "text",
        text = hs.styledtext.new(opts.label or "", {
            font = M.fonts.body,
            color = M.colors.text,
        }),
        frame = {x = M.spacing.panelPadding, y = y + 3, w = x - M.spacing.panelPadding - 10, h = 24},
    }

    -- Track as button for click handling
    local toggle = {
        bgIndex = bgIdx,
        knobIndex = knobIdx,
        x = x, y = y, w = w, h = h,
        isOn = isOn,
        onClick = function()
            self:_toggleSwitch(opts.name, opts.onChange)
        end,
        normalColor = isOn and M.colors.toggleOn or M.colors.toggleOff,
        hoverColor = isOn and M.colors.toggleOn or M.colors.toggleOff,
        pressedColor = isOn and M.colors.toggleOn or M.colors.toggleOff,
    }
    table.insert(self.buttons, toggle)

    if opts.name then
        self.elements[opts.name .. "_bg"] = bgIdx
        self.elements[opts.name .. "_knob"] = knobIdx
        self.elements[opts.name .. "_label"] = labelIdx
        self.elements[opts.name .. "_state"] = isOn
    end

    return bgIdx
end

function Panel:_toggleSwitch(name, onChange)
    local bgIdx = self.elements[name .. "_bg"]
    local knobIdx = self.elements[name .. "_knob"]
    local isOn = not self.elements[name .. "_state"]
    self.elements[name .. "_state"] = isOn

    if self.canvas then
        -- Update background color
        self.canvas[bgIdx].fillColor = isOn and M.colors.toggleOn or M.colors.toggleOff

        -- Update knob position
        local frame = self.canvas[bgIdx].frame
        local h = frame.h
        local knobX = isOn and (frame.x + frame.w - h + 3) or (frame.x + 3)
        self.canvas[knobIdx].center = {x = knobX + (h-6)/2, y = frame.y + h/2}

        -- Update button tracking
        for _, btn in ipairs(self.buttons) do
            if btn.bgIndex == bgIdx then
                btn.isOn = isOn
                btn.normalColor = isOn and M.colors.toggleOn or M.colors.toggleOff
                break
            end
        end
    end

    if onChange then
        onChange(isOn)
    end
end

-- Add a recording dot (pulsating)
function Panel:addRecordingDot(opts)
    local idx = self.nextIndex
    self.nextIndex = self.nextIndex + 1

    self.canvas[idx] = {
        type = "circle",
        center = {x = opts.x or 28, y = opts.y or 28},
        radius = opts.radius or 10,
        fillColor = M.colors.recording,
        strokeColor = M.withAlpha(M.colors.recording, 0.5),
        strokeWidth = 3,
    }

    if opts.name then
        self.elements[opts.name] = idx
    end

    -- Start pulse animation if requested
    if opts.pulse then
        self:startPulse(idx)
    end

    return idx
end

function Panel:startPulse(idx)
    local alpha = 1.0
    local dir = -1
    local timer = hs.timer.doEvery(0.04, function()
        if not self.canvas then return end
        alpha = alpha + (dir * 0.03)
        if alpha <= 0.3 then dir = 1 elseif alpha >= 1.0 then dir = -1 end
        self.canvas[idx].fillColor = M.withAlpha(M.colors.recording, alpha)
        self.canvas[idx].strokeColor = M.withAlpha(M.colors.recording, alpha * 0.5)
    end)
    table.insert(self.timers, timer)
end

-- Add a settings gear icon
function Panel:addSettingsGear(opts)
    local idx = self.nextIndex
    self.nextIndex = self.nextIndex + 1

    local x = opts.x or (self.width - 35)
    local y = opts.y or 18

    self.canvas[idx] = {
        type = "text",
        text = hs.styledtext.new("⚙", {
            font = {name = ".AppleSystemUIFont", size = opts.size or 18},
            color = opts.color or M.colors.textDim,
        }),
        frame = {x = x, y = y, w = 25, h = 25},
    }

    -- Make it clickable
    if opts.onClick then
        local btn = {
            bgIndex = idx,
            x = x, y = y, w = 30, h = 30,
            onClick = opts.onClick,
            normalColor = M.colors.transparent,
            hoverColor = M.colors.transparent,
            pressedColor = M.colors.transparent,
        }
        table.insert(self.buttons, btn)
    end

    if opts.name then
        self.elements[opts.name] = idx
    end

    return idx
end

-- Add raw canvas element (for custom stuff)
function Panel:addRaw(element)
    local idx = self.nextIndex
    self.nextIndex = self.nextIndex + 1
    self.canvas[idx] = element
    return idx
end

-----------------------------------------------------------
-- LIFECYCLE METHODS
-----------------------------------------------------------

function Panel:show()
    if self.visible then return end

    self:_createCanvas()
    self.canvas:show()
    self.visible = true

    if self.onShow then
        self.onShow(self)
    end
end

function Panel:hide()
    if not self.visible then return end

    -- Stop all timers
    for _, timer in ipairs(self.timers) do
        timer:stop()
    end
    self.timers = {}

    if self.canvas then
        self.canvas:delete()
        self.canvas = nil
    end

    self.visible = false
    self.buttons = {}
    self.elements = {}
    self.nextIndex = 1

    if self.onHide then
        self.onHide(self)
    end
end

function Panel:toggle()
    if self.visible then
        self:hide()
    else
        self:show()
    end
end

function Panel:isVisible()
    return self.visible
end

-- Get element by name
function Panel:getElement(name)
    return self.elements[name]
end

-- Get canvas (for direct manipulation)
function Panel:getCanvas()
    return self.canvas
end

-----------------------------------------------------------
-- EXPORT
-----------------------------------------------------------

M.Panel = Panel
M.new = M.new

return M
