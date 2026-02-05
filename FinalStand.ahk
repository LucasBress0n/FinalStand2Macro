#MaxThreads 255
#Requires AutoHotkey v2.0
#SingleInstance Force
#Warn VarUnset, Off

^x::
{
    ExitApp()
}

; Presets ----------------------------------
global user := A_UserName
global selectedMap := "Forest"
global mapCords := [0, 0]


; Functions --------------------------------
runImageSearch(imagePath) {
    found := ImageSearch(&x, &y, 0, 0, A_ScreenWidth, A_ScreenHeight, "*" 50 " " imagePath)

if (found) {
    mapCords[1] := x
    mapCords[2] := y 
    return true
} 
else {
    return false
}
}

triggerButtonHitboxes(xCordinate, yCordinate, isHighlightable) {
    ; Check Coordinates until button is hovered over.
    unhoveredButtonColor := (PixelGetColor(xCordinate, yCordinate+1))
    while (true) {
        MouseMove(xCordinate, yCordinate)
        Sleep(100)
        MouseMove(xCordinate + 1, yCordinate + 1, 10)
        MouseMove(xCordinate - 1, yCordinate - 1, 10)
        
        if (isHighlightable) {
            hoveredButtonColor := PixelGetColor(xCordinate, yCordinate+1)
            if (hoveredButtonColor != unhoveredButtonColor) {
                break
            }
        } else {
            break
        }
    }
    Sleep(1000)
}

checkPositionInGame() {
    
}


selectMap(selectedMapParameter) {
    triggerButtonHitboxes(378, 757, false)
    
    while (true) {
        Send("{WheelDown}")
        color := PixelGetColor(1186, 757)
        if (color = "0x3F3C3A") {
            break
        }
    }
    Sleep(3000)
    
    if (selectedMapParameter != "Forest") {
        while (true) {
            if (runImageSearch(Format("{}\Maps\Map{}.png", A_ScriptDir, selectedMapParameter))) {
                break
            }
            Send("{WheelUp}")
            Sleep(2000)
        }
        triggerButtonHitboxes(mapCords[1]+2, mapCords[2]+2, true)
        MouseClick()
    } else {
        Error("Somehow Forest was selected")
    }
    
}

getRobloxWindowId() {
    RobloxId := ""
    while (true) {
        listOfWindows := WinGetList(,, "Program Manager")
        for windowInstance in listOfWindows
            {
                if (WinGetClass(windowInstance) = "WINDOWSCLIENT" && WinGetTitle(windowInstance) = "Roblox") {
                    RobloxId := windowInstance
                    break
                }
            }
        if (WinGetTitle(RobloxId) = "Roblox") {
            break
        }
    }
    return RobloxId
}

checkGameLoad() {
    while (true) {
        if (PixelGetColor(416, 530) = "0x020302") {
            break
        }
    }
}

openPrivateGame() {
    triggerButtonHitboxes(40, 684, true)
    while (true) {
        ; Hover over Private Game
        Click()
        Sleep(4000)
        openedPrivateGameColor := PixelGetColor(626, 182)
        if (openedPrivateGameColor = "0xFFFFFF" ) {
            break
        }
    }
}

fsTFS2BtnStopScript() {
    ExitApp()
}

fsTFS2BtnStartScript() {
; Launch the game directly
Run '"roblox://placeID=133815151"'
Sleep(5000)

robloxWindowId := getRobloxWindowId()
; Verify robloxWindowId is the ROBLOX window


WinActivate(robloxWindowId)
WinMaximize(robloxWindowId)

checkGameLoad()

openPrivateGame()

; Set to Career Mode~
triggerButtonHitboxes(986, 489, true)
Click()

if (selectedMap != "Forest") {
    selectMap(selectedMap)
}

; Create Private
triggerButtonHitboxes(393, 846, true)
Click()

; In Game ----
Sleep(10000)

; Hit Play
triggerButtonHitboxes(869, 1002, true)
Click()











}

setSelectedMap(name) {
    global selectedMap := name
}



