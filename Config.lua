local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local SaveManager = {}

SaveManager.Folder = "ICSW/Default"
SaveManager.Ignore = {}
SaveManager.Lang = "en"

SaveManager.AutoSaveDefault = true
SaveManager.AutoSaveInterval = 1
SaveManager.ConfirmOverwrite = false

SaveManager._cache = {}
SaveManager._lastRefresh = 0
SaveManager._ready = false
SaveManager._loading = false
SaveManager._lastSig = nil
SaveManager._lastSavedAt = nil
SaveManager._startupLabel = nil
SaveManager.Selected = nil

SaveManager.Strings = {
	en = {
		sec_auto = "Auto Save",
		sec_configs = "Configs",
		sec_share = "Share",
		sec_look = "Look",

		status_title = "Status",
		k_autosave = "Auto Save",
		k_last = "Last save",
		k_startup = "Startup",
		k_selected = "Selected",
		v_on = "ON",
		v_off = "OFF",
		v_none = "none",
		v_options = "opts",
		v_waiting = "waiting",
		v_records_only = "Auto Save just records",
		v_latest_autosave = "last Auto Save",

		auto_title = "Auto Save",
		auto_desc = "Remembers every setting, restores next run",

		list_title = "Configs",
		list_desc = "Pick one to load, update or delete",
		name_title = "Name",
		name_desc = "Empty = update the picked one, or make a new one if none picked",
		name_placeholder = "Name...",

		btn_save = "Save",
		btn_load = "Load",
		btn_delete = "Delete",
		div_startup = "Startup",
		btn_use_startup = "Set startup",
		btn_clear_startup = "Clear",

		share_code_title = "Code",
		share_code_desc = "Paste a code, then Import",
		share_code_placeholder = "Paste code...",
		btn_copy = "Copy mine",
		btn_import = "Import",

		look_theme = "Theme",
		look_theme_desc = "UI color",
		look_minimize = "Hide key",
		look_minimize_desc = "Show / hide the UI",

		n_config = "Config",
		n_error = "Error",
		n_saved_new = "Saved %s",
		n_overwritten = "Updated %s",
		n_loaded = "Loaded %s",
		n_deleted = "Deleted %s",
		n_pick = "Pick a config first",
		n_default_name = "Cant use the name Default",
		n_name_reserved = "That name is reserved",
		n_default_save = "Cant update Default",
		n_default_delete = "Cant delete Default",
		n_default_startup = "Default cant be the startup",
		n_save_failed = "Couldnt write the file",
		n_autosave_on = "Auto Save on",
		n_autosave_off = "Auto Save off",
		n_startup_set = "Startup: %s",
		n_startup_cleared = "Startup cleared",
		n_startup_set_auto = "Startup: %s. Loads before Auto Save next run, Auto Save just keeps recording.",
		n_autosave_on_startup = "Auto Save on. Startup \"%s\" loads first next run, Auto Save just records.",
		n_copied = "Code copied",
		n_copy_failed = "No clipboard here",
		n_imported = "Imported %d opts",
		n_imported_partial = "Imported %d of %d (%d not in this script)",
		n_import_empty = "Paste a code first",
		n_import_bad = "Not a valid code",
		n_import_truncated = "Code looks cut off",
		n_import_nomatch = "Nothing in it fits this script",
		n_mismatch = "Config is from another game",

		d_delete_title = "Delete",
		d_delete_body = "\"%s\" will be removed for good.",
		d_overwrite_title = "Update",
		d_overwrite_body = "\"%s\" already exists. Replace its settings?",
		d_yes = "Yes",
		d_cancel = "Cancel",
	},

	th = {
		sec_auto = "Auto Save",
		sec_configs = "Config",
		sec_share = "แชร์",
		sec_look = "หน้าตา",

		status_title = "สถานะ",
		k_autosave = "Auto Save",
		k_last = "เซฟล่าสุด",
		k_startup = "Startup",
		k_selected = "ที่เลือก",
		v_on = "เปิด",
		v_off = "ปิด",
		v_none = "ไม่มี",
		v_options = "ค่า",
		v_waiting = "รอ",
		v_records_only = "Auto Save แค่เซฟต่อ",
		v_latest_autosave = "Auto Save ล่าสุด",

		auto_title = "Auto Save",
		auto_desc = "จำค่าทุกอย่าง รอบหน้าโหลดคืนให้",

		list_title = "Config",
		list_desc = "เลือกเพื่อโหลด / อัปเดต / ลบ",
		name_title = "ชื่อ",
		name_desc = "เว้นว่าง = อัปเดตอันที่เลือก · ถ้ายังไม่ได้เลือก = สร้างใหม่ให้",
		name_placeholder = "ชื่อ...",

		btn_save = "บันทึก",
		btn_load = "โหลด",
		btn_delete = "ลบ",
		div_startup = "Startup",
		btn_use_startup = "ตั้ง startup",
		btn_clear_startup = "ล้าง",

		share_code_title = "โค้ด",
		share_code_desc = "วางโค้ดแล้วกดนำเข้า",
		share_code_placeholder = "วางโค้ด...",
		btn_copy = "คัดลอก",
		btn_import = "นำเข้า",

		look_theme = "ธีม",
		look_theme_desc = "สี UI",
		look_minimize = "ปุ่มซ่อน",
		look_minimize_desc = "ซ่อน / โชว์ UI",

		n_config = "Config",
		n_error = "ผิดพลาด",
		n_saved_new = "เซฟแล้ว: %s",
		n_overwritten = "อัปเดตแล้ว: %s",
		n_loaded = "โหลดแล้ว: %s",
		n_deleted = "ลบแล้ว: %s",
		n_pick = "เลือก config ก่อน",
		n_default_name = "ใช้ชื่อ Default ไม่ได้",
		n_name_reserved = "ชื่อนี้ถูกสงวนไว้",
		n_default_save = "อัปเดต Default ไม่ได้",
		n_default_delete = "ลบ Default ไม่ได้",
		n_default_startup = "ตั้ง Default เป็น startup ไม่ได้",
		n_save_failed = "เซฟไฟล์ไม่ได้",
		n_autosave_on = "เปิด Auto Save",
		n_autosave_off = "ปิด Auto Save",
		n_startup_set = "Startup: %s",
		n_startup_cleared = "ล้าง startup แล้ว",
		n_startup_set_auto = "Startup: %s รอบหน้าโหลดตัวนี้ก่อน Auto Save แค่เซฟต่อ",
		n_autosave_on_startup = "เปิด Auto Save · รอบหน้าโหลด startup \"%s\" ก่อน Auto Save แค่เซฟต่อ",
		n_copied = "คัดลอกโค้ดแล้ว",
		n_copy_failed = "ใช้คลิปบอร์ดไม่ได้",
		n_imported = "นำเข้า %d ค่า",
		n_imported_partial = "นำเข้า %d จาก %d (ข้าม %d)",
		n_import_empty = "วางโค้ดก่อน",
		n_import_bad = "โค้ดไม่ถูกต้อง",
		n_import_truncated = "โค้ดไม่ครบ ลองวางใหม่",
		n_import_nomatch = "ไม่มีค่าไหนตรงกับสคริปต์นี้",
		n_mismatch = "config จากเกมอื่น",

		d_delete_title = "ลบ",
		d_delete_body = "\"%s\" จะหายไปถาวร",
		d_overwrite_title = "อัปเดต",
		d_overwrite_body = "มี \"%s\" อยู่แล้ว แทนที่ค่าเดิมไหม?",
		d_yes = "ใช่",
		d_cancel = "ยกเลิก",
	},
}

function SaveManager:SetLanguage(lang)
	if self.Strings[lang] then
		self.Lang = lang
	end
end

function SaveManager:T(key, ...)
	local pack = self.Strings[self.Lang] or self.Strings.en
	local text = pack[key] or self.Strings.en[key] or key

	if select("#", ...) > 0 then
		local ok, out = pcall(string.format, text, ...)
		return ok and out or text
	end

	return text
end

local function KeyName(value)
	if typeof(value) == "EnumItem" then
		return value.Name
	end
	return value
end

