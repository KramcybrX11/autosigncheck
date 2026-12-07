local ev = require('samp.events')

afk = {
    enabled = false
}

function main()
    repeat wait(0) until isSampAvailable()

    sampRegisterChatCommand('kafk', function()
        afk.enabled = not afk.enabled
        sampAddChatMessage(afk.enabled and 'kafk on' or 'kafk off', -1)
    end)

    while true do
        wait(0)
        afk:loop()
    end
end

function ev.onServerMessage(color, text)
    local try = text:find('Sign the check to receive your paycheck.')
    if try then
        sampSendChat('/signcheck')
    end
end

function ev.onShowDialog(id, style, title, button1, button2, text)
    if title == 'Sign check' then
        sampSendDialogResponse(id, 1, 65535, text:match('Check code: (%d+)'))
        return false
    end
end

function afk.loop(self)
    if not self.enabled then return end

    if not self.camCoords then
        self.camCoords = { 1, 1 }
    end

    if not self.lastUpdate then
        self.lastUpdate = os.clock() + 5
    else
        if self.lastUpdate <= os.clock() then
            math.randomseed(os.clock())
            self.lastUpdate = os.clock() + 5
            self.set_cam = not self.set_cam
            self.lastSet = 0

            if self.set_cam then
                self.camCoords = { math.random(-500, 500), math.random(500, -500) }
            else
                self.camCoords = { math.random(-500, 500), math.random(500, -500) }
            end
        end
    end

    local camCoords = self.camCoords

    if self.lastSet and self.lastSet < 5 then
        setCameraPositionUnfixed(camCoords[1], camCoords[2])
        self.lastSet = self.lastSet + 1
    elseif isCharInAnyCar(PLAYER_PED) then
        setCameraPositionUnfixed(camCoords[1], camCoords[2])
    end
end