; GUI
createMainGui() {
    guiObj := ""
    
    guiObj := Gui()
    ; Basic GUI Creation
        guiObj.Title := "FS: Final-Stand v1"
       
        guiObj.Add("Button", "x600 y296 w80 h23", "&Start").OnEvent('Click', (*) => fsTFS2BtnStartScript())
        guiObj.Add("Button", "x696 y296 w80 h23", "&Stop").OnEvent('Click', (*) => fsTFS2BtnStopScript())
        guiObj.OnEvent('Close', (*) => ExitApp)
        guiObj.Show("w779 h329")
    ; GUI Tabs Buttons etc.
    
    ; Important
    tabArray := [
        "Map",
        "Customization",
        "Loadout",
        "Goals"
    ]
    mapsArray := [
        "Forest",
        "Canyon",
        "Arctic",
        "Cityscape",
        "Swampland",
        "Lakeside",
        "Underground",
        "Subway",
        "Excavation"
    ]
    hotbarArray := [
        "Motion Sensor",
        "Caltrops",
        "Deployable Ammo",
        "Campfire",
        "Propane Can",
        "Floodlight",
        "Landmine",
        "Bear Trap",
        "Cannon",
        "Sandbag Barricade",
        "Gas Can",
        "Trip Mine",
        "Frost Generator",
        "Teleport Pad",
        "Barbed Wire",
        "Supply Crate",
        "Sentry Gun",
        "Combat Drone",
        "Tesla Coil",
        "Mortar",
        "Heavy Sentry",
        "MG08",
        "Punji Sticks",
        "Flame Turret",
        "Shotgun Turret",
        "Toxic Mine",
        "Overclock Remote"
    ]
    (TabCtrl := guiObj.Add("Tab", "x0 y0 w792 h290", tabArray)).OnEvent("Change", (*) => TabCtrl.Focus())
    
    
    ; Map GUI Builder
    TabCtrl.UseTab("Map") ; not needed since TabCtrl creation defaults to using first tab, but specified for readability
    guiObj.AddDropDownList("x24 y40 w120 Choose1 ", mapsArray).OnEvent('Change', (selectedMapName,*) => setSelectedMap(selectedMapName.Text))
    guiObj.AddText("x24 y16 w120 h23 +0x200 ", "Pick Map")
    guiObj.Add("Edit", "x24 y112 w104 h21", "1")
    guiObj.Add("UpDown", "x128 y112 w18 h21", "1")
    guiObj.AddText("x24 y88 w120 h23 +0x200", "Waves Until Reset")
    guiObj.Add("CheckBox", "x24 y160 w120 h23", "Until Wipe")
    guiObj.AddText("x0 y72 w197 h2 +0x10")
    guiObj.AddText("x-8 y192 w203 h2 +0x10")
    
    ; Customization GUI Builder
    TabCtrl.UseTab("Customization")
    guiObj.AddText("x0 y25 w126 +center +BackgroundTrans", "Word2")

    ; Loadout GUI Builder
    TabCtrl.UseTab("Loadout")
    ; Hotbar
    guiObj.Add("GroupBox", "x16 y40 w152 h241", "Hotbar")
    guiObj.Add("DropDownList", "x40 y88 w120", ["DropDownList", "", ""])
    guiObj.Add("DropDownList", "x40 y112 w120", ["DropDownList", "", ""])
    guiObj.Add("DropDownList", "x40 y136 w120", ["DropDownList", "", ""])
    guiObj.Add("DropDownList", "x40 y160 w120", ["DropDownList", "", ""])
    guiObj.Add("DropDownList", "x40 y184 w120", ["DropDownList", "", ""])
    guiObj.Add("DropDownList", "x40 y208 w120", ["DropDownList", "", ""])
    guiObj.Add("DropDownList", "x40 y232 w120", ["DropDownList", "", ""])
    guiObj.Add("DropDownList", "x40 y256 w120", ["DropDownList", "", ""])
    guiObj.Add("DropDownList", "x40 y64 w120", ["DropDownList", "", ""])
    guiObj.Add("Text", "x24 y64 w13 h23 +0x200", "1:")
    guiObj.Add("Text", "x24 y88 w13 h23 +0x200", "2:")
    guiObj.Add("Text", "x24 y112 w13 h23 +0x200", "3:")
    guiObj.Add("Text", "x24 y136 w13 h23 +0x200", "4:")
    guiObj.Add("Text", "x24 y160 w13 h23 +0x200", "5:")
    guiObj.Add("Text", "x24 y184 w13 h23 +0x200", "6:")
    guiObj.Add("Text", "x24 y208 w13 h23 +0x200", "7:")
    guiObj.Add("Text", "x24 y232 w13 h23 +0x200", "8:")
    guiObj.Add("Text", "x24 y256 w13 h23 +0x200", "9:")
    
    ; Perk Slots
    guiObj.Add("GroupBox", "x176 y24 w210 h255", "Perk Slots")
    guiObj.Add("Slider", "x220 y48 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y64 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y80 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y96 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y112 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y128 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y144 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y160 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y176 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y192 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y208 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Slider", "x220 y224 w160 h19 TickInterval1 ToolTip Range0-2", "50")
    guiObj.Add("Text", "x184 y48 w24 h19 +0x200 +0x400000 ca0a0a0", "1:")
    guiObj.Add("Text", "x184 y64 w24 h19 +0x200 +0x400000 ca0a0a0", "2:")
    guiObj.Add("Text", "x184 y80 w24 h19 +0x200 +0x400000 ca0a0a0", "3:")
    guiObj.Add("Text", "x184 y96 w24 h19 +0x200 +0x400000 ca0a0a0", "4:")
    guiObj.Add("Text", "x184 y112 w24 h19 +0x200 +0x400000 ce68705", "5:")
    guiObj.Add("Text", "x184 y128 w24 h19 +0x200 +0x400000 cf54df5", "6:")
    guiObj.Add("Text", "x184 y144 w24 h19 +0x200 +0x400000 cf54df5", "7:")
    guiObj.Add("Text", "x184 y160 w24 h19 +0x200 +0x400000 cBlack", "8:")
    guiObj.Add("Text", "x184 y176 w24 h19 +0x200 +0x400000 cRed", "9:")
    guiObj.Add("Text", "x184 y192 w24 h19 +0x200 +0x400000 cBlue", "10:")
    guiObj.Add("Text", "x184 y208 w24 h19 +0x200 +0x400000 cLime", "11:")
    guiObj.Add("Text", "x184 y224 w24 h19 +0x200 +0x400000 cd3d300", "12:")

    return guiObj
}

; Create an instance
createMainGui()
