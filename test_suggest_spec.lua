-- "Suggest a move": against the computer, once the human has rolled, the
-- computer's own turn search marks the rest of the human's turn, without
-- playing it. It is never offered before the roll, when the game is over,
-- against a second human, or on the computer's turn, and a move or a new
-- game drops it, even one still being worked out.
local DIR = debug.getinfo(1, "S").source:sub(2):match("(.*[/\\])") or "./"
package.path = DIR .. "?.lua;" .. package.path

describe("Backgammon suggest a move", function()
    local saved = {}
    local Screen, Board

    -- Every other module is a stub: any field is another stub, and calling
    -- one returns its last argument, so Class:extend{} returns its table
    -- and _("x") returns "x".
    local function stub()
        return setmetatable({}, {
            __index = function(t, k) local s = stub(); rawset(t, k, s); return s end,
            __call  = function(_, a, b) if b ~= nil then return b end return a end,
        })
    end
    local function stubSearcher(name)
        return function() return stub() end, name
    end

    setup(function()
        for k, v in pairs(package.loaded) do saved[k] = v end
        for k in pairs(saved) do
            if type(k) == "string" and k:sub(1, #DIR) == DIR then package.loaded[k] = nil end
        end
        for _, name in ipairs{ "device", "screen_base", "menu_helper", "i18n", "grid_widget_base",
                                "ui/uimanager" } do
            package.loaded[name] = stub()
        end
        local searchers = package.searchers or package.loaders
        searchers[#searchers + 1] = stubSearcher
        Screen = dofile(DIR .. "screen.lua")
        Board = package.loaded[DIR .. "board"]
    end)

    teardown(function()
        local searchers = package.searchers or package.loaders
        for i = #searchers, 1, -1 do
            if searchers[i] == stubSearcher then table.remove(searchers, i) end
        end
        for k in pairs(package.loaded) do
            if saved[k] == nil then package.loaded[k] = nil end
        end
        for k, v in pairs(saved) do package.loaded[k] = v end
    end)

    -- A screen against the computer, the human (White) to play `dice`
    -- (methods it does not define do nothing); deferred actions queue up in
    -- `pending` until run by hand, and cancelScheduled drops them as
    -- ScreenBase does.
    local function newScreen(dice, settings)
        settings = settings or { opponent = "ai" }
        local scr
        scr = setmetatable({
            plugin = {
                getSetting  = function(_, k, d) if settings[k] == nil then return d end return settings[k] end,
                saveSetting = function(_, k, v) settings[k] = v end,
                saveState   = function() end,
            },
            board_widget = { refresh = function() end },
            pending      = {},
            schedule     = function(self, _, fn) self.pending[#self.pending + 1] = fn end,
            cancelScheduled = function(self) self.pending = {} end,
            buildLayout  = function(self) self.board_widget = { refresh = function() end,
                                                                  suggestion = self.suggestion } end,
            updateStatus = function(self, msg)
                if not msg and self.suggestion then msg = "Suggested move highlighted" end
                self.status = msg
            end,
        }, { __index = function(_, k)
            if Screen[k] ~= nil then return Screen[k] end
            -- Plain fields the screen keeps; anything else is a method that does nothing.
            if k == "suggestion" or k == "_suggest_seq" or k == "ai_thinking" or k == "ai_plan"
                or k == "status" then return nil end
            return function() end
        end })
        local b = Board:new()
        b.turn = "white"
        if dice then
            b.dice = { dice[1], dice[2] }
            b.remaining_dice = dice[1] == dice[2] and { dice[1], dice[1], dice[1], dice[1] }
                               or { dice[1], dice[2] }
        end
        scr.board = b
        return scr
    end

    local function runPending(scr)
        local list = scr.pending
        scr.pending = {}
        for _, fn in ipairs(list) do fn() end
    end

    local function key(b)
        return b:_positionKey() .. "#" .. table.concat(b.remaining_dice, ",") .. b.turn
    end

    -- Plays the suggested steps on a copy: each must be legal in turn.
    local function replay(b, steps)
        local copy = Board:new()
        copy:load(b:serialize())
        for _, st in ipairs(steps) do
            local ok = false
            for _, m in ipairs(copy:getLegalMoves(st.die)) do
                if m.from == st.from and m.to == st.to then ok = true end
            end
            assert.is_true(ok)
            assert.is_not.equals("invalid", copy:applyMove(st.from, st.die))
        end
        return copy
    end

    it("marks a legal turn for White and does not play it", function()
        for _, dice in ipairs{ { 3, 1 }, { 6, 5 }, { 6, 6 }, { 2, 2 } } do
            local scr = newScreen(dice)
            local before = key(scr.board)
            scr:onSuggest()
            assert.equals("Thinking…", scr.status)
            assert.is_nil(scr.suggestion)
            runPending(scr)
            local sug = scr.suggestion
            assert.is_table(sug)
            -- Every die plays from the opening position.
            assert.equals(dice[1] == dice[2] and 4 or 2, #sug.steps)
            local copy = replay(scr.board, sug.steps)
            assert.equals("black", copy.turn)
            assert.equals(sug, scr.board_widget.suggestion)
            assert.equals(before, key(scr.board))
            assert.equals("Suggested move highlighted", scr.status)
        end
    end)

    it("suggests the rest of a turn already started", function()
        local scr = newScreen{ 3, 1 }
        scr.board:applyMove(8, 3)
        scr:onSuggest()
        runPending(scr)
        assert.equals(1, #scr.suggestion.steps)
        assert.equals(1, scr.suggestion.steps[1].die)
        replay(scr.board, scr.suggestion.steps)
    end)

    it("is not offered before the roll, when over, against a human, or on the computer's turn", function()
        local scr = newScreen(nil)
        assert.is_false(scr:canSuggest())
        scr:onSuggest()
        assert.equals(0, #scr.pending)

        scr = newScreen({ 3, 1 }, { opponent = "human" })
        assert.is_false(scr:canSuggest())

        scr = newScreen{ 3, 1 }
        scr.board.turn = "black"
        assert.is_false(scr:canSuggest())

        scr = newScreen{ 3, 1 }
        scr.board.status = "ended"
        assert.is_false(scr:canSuggest())
        scr:onSuggest()
        assert.equals(0, #scr.pending)
    end)

    it("is dropped by a new game, even while being worked out", function()
        local scr = newScreen{ 3, 1 }
        scr:onSuggest()
        local stale = scr.pending[1]
        scr:onNewGame()
        stale()   -- an action that ran anyway must not mark the new game
        assert.is_nil(scr.suggestion)

        scr = newScreen{ 3, 1 }
        scr:onSuggest()
        runPending(scr)
        assert.is_table(scr.suggestion)
        scr:onNewGame()
        assert.is_nil(scr.suggestion)
        assert.is_nil(scr.board_widget.suggestion)
    end)

    it("is cleared by a checker moved, and kept by a selection", function()
        local scr = newScreen{ 3, 1 }
        scr:onSuggest()
        runPending(scr)
        local st = scr.suggestion.steps[1]
        scr:onCellAction(st.from)           -- selecting is not a move
        assert.is_table(scr.suggestion)
        scr:onCellAction(st.to)
        assert.is_nil(scr.suggestion)
        assert.is_nil(scr.board_widget.suggestion)
    end)
end)
