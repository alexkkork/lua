local Search = {}

local function elementMatches(element, query)
    if query == "" then
        return true
    end
    local lowered = query:lower()
    for _, desc in ipairs(element:GetDescendants()) do
        if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
            local text = desc.Text
            if typeof(text) == "string" and text ~= "" then
                if string.find(text:lower(), lowered, 1, true) then
                    return true
                end
            end
        end
    end
    return false
end

local function filter(window, query)
    if not window or not window.Tabs then
        return
    end
    query = (query or ""):lower()
    for _, tab in pairs(window.Tabs) do
        local tabHasResults = false
        local page = tab.Page
        for _, sectionFrame in pairs(page:GetChildren()) do
            if sectionFrame:IsA("Frame") and sectionFrame.Name:find("Section") then
                local container = sectionFrame:FindFirstChild("Container")
                local sectionHasResults = false
                if container then
                    for _, elem in pairs(container:GetChildren()) do
                        if elem:IsA("GuiObject") then
                            local isVisible = elementMatches(elem, query)
                            elem.Visible = isVisible
                            if isVisible then
                                sectionHasResults = true
                            end
                        end
                    end
                end
                sectionFrame.Visible = sectionHasResults or query == ""
                if sectionFrame.Visible then
                    tabHasResults = true
                end
            end
        end

        -- If the active tab has no results, keep page visible but note tab state (optional future UI)
    end
end

function Search:Init(input, window)
    local function refresh()
        filter(window, input.Text or "")
    end
    input:GetPropertyChangedSignal("Text"):Connect(refresh)
    refresh()
end

return Search
