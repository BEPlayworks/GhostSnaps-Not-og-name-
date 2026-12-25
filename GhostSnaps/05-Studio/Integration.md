# From the trial to an approved copy

**The trial is self-contained.** Install one copy only. In a fresh, unpublished Baseplate, open Explorer, expand StarterPlayer, right-click StarterPlayerScripts and use Insert from File if available. Select FirstPhoto.rbxmx. The equivalent paste route is to insert a LocalScript there, replace its contents with FirstPhoto.client.lua and select Play. Use Play as a player. Run mode alone cannot run this client trial.

Check the first frame on phone and desktop. Click Boo, press the camera icon, Enter or R2. After the result choose Next for Cowboy Spirit and the event King, or Retry to reset the timer. Output records the first shot and reports a ten-second timeout. Try Motion for the reduced mode, then Retry. A person who already saw the demo can verify layout or speed but no longer qualifies for a blind test.

The trial draws its own 3D scene in a ViewportFrame and uses no custom asset IDs. It tests a fixed opening composition. Ordinary movement, aiming in a live world, a shop, real inventory, networking and rewards are outside this isolated script. Remove the single LocalScript to remove the trial. Never leave this trial covering a real game HUD.

## Existing architecture

The saved V2 server builds ReplicatedStorage.GhostSnaps, its catalog, attributes and five remotes. Snap submits a target key. Tell returns hit, caught, jackpot and other outcomes. Ready, Buy and Action already have responsibilities. Preserve them. The capture renderer should listen to the current caught branch exactly once. Do not create a second connection. The current shop is sequential. Sending Camera buys the next level, regardless of which card was pressed. Only expose a working buy control for the next available level. The event king's jackpot is distinct from standard catches.

A gift mismatch needs review. The old client promises a Golden Boo. The server calls giveGhost with variant 2 and rarity Common, picking the highest unlocked matching zone. The study therefore uses Golden Common. The current save and aim concerns remain open. Do not enable live data access to test these files.

## Optional adapter for the saved client structure

Only after authorization in a separate copy, compare current sources first. Install Develop.lua as a ModuleScript named Develop directly under ReplicatedStorage. Do not also install FirstPhoto. For static art, place approved ImageLabels named G01 through G24 in ReplicatedStorage/GSPrints with their actual approved Image values. Skip this folder until upload is authorized. A missing thumbnail uses the existing ghostPicture builder. Verify Catalog.Id and GhostName before mapping. G01 is the first catalog entry only in the supplied snapshot.

In the client, insert the following in scope after quickButtons, catalog, ghostPicture and showPhoto are defined, before the existing Tell handler. Keep the old function available for rollback. Use an isolated safe-area layer so Skip stays clear of core buttons.

```lua
local useFilmLab = true
local reel
if useFilmLab then
    local library = ReplicatedStorage:FindFirstChild("GSPrints")
    local module = ReplicatedStorage:FindFirstChild("Develop")
    if module and module:IsA("ModuleScript") then
        local keys = {}
        for _, entry in ipairs(catalog:GetChildren()) do
            local id = entry:GetAttribute("Id")
            local name = entry:GetAttribute("GhostName")
            if type(id) == "number" and type(name) == "string" then
                keys[name] = string.format("G%02d", id)
            end
        end
        local function portrait(parent, info)
            local key = keys[info.name]
            local template = library and key and library:FindFirstChild(key)
            if template and template:IsA("ImageLabel") and template.Image ~= "" then
                local p = Instance.new("ImageLabel")
                p.ScaleType = Enum.ScaleType.Fit
                p.Image = template.Image
                p.Parent = parent
                return p
            end
            return ghostPicture(parent, {
                name = info.name, color = info.color, hat = info.hat, variant = info.variant
            }, { BackgroundTransparency = 1 })
        end
        local ok, lib = pcall(require, module)
        if ok then
            local layer = Instance.new("ScreenGui")
            layer.Name = "GhostSnapsPrints"
            layer.DisplayOrder = gui.DisplayOrder + 1
            layer.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
            layer.ResetOnSpawn = false
            layer.ZIndexBehavior = Enum.ZIndexBehavior.Global
            layer.Parent = playerGui
            gui.Destroying:Connect(function() layer:Destroy() end)
            reel = lib.new(layer, portrait, quickButtons.Album.button)
        else
            warn("Develop did not load", lib)
        end
    end
end
```

Inside the existing kind == "caught" branch replace only the old task.spawn(showPhoto, info) statement with this conditional.

```lua
if reel then
    reel:Push(info)
else
    task.spawn(showPhoto, info)
end
```

This optional presentation prototype replaces the former photo card and its local effects, including its combo toast. Restore desired feedback separately after review. A rapid series preserves the newest pending visual. Server state and earnings remain independent. For a production history, retain an accessible list of confirmed results even if their animations were skipped. A base PNG uses the finish badge for variants. Add distinct approved finish art or a material overlay if desired. Existing aim, flash and shake effects elsewhere still need a reduced-motion pass.

## Model integration

The active visual code in the snapshot animates info.root.CFrame. A model made from independent anchored meshes will not follow one moved root. Use Model:PivotTo for the whole model and apply hand offsets from recorded relative poses after that, or properly attach rigid parts to one driven root. Pin the eyes to the same transform as the face. Use the same definition in ghostPicture, buildGhost and pen rendering. Avoid a per-ghost RenderStepped connection.

The server cleanup scans top-level Workspace entries and destroys unrecognized objects during Play. A source model placed there can vanish. Keep templates in ReplicatedStorage and preserve the client-created visual hierarchy. No prebuilt meshes should change which ghost is hit. Review model orientation in the live movement loop and check the album's front camera independently.

Roll back by setting useFilmLab to false, restarting the test and verifying the original showPhoto call. Remove only your own adapter and assets after confirming the fallback. Do not rewrite the server or DataStore for this integration.
