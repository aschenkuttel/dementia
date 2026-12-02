local _, ns = ...

local HOLD_SECONDS = 6

local toast = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
toast:SetSize(320, 64)
toast:SetPoint("TOP", UIParent, "TOP", 0, -120)
toast:SetFrameStrata("HIGH")
toast:SetBackdrop({
    bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})
toast:SetBackdropColor(0, 0, 0, 0.85)
toast:Hide()

toast.Icon = toast:CreateTexture(nil, "ARTWORK")
toast.Icon:SetSize(40, 40)
toast.Icon:SetPoint("LEFT", 12, 0)

toast.Text = toast:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
toast.Text:SetPoint("LEFT", toast.Icon, "RIGHT", 10, 0)
toast.Text:SetPoint("RIGHT", -12, 0)
toast.Text:SetJustifyH("LEFT")

local anim = toast:CreateAnimationGroup()

local fadeIn = anim:CreateAnimation("Alpha")
fadeIn:SetFromAlpha(0)
fadeIn:SetToAlpha(1)
fadeIn:SetDuration(0.3)
fadeIn:SetOrder(1)

local fadeOut = anim:CreateAnimation("Alpha")
fadeOut:SetFromAlpha(1)
fadeOut:SetToAlpha(0)
fadeOut:SetDuration(0.5)
fadeOut:SetStartDelay(HOLD_SECONDS)
fadeOut:SetOrder(2)

anim:SetScript("OnFinished", function() toast:Hide() end)

toast:SetScript("OnEnter", function() anim:Pause() end)
toast:SetScript("OnLeave", function() anim:Play() end)
toast:SetScript("OnClick", function(self)
    anim:Stop()
    self:Hide()
    if self.onClick then self.onClick() end
end)

function ns.ShowToast(icon, text, onClick)
    if type(icon) == "string" and C_Texture.GetAtlasInfo(icon) then
        toast.Icon:SetAtlas(icon)
    else
        toast.Icon:SetTexture(icon)
    end
    toast.Text:SetText(text)
    toast.onClick = onClick

    anim:Stop()
    toast:Show()
    anim:Play()
end