SaveManager.Parser = {
	Toggle = {
		Save = function(idx, object)
			local keybindValue = nil
			local keybindMode = nil
			if object.Keybind then
				keybindValue = KeyName(object.Keybind.Value or object.Keybind.Default)
				keybindMode = object.Keybind.Mode or "Toggle"
			end
			return { type = "Toggle", idx = idx, value = object.Value, key = keybindValue, mode = keybindMode }
		end,
		Load = function(idx, data)
			if SaveManager.Library.Options[idx] then
				SaveManager.Library.Options[idx]:SetValue(data.value)
				if data.key and SaveManager.Library.Options[idx].Keybind then
					SaveManager.Library.Options[idx].Keybind:SetValue(data.key, data.mode or "Toggle")
				end
			end
		end,
	},

	Slider = {
		Save = function(idx, object)
			return { type = "Slider", idx = idx, value = tostring(object.Value) }
		end,
		Load = function(idx, data)
			if SaveManager.Library.Options[idx] then
				SaveManager.Library.Options[idx]:SetValue(tonumber(data.value) or data.value)
			end
		end,
	},

	Dropdown = {
		Save = function(idx, object)
			return { type = "Dropdown", idx = idx, value = object.Value, multi = object.Multi }
		end,
		Load = function(idx, data)
			if SaveManager.Library.Options[idx] then
				SaveManager.Library.Options[idx]:SetValue(data.value)
			end
		end,
	},

	Colorpicker = {
		Save = function(idx, object)
			return {
				type = "Colorpicker",
				idx = idx,
				value = object.Value:ToHex(),
				transparency = object.Transparency,
			}
		end,
		Load = function(idx, data)
			if SaveManager.Library.Options[idx] then
				if data.value and data.transparency ~= nil then
					pcall(function()
						SaveManager.Library.Options[idx]:SetValueRGB(Color3.fromHex(data.value), data.transparency)
					end)
				end
			end
		end,
	},

	Keybind = {
		Save = function(idx, object)
			return { type = "Keybind", idx = idx, mode = object.Mode, key = KeyName(object.Value) }
		end,
		Load = function(idx, data)
			if SaveManager.Library.Options[idx] then
				SaveManager.Library.Options[idx]:SetValue(data.key, data.mode)
			end
		end,
	},

	Input = {
		Save = function(idx, object)
			return { type = "Input", idx = idx, text = object.Value }
		end,
		Load = function(idx, data)
			if SaveManager.Library.Options[idx] and type(data.text) == "string" then
				SaveManager.Library.Options[idx]:SetValue(data.text)
			end
		end,
	},
}

function SaveManager:SetLibrary(library)
	self.Library = library

	if library and library.OnUnload and not self._unloadHooked then
		self._unloadHooked = true

		library.OnUnload:Connect(function()
			self:SaveNow()
		end)

		pcall(function()
			Players.LocalPlayer.OnTeleport:Connect(function()
				self:SaveNow()
			end)
		end)
	end
end

function SaveManager:IgnoreThemeSettings()
	self:SetIgnoreIndexes({ "InterfaceTheme", "InterfaceAcrylic", "InterfaceTransparency", "MinimizeKeyBind" })
end

function SaveManager:SetIgnoreIndexes(list)
	for _, key in pairs(list) do
		self.Ignore[key] = true
	end
end

function SaveManager:IsIgnored(idx)
	if self.Ignore[idx] then
		return true
	end

	if idx == "InterfaceTheme" or idx == "InterfaceAcrylic" or idx == "InterfaceTransparency" or idx == "MinimizeKeyBind" then
		return true
	end

	return type(idx) == "string" and string.sub(idx, 1, 12) == "SaveManager_"
end

function SaveManager:SetFolder(folder)
	self.Folder = folder
	self.FoldersCreated = false
	self:BuildFolderTree()
end

SaveManager.FoldersCreated = false
function SaveManager:BuildFolderTree()
	if self.FoldersCreated then
		return
	end

	local success = pcall(function()
		local paths = {
			self.Folder,
			self.Folder .. "/settings",
			self.Folder .. "/autoload",
		}

		for _, p in pairs(paths) do
			if not isfolder(p) then
				makefolder(p)
			end
		end
	end)

	if success then
		self.FoldersCreated = true
	end
end

function SaveManager:SettingsPath(realName)
	return self.Folder .. "/settings/" .. realName .. ".json"
end

function SaveManager:ResolveName(name)
	if name == "Default" then
		return "Default_" .. tostring(game.PlaceId)
	end
	return name
end

function SaveManager:GetAutoSaveName()
	return "autosave"
end

function SaveManager:_ReadAutoSave()
	local data = self:_ReadJson(self:GetAutoSavePath())
	if data then
		return data
	end

	return self:_ReadJson(self:SettingsPath("autosave_" .. tostring(game.PlaceId)))
end

function SaveManager:GetAutoSavePath()
	return self:SettingsPath(self:GetAutoSaveName())
end

function SaveManager:SanitizeName(name)
	name = tostring(name or "")
	name = string.gsub(name, '[\\/:%*%?"<>|%c]', "_")
	name = string.match(name, "^%s*(.-)%s*$") or ""

	local length = utf8.len(name)
	if length and length > 40 then
		local cut = utf8.offset(name, 41)
		if cut then
			name = string.sub(name, 1, cut - 1)
		end
	end

	return name
end

function SaveManager:IsReservedName(name)
	local lower = string.lower(name)
	return lower == "default"
		or lower == string.lower("Default_" .. tostring(game.PlaceId))
		or lower == "autosave"
		or string.sub(lower, 1, 9) == "autosave_"
end

function SaveManager:_ReadJson(path)
	local ok, exists = pcall(isfile, path)
	if not ok or not exists then
		return nil
	end

	local readOk, content = pcall(readfile, path)
	if not readOk or type(content) ~= "string" or #content == 0 then
		return nil
	end

	local decodeOk, decoded = pcall(HttpService.JSONDecode, HttpService, content)
	if decodeOk and type(decoded) == "table" then
		return decoded
	end

	return nil
end

function SaveManager:_WriteJson(path, data)
	self:BuildFolderTree()

	local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)
	if not ok then
		return false, "Encoding Failed"
	end

	local writeOk = pcall(writefile, path, encoded)
	if writeOk then
		self._lastRefresh = 0
	end

	return writeOk
end

function SaveManager:Capture()
	local data = {
		objects = {},
		PlaceId = game.PlaceId,
		SavedAt = os.time(),
	}

	local options = self.Library.Options

	for idx, option in pairs(options) do
		if not self:IsIgnored(idx) then
			local parser = self.Parser[option.Type]
			if parser then
				local success, result = pcall(parser.Save, idx, option)
				if success and result then
					data.objects[idx] = result
				end
			end
		end
	end

	if options.InterfaceTheme then
		data.Theme = options.InterfaceTheme.Value
	end
	if options.MinimizeKeyBind then
		data.MinimizeKey = KeyName(options.MinimizeKeyBind.Value)
	end

	return data
end

function SaveManager:_Signature(data)
	local keys = {}
	for idx in pairs(data.objects) do
		keys[#keys + 1] = tostring(idx)
	end
	table.sort(keys)

	local parts = {}
	for _, key in ipairs(keys) do
		local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data.objects[key])
		parts[#parts + 1] = key .. "=" .. (ok and encoded or "?")
	end

	parts[#parts + 1] = "T=" .. tostring(data.Theme)
	parts[#parts + 1] = "M=" .. tostring(data.MinimizeKey)

	return table.concat(parts, "\n")
end

function SaveManager:_Apply(decoded)
	local parser = self.Parser
	local applied = 0

	self._loading = true

	if decoded.objects and type(decoded.objects) == "table" then

		for _, option in pairs(decoded.objects) do
			if option and option.type and option.type ~= "Toggle" and parser[option.type] then
				if pcall(parser[option.type].Load, option.idx, option) then
					applied += 1
				end
			end
		end

		for _, option in pairs(decoded.objects) do
			if option and option.type == "Toggle" and parser[option.type] then
				if pcall(parser[option.type].Load, option.idx, option) then
					applied += 1
				end
			end
		end
	end

	local options = self.Library.Options

	if decoded.Theme == "Darker" then
		decoded.Theme = "Sakura"
	end

	if decoded.Theme and options.InterfaceTheme then
		pcall(function()
			options.InterfaceTheme:SetValue(decoded.Theme)
		end)
	end
	if decoded.MinimizeKey and options.MinimizeKeyBind then
		pcall(function()
			options.MinimizeKeyBind:SetValue(decoded.MinimizeKey)
		end)
	end
	self._loading = false
	self._lastSig = nil

	return applied
end

function SaveManager:ValidateImport(raw)
	raw = tostring(raw or "")
	raw = string.match(raw, "^%s*(.-)%s*$") or ""
	raw = string.gsub(raw, "^ICSW%-CFG:", "")
	raw = string.match(raw, "^%s*(.-)%s*$") or ""

	if raw == "" then
		return nil, "empty"
	end

	local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
	if not ok or type(decoded) ~= "table" then
		return nil, "truncated"
	end

	if type(decoded.objects) ~= "table" then
		return nil, "bad"
	end

	local options = self.Library.Options
	local total, valid, matched = 0, 0, 0
	local filtered = {}

	for key, object in pairs(decoded.objects) do
		total += 1

		if type(object) == "table" and type(object.type) == "string" and object.idx ~= nil and self.Parser[object.type] then
			valid += 1

			local option = options[object.idx]
			if option and option.Type == object.type and not self:IsIgnored(object.idx) then
				matched += 1
				filtered[key] = object
			end
		end
	end

	if total == 0 or valid == 0 then
		return nil, "bad"
	end

	if matched == 0 then
		return nil, "nomatch"
	end

	decoded.objects = filtered

	return decoded, nil, { total = total, valid = valid, matched = matched }
end

function SaveManager:Exists(name)
	local ok, exists = pcall(isfile, self:SettingsPath(self:ResolveName(name)))
	return ok and exists or false
end

function SaveManager:Save(name)
	if not name or name == "" then
		return false, "No Config Name"
	end

	if name == "Default" then
		return false, "Cannot save as Default"
	end

	local data = self:Capture()
	local ok, err = self:_WriteJson(self:SettingsPath(self:ResolveName(name)), data)

	return ok, err
end

function SaveManager:Load(name)
	if not name or name == "" then
		return false, "No Config Selected"
	end

	local decoded = self:_ReadJson(self:SettingsPath(self:ResolveName(name)))
	if not decoded then
		return false, "Config Not Found"
	end

	if decoded.PlaceId and decoded.PlaceId ~= game.PlaceId then
		if self.Library then
			self:_Notify("Error", self:T("n_config"), self:T("n_mismatch"))
		end
		return false, "PlaceId Mismatch"
	end

	self:_Apply(decoded)

	return true
end

function SaveManager:Delete(name)
	if not name or name == "" then
		return false, "No Config Selected"
	end

	if name == "Default" then
		return false, "Cannot Delete Default"
	end

	local fullPath = self:SettingsPath(self:ResolveName(name))

	if isfile(fullPath) then
		local success = pcall(delfile, fullPath)
		if success then
			self._lastRefresh = 0
		end
		return success
	end

	return true
end

function SaveManager:GetInfo(name)
	local decoded = self:_ReadJson(self:SettingsPath(self:ResolveName(name)))
	if not decoded then
		return nil
	end

	local count = 0
	if type(decoded.objects) == "table" then
		for _ in pairs(decoded.objects) do
			count += 1
		end
	end

	return {
		Count = count,
		SavedAt = decoded.SavedAt or decoded.CreatedAt,
	}
end

function SaveManager:SuggestName()
	local index = 1
	while self:Exists("Config " .. index) do
		index += 1
	end
	return "Config " .. index
end

function SaveManager:RefreshConfigList(force)
	if not force and tick() - self._lastRefresh < 3 and #self._cache > 0 then
		return self._cache
	end

	if not self.FoldersCreated then
		self:BuildFolderTree()
	end

	local success, list = pcall(listfiles, self.Folder .. "/settings")
	if not success then
		self._cache = {}
		return {}
	end

	local out = {}
	local hasDefault = false
	local currentDefaultName = "Default_" .. tostring(game.PlaceId)
	local maxFiles = 150

	for i, file in pairs(list) do
		if i > maxFiles then
			break
		end

		local name = file:match("settings/([^/]+)%.json$") or file:match("settings\\([^\\]+)%.json$")
		if name and name ~= "autosave" and string.sub(name, 1, 9) ~= "autosave_" then
			if name == currentDefaultName then
				hasDefault = true
			else
				local decoded = self:_ReadJson(file)
				if decoded and (not decoded.PlaceId or decoded.PlaceId == game.PlaceId) then
					table.insert(out, name)
				end
			end
		end
	end

	table.sort(out, function(a, b)
		return string.lower(a) < string.lower(b)
	end)

	if hasDefault then
		table.insert(out, 1, "Default")
	end

	self._cache = out
	self._lastRefresh = tick()
	return out
end

function SaveManager:GetAutoloadPath()
	return self.Folder .. "/autoload/" .. tostring(game.PlaceId) .. ".txt"
end

function SaveManager:GetCurrentAutoloadName()
	local path = self:GetAutoloadPath()
	if isfile(path) then
		local success, content = pcall(readfile, path)
		if success and content then
			local name = content:gsub("^%s*(.-)%s*$", "%1")
			if name ~= "" then
				return name
			end
		end
	end
	return "None"
end

function SaveManager:SetAutoload(name)
	if not name or name == "" then
		return false
	end
	self:BuildFolderTree()
	local success = pcall(writefile, self:GetAutoloadPath(), name)
	return success
end

function SaveManager:ClearAutoload()
	local path = self:GetAutoloadPath()
	if isfile(path) then
		pcall(delfile, path)
	end
end

function SaveManager:_InitAutoSaveState()
	if self._autoStateRead then
		return
	end
	self._autoStateRead = true

	local saved = self:_ReadAutoSave()
	if saved then
		self.AutoSaveEnabled = saved.AutoSave ~= false
	else
		self.AutoSaveEnabled = self.AutoSaveDefault
	end
end

function SaveManager:IsAutoSaveEnabled()
	self:_InitAutoSaveState()
	return self.AutoSaveEnabled
end

function SaveManager:_WriteAutoSave(data)
	data.AutoSave = self.AutoSaveEnabled
	local ok = self:_WriteJson(self:GetAutoSavePath(), data)

	if ok then
		self._lastSavedAt = os.time()

		local legacy = self:SettingsPath("autosave_" .. tostring(game.PlaceId))
		if isfile(legacy) then
			pcall(delfile, legacy)
		end

		self:_UpdateStatus()
	end

	return ok
end

function SaveManager:SaveNow(force)
	if not self.Library or not self._ready or self._loading or not self:IsAutoSaveEnabled() then
		return false
	end

	local data = self:Capture()
	local signature = self:_Signature(data)

	if not force and signature == self._lastSig then
		return false
	end

	self._lastSig = signature
	return self:_WriteAutoSave(data)
end

function SaveManager:SetAutoSave(enabled)
	enabled = enabled == true
	self:_InitAutoSaveState()
	self.AutoSaveEnabled = enabled

	if enabled then
		self._lastSig = nil
		self:SaveNow(true)
	else

		local saved = self:_ReadAutoSave() or {
			objects = {},
			PlaceId = game.PlaceId,
			SavedAt = os.time(),
		}
		saved.AutoSave = false
		self:_WriteJson(self:GetAutoSavePath(), saved)
	end

	self:_UpdateStatus()
end

function SaveManager:_StartAutoSaveLoop()
	if self._loop then
		return
	end
	self._loop = true

	task.spawn(function()
		while self._loop do
			task.wait(self.AutoSaveInterval)

			if self.Library and self.Library.Unloaded then
				self._loop = false
				break
			end

			if self._ready and not self._loading and self.AutoSaveEnabled then
				pcall(function()
					self:SaveNow()
				end)
			end
		end
	end)

	task.delay(15, function()
		if not self._ready and self.Library and not self.Library.Unloaded then
			self:LoadAutoloadConfig()
		end
	end)
end

function SaveManager:LoadAutoloadConfig()
	self:_InitAutoSaveState()

	local startup = nil
	local saved = self:_ReadAutoSave()

	local manual = self:GetCurrentAutoloadName()
	if manual ~= "None" and self:Load(manual) then
		startup = manual
	end

	if not startup and self.AutoSaveEnabled and saved and type(saved.objects) == "table" and next(saved.objects) then
		if not saved.PlaceId or saved.PlaceId == game.PlaceId then
			self:_Apply(saved)
			startup = "Autosave"
		end
	end

	self._startupLabel = startup
	self._ready = true
	self._lastSig = self:_Signature(self:Capture())

	if self.AutoSaveEnabled and not saved then
		self:SaveNow(true)
	end

	self:_RefreshList()
	self:_UpdateStatus()
	return startup
end

function SaveManager:CheckDefaultConfig()
	self:BuildFolderTree()

	local oldDefault = self.Folder .. "/settings/Default.json"
	if isfile(oldDefault) then
		pcall(delfile, oldDefault)
	end

	local data = self:Capture()
	data.CreatedAt = os.time()
	data.SavedAt = nil

	self:_WriteJson(self:SettingsPath("Default_" .. tostring(game.PlaceId)), data)
	self:_RefreshList()
end

local NotifyIcons = { Success = "SUCCESS", Error = "ERROR", Warning = "MARK", Info = "SETTING" }

function SaveManager:_Notify(kind, title, content)
	if not self.Library then
		return
	end

	self.Library:Notify({
		Title = title,
		Content = content,
		Duration = 3,
		Type = kind,
		Icon = NotifyIcons[kind] or "MARK",
	})
end

function SaveManager:_Confirm(title, body, onYes)
	local window = self.Library and self.Library.CreatedWindow

	if window and window.Dialog then
		window:Dialog({
			Title = title,
			Content = body,
			Buttons = {
				{ Title = self:T("d_yes"), Callback = onYes },
				{ Title = self:T("d_cancel") },
			},
		})
	else
		onYes()
	end
end

function SaveManager:_StatusText()
	local lines = {}
	local on = self.AutoSaveEnabled == true

	lines[#lines + 1] = string.format(
		"%s: ==%s==",
		self:T("k_autosave"),
		on and self:T("v_on") or self:T("v_off")
	)

	if on then
		lines[#lines + 1] = string.format(
			"%s: %s",
			self:T("k_last"),
			self._lastSavedAt and os.date("%H:%M:%S", self._lastSavedAt) or self:T("v_waiting")
		)
	end

	local manual = self:GetCurrentAutoloadName()
	if manual ~= "None" then
		if on then
			lines[#lines + 1] = string.format("%s: %s | %s", self:T("k_startup"), manual, self:T("v_records_only"))
		else
			lines[#lines + 1] = string.format("%s: %s", self:T("k_startup"), manual)
		end
	elseif on then
		lines[#lines + 1] = string.format("%s: %s", self:T("k_startup"), self:T("v_latest_autosave"))
	else
		lines[#lines + 1] = string.format("%s: %s", self:T("k_startup"), self:T("v_none"))
	end

	if self.Selected then
		local info = self:GetInfo(self.Selected)
		if info then
			local stamp = info.SavedAt and os.date("%d/%m %H:%M", info.SavedAt) or "-"
			lines[#lines + 1] = string.format(
				"%s: %s | %d %s | %s",
				self:T("k_selected"),
				self.Selected,
				info.Count,
				self:T("v_options"),
				stamp
			)
		else
			lines[#lines + 1] = string.format("%s: %s", self:T("k_selected"), self.Selected)
		end
	end

	return table.concat(lines, "\n")
end

function SaveManager:_UpdateStatus()
	local paragraph = self._status
	if paragraph then
		pcall(function()
			paragraph:SetContent(self:_StatusText())
		end)
	end
end

function SaveManager:_RefreshList()
	local dropdown = self._dropdown
	if dropdown then
		dropdown:SetValues(self:RefreshConfigList(true))
	end
end

function SaveManager:_RefreshDropdown(select)
	local dropdown = self._dropdown
	if not dropdown then
		return
	end

	dropdown:SetValues(self:RefreshConfigList(true))
	dropdown:SetValue(select)
	self.Selected = select
	self:_UpdateStatus()
end

function SaveManager:_ResolveTab(tab, title, icon)
	if tab then
		return tab
	end
	local window = self.Library and self.Library.CreatedWindow
	if not window then
		return nil
	end
	if type(window.Tabs) == "table" then
		for _, existing in pairs(window.Tabs) do
			if type(existing) == "table" and existing.Title == title then
				return existing
			end
		end
	end
	if type(window.AddTab) == "function" then
		return window:AddTab({ Title = title, Icon = icon })
	end
	return nil
end

function SaveManager:BuildConfigSection(tab)
	tab = self:_ResolveTab(tab, "Settings", "settings")
	if not tab then
		return nil
	end
	self:BuildFolderTree()
	self:_InitAutoSaveState()

	local Library = self.Library
	local T = function(key, ...)
		return self:T(key, ...)
	end

	local autoSection = tab:AddSection(T("sec_auto"), true)

	self._status = autoSection:AddParagraph("SaveManager_Status", {
		Title = T("status_title"),
		Content = self:_StatusText(),
		Icon = "info",
		Style = "Info",
	})

	autoSection:AddToggle("SaveManager_AutoSave", {
		Title = T("auto_title"),
		Description = T("auto_desc"),
		Icon = "save",
		Default = self.AutoSaveEnabled,
		Callback = function(value)
			if not self._ready or self._syncing then
				return
			end

			self:SetAutoSave(value)

			if value then
				local manual = self:GetCurrentAutoloadName()
				if manual ~= "None" then
					self:_Notify("Warning", T("n_config"), T("n_autosave_on_startup", manual))
				else
					self:_Notify("Success", T("n_config"), T("n_autosave_on"))
				end
			else
				self:_Notify("Info", T("n_config"), T("n_autosave_off"))
			end
		end,
	})

	local section = tab:AddSection(T("sec_configs"), true)

	local ConfigDropdown = section:AddDropdown("SaveManager_ConfigList", {
		Title = T("list_title"),
		Description = T("list_desc"),
		Icon = "folder",
		Values = self:RefreshConfigList(true),
		Multi = false,
		Searchable = true,
		Callback = function(value)
			self.Selected = value
			self:_UpdateStatus()
		end,
	})
	self._dropdown = ConfigDropdown

	local NameInput = section:AddInput("SaveManager_ConfigName", {
		Title = T("name_title"),
		Description = T("name_desc"),
		Placeholder = T("name_placeholder"),
		Icon = "keyboard",
		Callback = function() end,
	})

	local function Selected()
		local value = ConfigDropdown.Value
		if type(value) == "string" and value ~= "" then
			return value
		end
		return nil
	end

	local function Commit(target)
		local overwritten = self:Exists(target)
		local ok = self:Save(target)

		if ok then
			NameInput:SetValue("")
			task.delay(0.1, function()
				self:_RefreshDropdown(target)
			end)
			self:_Notify("Success", T("n_config"), T(overwritten and "n_overwritten" or "n_saved_new", target))
		else
			self:_Notify("Error", T("n_error"), T("n_save_failed"))
		end
	end

	local function DoSave()
		local typed = self:SanitizeName(NameInput.Value)
		local picked = Selected()
		local target

		if typed ~= "" then
			if self:IsReservedName(typed) then
				local lower = string.lower(typed)
				local isDefault = lower == "default" or lower == string.lower("Default_" .. tostring(game.PlaceId))
				self:_Notify("Error", T("n_error"), T(isDefault and "n_default_name" or "n_name_reserved"))
				return
			end
			target = typed
		elseif picked then
			if picked == "Default" then
				self:_Notify("Error", T("n_error"), T("n_default_save"))
				return
			end
			target = picked
		else
			target = self:SuggestName()
		end

		if self.ConfirmOverwrite and self:Exists(target) then
			self:_Confirm(T("d_overwrite_title"), T("d_overwrite_body", target), function()
				Commit(target)
			end)
		else
			Commit(target)
		end
	end

	local function DoLoad()
		local name = Selected()
		if not name then
			self:_Notify("Warning", T("n_config"), T("n_pick"))
			return
		end

		if self:Load(name) then
			self:_Notify("Success", T("n_config"), T("n_loaded", name))
			self:_UpdateStatus()
		end
	end

	local function DoDelete()
		local name = Selected()
		if not name then
			self:_Notify("Warning", T("n_config"), T("n_pick"))
			return
		end

		if name == "Default" then
			self:_Notify("Error", T("n_error"), T("n_default_delete"))
			return
		end

		self:_Confirm(T("d_delete_title"), T("d_delete_body", name), function()
			if self:GetCurrentAutoloadName() == name then
				self:ClearAutoload()
			end

			if self:Delete(name) then
				task.delay(0.1, function()
					self:_RefreshDropdown(nil)
				end)
				self:_Notify("Success", T("n_config"), T("n_deleted", name))
			end
		end)
	end

	section:AddButtonGroup({
		Buttons = {
			{ Title = T("btn_save"), Icon = "save", Style = "Primary", Callback = DoSave },
			{ Title = T("btn_load"), Icon = "download", Callback = DoLoad },
			{ Title = T("btn_delete"), Icon = "trash-2", Style = "Danger", Callback = DoDelete },
		},
	})

	section:AddDivider({ Text = T("div_startup") })

	section:AddButtonGroup({
		Buttons = {
			{
				Title = T("btn_use_startup"),
				Icon = "check",
				Callback = function()
					local name = Selected()
					if not name then
						self:_Notify("Warning", T("n_config"), T("n_pick"))
						return
					end
					if name == "Default" then
						self:_Notify("Error", T("n_error"), T("n_default_startup"))
						return
					end

					if self:SetAutoload(name) then
						self._startupLabel = nil
						self:_UpdateStatus()

						if self:IsAutoSaveEnabled() then
							self:_Notify("Warning", T("n_config"), T("n_startup_set_auto", name))
						else
							self:_Notify("Success", T("n_config"), T("n_startup_set", name))
						end
					end
				end,
			},
			{
				Title = T("btn_clear_startup"),
				Icon = "x",
				Callback = function()
					self:ClearAutoload()
					self._startupLabel = nil
					self:_UpdateStatus()
					self:_Notify("Info", T("n_config"), T("n_startup_cleared"))
				end,
			},
		},
	})

	local share = tab:AddSection(T("sec_share"), false)

	local ImportInput = share:AddInput("SaveManager_ImportCode", {
		Title = T("share_code_title"),
		Description = T("share_code_desc"),
		Placeholder = T("share_code_placeholder"),
		Icon = "copy",
		FieldWidth = 200,
		Finished = false,
		Callback = function() end,
	})

	share:AddButtonGroup({
		Buttons = {
			{
				Title = T("btn_copy"),
				Icon = "copy",
				Callback = function()
					local data = self:Capture()
					local ok, encoded = pcall(HttpService.JSONEncode, HttpService, data)

					if ok and typeof(setclipboard) == "function" then
						pcall(setclipboard, "ICSW-CFG:" .. encoded)
						self:_Notify("Success", T("n_config"), T("n_copied"))
					else
						self:_Notify("Error", T("n_error"), T("n_copy_failed"))
					end
				end,
			},
			{
				Title = T("btn_import"),
				Icon = "download",
				Style = "Primary",
				Callback = function()
					local decoded, reason, stats = self:ValidateImport(ImportInput.Value)

					if not decoded then
						if reason == "empty" then
							self:_Notify("Warning", T("n_config"), T("n_import_empty"))
						elseif reason == "truncated" then
							self:_Notify("Error", T("n_error"), T("n_import_truncated"))
						elseif reason == "nomatch" then
							self:_Notify("Error", T("n_error"), T("n_import_nomatch"))
						else
							self:_Notify("Error", T("n_error"), T("n_import_bad"))
						end
						return
					end

					if decoded.PlaceId and decoded.PlaceId ~= game.PlaceId then
						self:_Notify("Warning", T("n_config"), T("n_mismatch"))
					end

					local applied = self:_Apply(decoded)
					ImportInput:SetValue("")

					if stats.matched < stats.total then
						self:_Notify("Success", T("n_config"), T("n_imported_partial", applied, stats.total, stats.total - stats.matched))
					else
						self:_Notify("Success", T("n_config"), T("n_imported", applied))
					end
				end,
			},
		},
	})

	local look = tab:AddSection(T("sec_look"), false)

	if Library and not Library.Options["InterfaceTheme"] and Library.Themes then
		look:AddDropdown("InterfaceTheme", {
			Title = T("look_theme"),
			Description = T("look_theme_desc"),
			Icon = "palette",
			Values = Library.Themes,
			Default = Library.Theme,
			Callback = function(value)
				if value and value ~= Library.Theme and Library.SetTheme then
					Library:SetTheme(value)
				end
			end,
		})
	end

	if Library and not Library.Options["MinimizeKeyBind"] then
		look:AddKeybind("MinimizeKeyBind", {
			Title = T("look_minimize"),
			Description = T("look_minimize_desc"),
			Default = (typeof(Library.MinimizeKey) == "EnumItem" and Library.MinimizeKey.Name)
				or tostring(Library.MinimizeKey or "LeftControl"),
			ChangedCallback = function(NewKey)
				if self.Library then
					self.Library.MinimizeKey = NewKey
				end
			end,
		})
	end

	self:_UpdateStatus()
	self:_StartAutoSaveLoop()
	return tab
end

function SaveManager:BuildMiscSection(tab)
	tab = self:_ResolveTab(tab, "Misc", "box")
	if not tab then
		return nil
	end
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")

    getgenv().ICSW_ESPEnabled = false
    getgenv().ICSW_ESPColor = Color3.fromRGB(255, 182, 211)
    getgenv().ICSW_ESPInstances = getgenv().ICSW_ESPInstances or {}
    getgenv().ICSW_WalkEnabled = false
    getgenv().ICSW_OriginalWalkSpeed = 16
    getgenv().ICSW_WalkSpeed = 50
    getgenv().ICSW_InfJumpEnabled = false
    getgenv().ICSW_FlyEnabled = false
    getgenv().ICSW_FlySpeed = 50
    getgenv().ICSW_NoclipEnabled = false
    getgenv().ICSW_SpectateTarget = ""
    getgenv().ICSW_AntiAdminEnabled = false

    if not getgenv().ICSW_WalkSpeedHook then
        getgenv().ICSW_WalkSpeedHook = true
        local oldIndex
        oldIndex = hookmetamethod(game, "__index", function(self, key)
            if not checkcaller() and self:IsA("Humanoid") and key == "WalkSpeed" then
                return 16
            end
            return oldIndex(self, key)
        end)
    end

    if getgenv().ICSW_PlayerLoop then getgenv().ICSW_PlayerLoop:Disconnect() end
    getgenv().ICSW_PlayerLoop = RunService.RenderStepped:Connect(function()
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChild("Humanoid")

        if char and hrp and hum then
            if getgenv().ICSW_WalkEnabled then
                hum.WalkSpeed = getgenv().ICSW_WalkSpeed
            end

            local flyBV = hrp:FindFirstChild("ICSW_FlyBV")
            local flyBG = hrp:FindFirstChild("ICSW_FlyBG")

            if getgenv().ICSW_FlyEnabled then
                if not flyBV then
                    flyBV = Instance.new("BodyVelocity")
                    flyBV.Name = "ICSW_FlyBV"
                    flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
                    flyBV.Parent = hrp

                    flyBG = Instance.new("BodyGyro")
                    flyBG.Name = "ICSW_FlyBG"
                    flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
                    flyBG.P = 9e4
                    flyBG.Parent = hrp
                end

                local cam = workspace.CurrentCamera
                flyBG.CFrame = cam.CFrame

                local moveDir = Vector3.new()
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - cam.CFrame.RightVector end

                if moveDir.Magnitude > 0 then
                    flyBV.Velocity = moveDir.Unit * getgenv().ICSW_FlySpeed
                else
                    flyBV.Velocity = Vector3.zero
                end
            else
                if flyBV then flyBV:Destroy() end
                if flyBG then flyBG:Destroy() end
            end
        end
    end)

    if getgenv().ICSW_JumpRequestConn then getgenv().ICSW_JumpRequestConn:Disconnect() end
    getgenv().ICSW_JumpRequestConn = UserInputService.JumpRequest:Connect(function()
        if getgenv().ICSW_InfJumpEnabled then
            local char = LP.Character
            local hum = char and char:FindFirstChild("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)

    if getgenv().ICSW_NoclipLoop then getgenv().ICSW_NoclipLoop:Disconnect() end
    getgenv().ICSW_NoclipLoop = RunService.Stepped:Connect(function()
        if getgenv().ICSW_AutoFarm or getgenv().ICSW_NoclipEnabled then
            local char = LP.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end
    end)

    local function RGBToHex(color)
        return string.format("#%02X%02X%02X", math.clamp(color.R * 255, 0, 255), math.clamp(color.G * 255, 0, 255), math.clamp(color.B * 255, 0, 255))
    end

    local function GetHealthHex(health, maxHealth, defaultColor)
        local pct = math.clamp(health / maxHealth, 0, 1)
        if pct >= 0.99 then return RGBToHex(defaultColor)
        elseif pct >= 0.7 then return "#AFFF00"
        elseif pct >= 0.4 then return "#FFFF00"
        elseif pct >= 0.25 then return "#FF8800"
        else return "#FF0000" end
    end

    local function ClearESP()
        if getgenv().ICSW_ESPInstances then
            for _, esp in pairs(getgenv().ICSW_ESPInstances) do
                if esp.Folder then esp.Folder:Destroy() end
            end
            table.clear(getgenv().ICSW_ESPInstances)
        end
    end

    if getgenv().ICSW_ESPLoop then task.cancel(getgenv().ICSW_ESPLoop) end
    getgenv().ICSW_ESPLoop = task.spawn(function()
        while task.wait(0.1) do
            if not getgenv().ICSW_ESPEnabled then
                if getgenv().ICSW_ESPInstances and next(getgenv().ICSW_ESPInstances) then
                    ClearESP()
                end
                continue
            end

            for _, player in ipairs(Players:GetPlayers()) do
                if player == LP then continue end

                local char = player.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChild("Humanoid")

                if char and hrp and hum and hum.Health > 0 then
                    if not getgenv().ICSW_ESPInstances[player] then
                        local espGroup = Instance.new("Folder")
                        espGroup.Name = "ESP_" .. player.Name

                        local hl = Instance.new("Highlight")
                        hl.Adornee = char
                        hl.FillColor = getgenv().ICSW_ESPColor
                        hl.OutlineColor = getgenv().ICSW_ESPColor
                        hl.FillTransparency = 0.6
                        hl.OutlineTransparency = 0
                        hl.Parent = espGroup

                        local bg = Instance.new("BillboardGui")
                        bg.Adornee = hrp
                        bg.Size = UDim2.new(0, 200, 0, 50)
                        bg.StudsOffset = Vector3.new(0, 3.5, 0)
                        bg.AlwaysOnTop = true

                        local tl = Instance.new("TextLabel")
                        tl.Size = UDim2.new(1, 0, 1, 0)
                        tl.BackgroundTransparency = 1
                        tl.TextStrokeTransparency = 0.3
                        tl.TextColor3 = getgenv().ICSW_ESPColor
                        tl.TextScaled = false
                        tl.TextSize = 13
                        tl.RichText = true
                        tl.Font = Enum.Font.SourceSansBold
                        tl.Parent = bg

                        bg.Parent = espGroup

                        local target = (gethui and gethui()) or game:GetService("CoreGui")
                        local success = pcall(function() espGroup.Parent = target end)
                        if not success then espGroup.Parent = LP:WaitForChild("PlayerGui") end

                        getgenv().ICSW_ESPInstances[player] = {
                            Folder = espGroup,
                            Highlight = hl,
                            TextLabel = tl,
                            Character = char
                        }
                    else
                        local esp = getgenv().ICSW_ESPInstances[player]
                        if esp.Character ~= char then
                            esp.Folder:Destroy()
                            getgenv().ICSW_ESPInstances[player] = nil
                        else
                            esp.Highlight.FillColor = getgenv().ICSW_ESPColor
                            esp.Highlight.OutlineColor = getgenv().ICSW_ESPColor
                            esp.TextLabel.TextColor3 = getgenv().ICSW_ESPColor

                            local hpHex = GetHealthHex(hum.Health, hum.MaxHealth, getgenv().ICSW_ESPColor)
                            esp.TextLabel.Text = string.format("%s\n<font color=\"%s\">[%.0f / %.0f]</font>", player.Name, hpHex, hum.Health, hum.MaxHealth)
                        end
                    end
                else
                    if getgenv().ICSW_ESPInstances[player] then
                        getgenv().ICSW_ESPInstances[player].Folder:Destroy()
                        getgenv().ICSW_ESPInstances[player] = nil
                    end
                end
            end

            for plr, esp in pairs(getgenv().ICSW_ESPInstances) do
                if not plr.Parent then
                    esp.Folder:Destroy()
                    getgenv().ICSW_ESPInstances[plr] = nil
                end
            end
        end
    end)

    local function GetPlayersList()
        local list = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LP then
                table.insert(list, p.Name)
            end
        end
        table.sort(list)
        return list
    end

    if getgenv().ICSW_SpectateLoop then task.cancel(getgenv().ICSW_SpectateLoop) end
    getgenv().ICSW_SpectateLoop = task.spawn(function()
        while task.wait(1) do
            if getgenv().ICSW_SpectatorDropdown then
                getgenv().ICSW_SpectatorDropdown:SetValues(GetPlayersList())

                local targetName = getgenv().ICSW_SpectateTarget
                local cam = workspace.CurrentCamera

                if targetName and targetName ~= "" then
                    local target = Players:FindFirstChild(targetName)
                    if target and target.Character and target.Character:FindFirstChild("Humanoid") then
                        if cam.CameraSubject ~= target.Character.Humanoid then
                            cam.CameraSubject = target.Character.Humanoid
                        end
                    else
                        if LP.Character and LP.Character:FindFirstChild("Humanoid") then
                            cam.CameraSubject = LP.Character.Humanoid
                        end
                    end
                else
                    if LP.Character and LP.Character:FindFirstChild("Humanoid") and cam.CameraSubject ~= LP.Character.Humanoid then
                        cam.CameraSubject = LP.Character.Humanoid
                    end
                end
            end
        end
    end)

    local function CheckForAdmin(player)
        if getgenv().ICSW_AntiAdminEnabled and getgenv().ICSW_AdminIDs and getgenv().ICSW_AdminIDs[player.UserId] then
            LP:Kick(string.format("Admin Detect (%d - %s)", player.UserId, player.Name))
        end
    end

    if getgenv().ICSW_AdminCheckConn then getgenv().ICSW_AdminCheckConn:Disconnect() end
    getgenv().ICSW_AdminCheckConn = Players.PlayerAdded:Connect(function(player)
        CheckForAdmin(player)
    end)

    local PlayerSection = tab:AddSection("Player")

    local WalkToggle = PlayerSection:AddToggle("WalkToggle", {
        Title       = "Walk",
        Description = "",
        Default     = false,
        Callback    = function(Value)
            getgenv().ICSW_WalkEnabled = Value
            local char = LP.Character
            local hum = char and char:FindFirstChild("Humanoid")
            if hum then
                if Value then
                    getgenv().ICSW_OriginalWalkSpeed = hum.WalkSpeed
                else
                    hum.WalkSpeed = getgenv().ICSW_OriginalWalkSpeed or 16
                end
            end
        end,
    })
    WalkToggle:Keybind("Key_Walk_New", {Default=Enum.KeyCode.F1, Mode="Toggle"})

    local WalkSlider = PlayerSection:AddSlider("WalkSlider", {
        Title       = "Speed",
        Description = "",
        Default     = 20,
        Min         = 16,
        Max         = 150,
        Rounding    = 0,
        Callback    = function(Value)
            getgenv().ICSW_WalkSpeed = Value
        end,
    })

    local FlyToggle = PlayerSection:AddToggle("FlyToggle", {
        Title       = "Fly",
        Description = "",
        Default     = false,
        Callback    = function(Value)
            getgenv().ICSW_FlyEnabled = Value
        end,
    })
    FlyToggle:Keybind("Key_Fly_New", {Default=Enum.KeyCode.F2, Mode="Toggle"})

    local FlySlider = PlayerSection:AddSlider("FlySlider", {
        Title       = "Speed",
        Description = "",
        Default     = 50,
        Min         = 10,
        Max         = 500,
        Rounding    = 0,
        Callback    = function(Value)
            getgenv().ICSW_FlySpeed = Value
        end,
    })

    local JumpToggle = PlayerSection:AddToggle("JumpToggle", {
        Title       = "Jump",
        Description = "",
        Default     = false,
        Callback    = function(Value)
            getgenv().ICSW_InfJumpEnabled = Value
        end,
    })
    JumpToggle:Keybind("Key_Jump_New", {Default=Enum.KeyCode.F3, Mode="Toggle"})

    local NoclipToggle = PlayerSection:AddToggle("NoclipToggle", {
        Title       = "Noclip",
        Description = "",
        Default     = false,
        Callback    = function(Value)
            getgenv().ICSW_NoclipEnabled = Value
        end,
    })
    NoclipToggle:Keybind("Key_Noclip_New", {Default=Enum.KeyCode.F4, Mode="Toggle"})

    local VisualsSection = tab:AddSection("Visuals")

    local ESPToggle = VisualsSection:AddToggle("ESPToggle", {
        Title       = "Player ESP",
        Description = "",
        Default     = false,
        Callback    = function(Value)
            getgenv().ICSW_ESPEnabled = Value
            if not Value then
                ClearESP()
            end
        end,
    })

    local ESPColor = VisualsSection:AddColorpicker("ESPColor", {
        Title          = "ESP Color",
        Description    = "",
        Default        = Color3.fromRGB(255, 182, 211),
        Transparency   = 0,
        Callback       = function(Color)
            getgenv().ICSW_ESPColor = Color
        end,
    })

    local SpectatorSection = tab:AddSection("Spectator")

    getgenv().ICSW_SpectatorDropdown = SpectatorSection:AddDropdown("SpectatorDropdown", {
        Title             = "Select Player",
        Description       = "",
        Values            = GetPlayersList(),
        Default           = "",
        Multi             = false,
        Searchable        = true,
        Callback          = function(Value)
            getgenv().ICSW_SpectateTarget = Value
            local cam = workspace.CurrentCamera
            if Value and Value ~= "" then
                local target = Players:FindFirstChild(Value)
                if target and target.Character and target.Character:FindFirstChild("Humanoid") then
                    cam.CameraSubject = target.Character.Humanoid
                end
            else
                if LP.Character and LP.Character:FindFirstChild("Humanoid") then
                    cam.CameraSubject = LP.Character.Humanoid
                end
            end
        end,
    })

    local SecuritySection = tab:AddSection("Security")

    local hasAdminIDs = false
    if getgenv().ICSW_AdminIDs and type(getgenv().ICSW_AdminIDs) == "table" then
        for _, _ in pairs(getgenv().ICSW_AdminIDs) do
            hasAdminIDs = true
            break
        end
    end

    local AntiAdminToggle = SecuritySection:AddToggle("AntiAdminToggle", {
        Title       = "Anti-Admin",
        Description = "",
        Default     = hasAdminIDs,
        Callback    = function(Value)
            getgenv().ICSW_AntiAdminEnabled = Value
            if Value and getgenv().ICSW_AdminIDs then
                for _, player in ipairs(Players:GetPlayers()) do
                    if getgenv().ICSW_AdminIDs[player.UserId] then
                        LP:Kick(string.format("Admin Detect (%d - %s)", player.UserId, player.Name))
                    end
                end
            end
        end,
    })

    if not hasAdminIDs then
        AntiAdminToggle:Lock("founder didnt set")
    end

    if self.Library and self.Library.OnUnload then
        self.Library.OnUnload:Connect(function()
            getgenv().ICSW_ESPEnabled = false
            if getgenv().ICSW_ESPLoop then task.cancel(getgenv().ICSW_ESPLoop) end
            ClearESP()

            getgenv().ICSW_WalkEnabled = false
            getgenv().ICSW_FlyEnabled = false
            getgenv().ICSW_InfJumpEnabled = false
            getgenv().ICSW_NoclipEnabled = false

            if getgenv().ICSW_PlayerLoop then getgenv().ICSW_PlayerLoop:Disconnect() end
            if getgenv().ICSW_NoclipLoop then getgenv().ICSW_NoclipLoop:Disconnect() end
            if getgenv().ICSW_SpectateLoop then task.cancel(getgenv().ICSW_SpectateLoop) end
            if getgenv().ICSW_JumpRequestConn then getgenv().ICSW_JumpRequestConn:Disconnect() end
            if getgenv().ICSW_AdminCheckConn then getgenv().ICSW_AdminCheckConn:Disconnect() end

            local char = LP.Character
            local hum = char and char:FindFirstChild("Humanoid")
            if hum then hum.WalkSpeed = getgenv().ICSW_OriginalWalkSpeed or 16 end

            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local flyBV = hrp:FindFirstChild("ICSW_FlyBV")
                local flyBG = hrp:FindFirstChild("ICSW_FlyBG")
                if flyBV then flyBV:Destroy() end
                if flyBG then flyBG:Destroy() end
            end

            local cam = workspace.CurrentCamera
            if char and hum and cam.CameraSubject ~= hum then
                cam.CameraSubject = hum
            end

            getgenv().ICSW_WalkSpeedHook = false
        end)
    end

    return tab
end

function SaveManager:BuildServerSection(tab)
	tab = self:_ResolveTab(tab, "Server", "server")
	if not tab then
		return nil
	end
	local Players = game:GetService("Players")
	local TeleportService = game:GetService("TeleportService")
	local HttpService = game:GetService("HttpService")
	local GuiService = game:GetService("GuiService")
	local VirtualUser = game:GetService("VirtualUser")

	local cloneref = cloneref or function(o)
		return o
	end

	local LocalPlayer = Players.LocalPlayer
	local PlaceId = game.PlaceId
	local GameId = game.GameId
	local JobId = game.JobId
	local CacheFile = "ServerTools_Visited.json"
	local GlobalStore = (typeof(getgenv) == "function" and getgenv()) or _G

	if type(GlobalStore.__ICSW_ServerSection_Cleanup) == "function" then
		pcall(GlobalStore.__ICSW_ServerSection_Cleanup)
		GlobalStore.__ICSW_ServerSection_Cleanup = nil
	end

	local function ReadVisitedCache()
		local visited = {}
		if readfile and isfile and isfile(CacheFile) then
			local ok, data = pcall(function()
				return HttpService:JSONDecode(readfile(CacheFile))
			end)
			if ok and type(data) == "table" then
				local currentDay = os.date("!*t").yday
				if data._day == currentDay and type(data.servers) == "table" then
					visited = data.servers
				end
			end
		end
		return visited
	end

	local function SaveVisitedCache(visited)
		if writefile then
			pcall(function()
				local payload = {
					_day = os.date("!*t").yday,
					servers = visited,
				}
				writefile(CacheFile, HttpService:JSONEncode(payload))
			end)
		end
	end

	local function RejoinCurrent()
		self:_Notify("Info", "Rejoining", "Reconnecting to instance...")
		task.wait(0.3)
		local ok = pcall(function()
			TeleportService:TeleportToPlaceInstance(PlaceId, JobId, LocalPlayer)
		end)
		if not ok then
			pcall(function()
				TeleportService:Teleport(PlaceId, LocalPlayer)
			end)
		end
	end

	local function CopyText(text, successMsg)
		if typeof(setclipboard) == "function" then
			local ok = pcall(setclipboard, text)
			if ok then
				self:_Notify("Success", "Copied", successMsg)
			else
				self:_Notify("Error", "Error", "Failed to copy to clipboard")
			end
		else
			self:_Notify("Error", "Error", "Clipboard not supported")
		end
	end

	local StatusSection = tab:AddSection("Current Server", true)

	StatusSection:AddParagraph("ServerInfoDisplay", {
		Title = "Instance Info",
		Icon = "server",
		Style = "Info",
		Content = "Loading...",
		AutoUpdate = {
			Interval = 1,
			Source = function()
				if self.Library and self.Library.Unloaded then
					return nil
				end
				return string.format(
					"PlaceId : %d\nGameId  : %d\nJobId   : %s\nPlayers : %d  |  Time : %s",
					PlaceId,
					GameId,
					JobId,
					#Players:GetPlayers(),
					os.date("%H:%M:%S")
				)
			end,
		},
	})

	StatusSection:AddButtonGroup({
		Buttons = {
			{
				Title = "Rejoin Server",
				Icon = "refresh-cw",
				Style = "Primary",
				Callback = function()
					self:_Confirm("Rejoin?", "Reconnect to current server instance?", function()
						task.spawn(RejoinCurrent)
					end)
				end,
			},
			{
				Title = "Copy JobId",
				Icon = "copy",
				Callback = function()
					CopyText(JobId, "JobId copied to clipboard")
				end,
			},
		},
	})

	StatusSection:AddButtonGroup({
		Buttons = {
			{
				Title = "Copy Place & GameId",
				Icon = "hash",
				Callback = function()
					local text = string.format("PlaceId = %d\nGameId = %d", PlaceId, GameId)
					CopyText(text, string.format("PlaceId: %d | GameId: %d", PlaceId, GameId))
				end,
			},
			{
				Title = "Copy TP Script",
				Icon = "code",
				Callback = function()
					local scriptText = string.format(
						'game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game:GetService("Players").LocalPlayer)',
						PlaceId,
						JobId
					)
					CopyText(scriptText, "Teleport script copied to clipboard")
				end,
			},
		},
	})

	local HopSection = tab:AddSection("Server Hop", true)

	local HopModeDropdown = HopSection:AddDropdown("HopModeSelect", {
		Title = "Hop Mode",
		Description = "Choose which public server to join",
		Icon = "shuffle",
		Values = { "Random", "Lowest", "Highest" },
		Default = 1,
		Multi = false,
		Searchable = false,
	})

	local function RawFetch(url)
		local ok, body = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and type(body) == "string" and body ~= "" then
			return body
		end
		local requestFunc = (syn and syn.request) or request or http_request or (http and http.request)
		if requestFunc then
			local reqOk, res = pcall(requestFunc, { Url = url, Method = "GET" })
			if reqOk and type(res) == "table" and type(res.Body) == "string" then
				return res.Body
			end
		end
		return nil
	end

	local HopButton
	local hopping = false

	local function ExecuteHop()
		if hopping then
			return
		end
		hopping = true
		if HopButton then
			HopButton:Lock("Searching...")
		end

		local ok, err = pcall(function()
			local selected = tostring(HopModeDropdown.Value or "Random")
			local mode = "random"
			if selected:find("Lowest") then
				mode = "lowest"
			elseif selected:find("Highest") then
				mode = "highest"
			end

			self:_Notify("Info", "Hopping", "Finding candidate servers...")

			local visited = ReadVisitedCache()
			if not table.find(visited, JobId) then
				table.insert(visited, JobId)
			end

			local cursor = nil
			local candidateServers = {}
			local maxPages = 4

			for _ = 1, maxPages do
				local base = "https://games.roblox.com/v1/games/" .. PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
				local url = cursor and (base .. "&cursor=" .. cursor) or base
				local body = RawFetch(url)
				if not body then
					break
				end

				local decodeOk, parsed = pcall(function()
					return HttpService:JSONDecode(body)
				end)
				if not decodeOk or type(parsed) ~= "table" or type(parsed.data) ~= "table" then
					break
				end

				for _, srv in ipairs(parsed.data) do
					local srvId = tostring(srv.id)
					local playing = tonumber(srv.playing) or 0
					local maxPlrs = tonumber(srv.maxPlayers) or 0

					if srvId ~= JobId and playing < maxPlrs and not table.find(visited, srvId) then
						table.insert(candidateServers, {
							id = srvId,
							playing = playing,
							maxPlayers = maxPlrs,
							ping = tonumber(srv.ping) or 999,
						})
					end
				end

				cursor = parsed.nextPageCursor
				if not cursor or cursor == "null" or cursor == "" then
					break
				end
				task.wait(0.15)
			end

			if #candidateServers == 0 then
				self:_Notify("Warning", "No New Server", "Clearing cache and rejoining random server...")
				SaveVisitedCache({ JobId })
				TeleportService:Teleport(PlaceId, LocalPlayer)
				return
			end

			if mode == "lowest" then
				table.sort(candidateServers, function(a, b)
					return a.playing < b.playing
				end)
			elseif mode == "highest" then
				table.sort(candidateServers, function(a, b)
					return a.playing > b.playing
				end)
			else
				for i = #candidateServers, 2, -1 do
					local j = math.random(1, i)
					candidateServers[i], candidateServers[j] = candidateServers[j], candidateServers[i]
				end
			end

			local target = candidateServers[1]
			table.insert(visited, target.id)
			SaveVisitedCache(visited)

			self:_Notify("Success", "Server Found", string.format("Joining (%d/%d plrs, %dms ping)", target.playing, target.maxPlayers, target.ping))
			task.wait(0.4)
			TeleportService:TeleportToPlaceInstance(PlaceId, target.id, LocalPlayer)
		end)

		if not ok then
			self:_Notify("Error", "Hop Failed", tostring(err))
		end

		hopping = false
		if HopButton then
			HopButton:Unlock()
		end
	end

	HopButton = HopSection:AddButton({
		Title = "Hop Now",
		Description = "Finds a new server and skips recently visited ones",
		Icon = "arrow-right-left",
		LockedTitle = "Searching...",
		Callback = function()
			task.spawn(ExecuteHop)
		end,
	})

	local JoinSection = tab:AddSection("Direct Join", false)

	local TargetJobInput = JoinSection:AddInput("TargetJobInputId", {
		Title = "Target JobId",
		Description = "Paste a server JobId to join directly",
		Placeholder = "Paste JobId here...",
		Icon = "key-round",
		Numeric = false,
		Finished = false,
		ClearOnFocusLost = false,
	})

	local JoinButton
	JoinButton = JoinSection:AddButton({
		Title = "Join JobId",
		Description = "Teleport directly to the entered JobId",
		Icon = "log-in",
		LockedTitle = "Joining...",
		Callback = function()
			local inputJobId = TargetJobInput.Value
			if type(inputJobId) ~= "string" or inputJobId:gsub("%s+", "") == "" then
				self:_Notify("Error", "Empty JobId", "Please enter a valid JobId")
				return
			end

			local cleanJobId = inputJobId:match("^%s*(.-)%s*$")
			if JoinButton then
				JoinButton:Lock("Joining...")
			end

			task.spawn(function()
				self:_Notify("Info", "Joining", "Teleporting to " .. cleanJobId:sub(1, 12) .. "...")
				task.wait(0.3)
				local ok, err = pcall(function()
					TeleportService:TeleportToPlaceInstance(PlaceId, cleanJobId, LocalPlayer)
				end)
				if not ok then
					self:_Notify("Error", "TP Failed", tostring(err))
				end
				if JoinButton then
					JoinButton:Unlock()
				end
			end)
		end,
	})

	local ProtectSection = tab:AddSection("Protection", true)

	local autoRejoinConnection = nil
	local antiAfkEnabled = false
	local antiAfkFallbackConn = nil
	local disabledIdledConns = {}
	local serverReady = false

	local function BindAutoRejoin()
		if autoRejoinConnection then
			return
		end
		autoRejoinConnection = GuiService.ErrorMessageChanged:Connect(function(msg)
			if type(msg) == "string" and msg == "" then
				return
			end
			local ok = pcall(function()
				TeleportService:TeleportToPlaceInstance(PlaceId, JobId, LocalPlayer)
			end)
			if not ok then
				pcall(function()
					TeleportService:Teleport(PlaceId, LocalPlayer)
				end)
			end
		end)
	end

	local function UnbindAutoRejoin()
		if autoRejoinConnection then
			pcall(function()
				autoRejoinConnection:Disconnect()
			end)
			autoRejoinConnection = nil
		end
	end

	local function EnableAntiAfk()
		if antiAfkEnabled then
			return
		end
		antiAfkEnabled = true
		local player = cloneref(Players).LocalPlayer
		if not player then
			return
		end
		local ok = pcall(function()
			for _, connection in pairs(getconnections(player.Idled)) do
				if connection.Enabled ~= false then
					table.insert(disabledIdledConns, connection)
				end
				connection:Disable()
			end
		end)
		if ok then
			return
		end
		table.clear(disabledIdledConns)
		local okConn, conn = pcall(function()
			return player.Idled:Connect(function()
				if not antiAfkEnabled then
					return
				end
				local currentCamera = cloneref(workspace).CurrentCamera
				if currentCamera then
					pcall(function()
						local vu = cloneref(VirtualUser)
						vu:Button2Down(Vector2.zero, currentCamera.CFrame)
						task.wait(1)
						if antiAfkEnabled then
							vu:Button2Up(Vector2.zero, currentCamera.CFrame)
						end
					end)
				end
			end)
		end)
		if okConn and conn then
			antiAfkFallbackConn = conn
		end
	end

	local function DisableAntiAfk()
		if not antiAfkEnabled and not antiAfkFallbackConn and #disabledIdledConns == 0 then
			return
		end
		antiAfkEnabled = false
		if antiAfkFallbackConn then
			pcall(function()
				antiAfkFallbackConn:Disconnect()
			end)
			antiAfkFallbackConn = nil
		end
		if #disabledIdledConns > 0 then
			for _, connection in ipairs(disabledIdledConns) do
				pcall(function()
					connection:Enable()
				end)
			end
			table.clear(disabledIdledConns)
		end
	end

	local AutoRejoinToggle = ProtectSection:AddToggle("AutoRejoinToggleId", {
		Title = "Auto-Rejoin",
		Description = "Reconnects automatically if disconnected",
		Icon = "shield-check",
		Default = true,
		Callback = function(val)
			if val then
				BindAutoRejoin()
				if serverReady then
					self:_Notify("Success", "Protected", "Auto-rejoin enabled")
				end
			else
				UnbindAutoRejoin()
				if serverReady then
					self:_Notify("Info", "Unprotected", "Auto-rejoin disabled")
				end
			end
		end,
	})

	local AntiAfkToggle = ProtectSection:AddToggle("AntiAfkToggleId", {
		Title = "Anti-AFK",
		Description = "Prevents idle kick while enabled",
		Icon = "clock",
		Default = true,
		Callback = function(val)
			if val then
				EnableAntiAfk()
				if serverReady then
					self:_Notify("Success", "Protected", "Anti-AFK enabled")
				end
			else
				DisableAntiAfk()
				if serverReady then
					self:_Notify("Info", "Unprotected", "Anti-AFK disabled")
				end
			end
		end,
	})

	if AutoRejoinToggle.Value then
		BindAutoRejoin()
	end
	if AntiAfkToggle.Value then
		EnableAntiAfk()
	end
	serverReady = true

	local function CleanupServerSection()
		UnbindAutoRejoin()
		DisableAntiAfk()
	end

	GlobalStore.__ICSW_ServerSection_Cleanup = CleanupServerSection

	if self.Library and type(self.Library.OnUnload) == "table" and self.Library.OnUnload.Connect then
		self.Library.OnUnload:Connect(CleanupServerSection)
	end

	return tab
end

return SaveManager
