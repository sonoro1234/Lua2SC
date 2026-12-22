local is_windows = package.config:sub(1,1) == '\\'
Settings={

	ID_CANCEL_BUTTON=NewID(),
	ID_SAVE_BUTTON=NewID(),
	ID_RESET_MIDI_BUTTON=NewID(),
	ID_SC_BUTTON=NewID(),
	ID_SCBASE_BUTTON=NewID(),
	ID_SCBASEAPPLY_BUTTON=NewID(),
	ID_LILY_BUTTON=NewID(),
	ID_SYNTHPATH_BUTTON=NewID(),
	ID_PLUGINS_BUTTON=NewID(),
	ID_PLUGINS_DELETE_BUTTON=NewID()
}
function Settings:ConfigSave(config)
	config:save_table("settings",self.options)
end
function Settings:ConfigRestore(config)
	self.options = config:load_table("settings") --or this_file_settings.options
	--erase inexistent devices
	self.MIDIdev=pmidi.GetMidiDevices()
	local midiout={}
	for i,v in ipairs(self.MIDIdev.out) do
		midiout[v.name]=self.options.midiout[v.name]
	end
	self.options.midiout=midiout
	local midiin={}
	for i,v in ipairs(self.MIDIdev.inp) do
		midiin[v.name]=self.options.midiin[v.name]
	end
	self.options.midiin=midiin
	prtable("self.options",self.options)
end
function Settings:FindSC(event)
	local exepath
	local filepat = is_windows and "Exe files (*.exe)|*.exe|All files (*)|*" or "All files (*)|*"
    local fileDialog = wx.wxFileDialog(frame, "Find scsynth",
                                       wx.wxFileName.SplitPath(self.options.SCpath),
									   self.options.SCpath or "",
                                       filepat,
                                       wx.wxFD_OPEN + wx.wxFD_FILE_MUST_EXIST)
    if fileDialog:ShowModal() == wx.wxID_OK then
       exepath=fileDialog:GetPath()
	end
	fileDialog:Destroy()
	return exepath
end
function Settings:FindLILY(event)
	local exepath
	local filepat = is_windows and "Exe files (*.exe)|*.exe|All files (*)|*" or "All files (*)|*"
    local fileDialog = wx.wxFileDialog(frame, "Find lilypond",
                                       "",
									   self.options.LILYpath or "",
                                       filepat,
                                       wx.wxFD_OPEN + wx.wxFD_FILE_MUST_EXIST)
    if fileDialog:ShowModal() == wx.wxID_OK then
       exepath=fileDialog:GetPath()
	end
	fileDialog:Destroy()
	return exepath
end
function Settings:FindSynthPath(txt,base)
	local path
    local fileDialog = wx.wxDirDialog(frame, txt ,
                                       base,
                                        wx.wxDD_DIR_MUST_EXIST)
    if fileDialog:ShowModal() == wx.wxID_OK then
       path=fileDialog:GetPath()
	end
	fileDialog:Destroy()
	return path
end
function Settings:Create(parent)
	
	self:ConfigRestore(file_settings)
	self.window=wx.wxFrame(parent,wx.wxID_ANY,"Settings",wx.wxDefaultPosition,wx.wxDefaultSize,wx.wxDEFAULT_FRAME_STYLE + wx.wxFRAME_FLOAT_ON_PARENT)
	local this=self.window
	
	
	local grid_sizer = wx.wxGridBagSizer();
	grid_sizer:SetHGap(2)
	grid_sizer:SetVGap(2)
	
	local row=0
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"Sc port:"),wx.wxGBPosition(row,0))
	local udpTC = wx.wxTextCtrl(this, wx.wxID_ANY,tostring(self.options.SC_UDP_PORT))
	grid_sizer:Add(udpTC,wx.wxGBPosition(row,1))
	
	local useTCP = wx.wxCheckBox(this, wx.wxID_ANY,"use TCP")
    useTCP:SetValue(self.options.SC_USE_TCP == 1)
	grid_sizer:Add(useTCP,wx.wxGBPosition(row,2))
	row = row + 1
	
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"Buffer size:"),wx.wxGBPosition(row,0))
	local bsizeTC = wx.wxTextCtrl(this, wx.wxID_ANY,tostring(self.options.SC_BUFFER_SIZE))
	grid_sizer:Add(bsizeTC,wx.wxGBPosition(row,1))
	row = row + 1
	
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"Sample rate:"),wx.wxGBPosition(row,0))
	local samprTC = wx.wxTextCtrl(this, wx.wxID_ANY,tostring(self.options.SC_SAMPLERATE))
	grid_sizer:Add(samprTC,wx.wxGBPosition(row,1))
	row = row + 1
    
    --grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"system clock:"),wx.wxGBPosition(row,0))
	local useclockC = wx.wxCheckBox(this, wx.wxID_ANY,"system clock:")
    useclockC:SetValue(self.options.SC_SYSTEM_CLOCK == 1)
	grid_sizer:Add(useclockC,wx.wxGBPosition(row,1))
	row = row + 1
	
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"OutCh:"),wx.wxGBPosition(row,0))
	local noutCH = wx.wxTextCtrl(this, wx.wxID_ANY,tostring(self.options.SC_NOUTS))
	grid_sizer:Add(noutCH,wx.wxGBPosition(row,1))
	row = row + 1
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"InCh:"),wx.wxGBPosition(row,0))
	local ninCH = wx.wxTextCtrl(this, wx.wxID_ANY,tostring(self.options.SC_NINS))
	grid_sizer:Add(ninCH,wx.wxGBPosition(row,1))
	row = row + 1
	
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"Audio Device:"),wx.wxGBPosition(row,0))
	local Au_Dev_TC = wx.wxTextCtrl(this, wx.wxID_ANY,tostring(self.options.SC_AUDIO_DEVICE),wx.wxDefaultPosition)
	grid_sizer:Add(Au_Dev_TC,wx.wxGBPosition(row,1), wx.wxGBSpan(1,1), wx.wxEXPAND)
	row = row + 1
	
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"Sc basepath:"),wx.wxGBPosition(row,0))
	local baseTC = wx.wxTextCtrl(this, wx.wxID_ANY,self.options.basepath or "")
	grid_sizer:Add(baseTC, wx.wxGBPosition(row,1), wx.wxGBSpan(1,1), wx.wxEXPAND)
	grid_sizer:Add(wx.wxButton( this, self.ID_SCBASE_BUTTON, "Browse"), wx.wxGBPosition(row,2))
	grid_sizer:Add(wx.wxButton( this, self.ID_SCBASEAPPLY_BUTTON, "Apply"), wx.wxGBPosition(row,3))
	row = row + 1
	
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"Sc synthdefs path:"),wx.wxGBPosition(row,0))
	local synthTC = wx.wxTextCtrl(this, wx.wxID_ANY,self.options.SC_SYNTHDEF_PATH or "")
	grid_sizer:Add(synthTC, wx.wxGBPosition(row,1), wx.wxGBSpan(1,1), wx.wxEXPAND)
	grid_sizer:Add(wx.wxButton( this, self.ID_SYNTHPATH_BUTTON, "Browse"), wx.wxGBPosition(row,2))
	row = row + 1
	
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"Sc plugins path:"),wx.wxGBPosition(row,0))
	local pluginTC=wx.wxListBox(this, wx.wxID_ANY)--,wx.wxDefaultPosition,wx.wxDefaultSize,wx.wxNULL,wx.wxLB_HSCROLL)--,self.options.SC_PLUGIN_PATH or "")wxLB_HSCROLL 
	for i,v in ipairs(self.options.SC_PLUGIN_PATH) do
		pluginTC:Append(v)
	end
	grid_sizer:Add(pluginTC,wx.wxGBPosition(row,1),wx.wxGBSpan(1,1),wx.wxEXPAND)
	local botplug=wx.wxButton( this, self.ID_PLUGINS_BUTTON, "Browse")
	local delplug=wx.wxButton( this, self.ID_PLUGINS_DELETE_BUTTON, "Delete")
	local botplugsizer=wx.wxBoxSizer(wx.wxVERTICAL)
	botplugsizer:Add(botplug)
	botplugsizer:Add(delplug)
	grid_sizer:Add(botplugsizer,wx.wxGBPosition(row,2))
	
	row = row + 1
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"scsynth path:"),wx.wxGBPosition(row,0))
	local scTC=wx.wxTextCtrl(this, wx.wxID_ANY,self.options.SCpath or "")
	grid_sizer:Add(scTC,wx.wxGBPosition(row,1),wx.wxGBSpan(1,1),wx.wxEXPAND)
	grid_sizer:Add(wx.wxButton( this, self.ID_SC_BUTTON, "Browse"),wx.wxGBPosition(row,2))
	
	row = row + 1
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"lilypond path:"),wx.wxGBPosition(row,0))
	local lilyTC=wx.wxTextCtrl(this, wx.wxID_ANY,self.options.LILYpath or "")
	grid_sizer:Add(lilyTC,wx.wxGBPosition(row,1),wx.wxGBSpan(1,1),wx.wxEXPAND)
	grid_sizer:Add(wx.wxButton( this, self.ID_LILY_BUTTON, "Browse"),wx.wxGBPosition(row,2))
	
	row = row + 1
	self.MIDIdev=pmidi.GetMidiDevices()
	prtable(self.MIDIdev)
	
	local devnamesout=wx.wxArrayString()
	for i,v in ipairs(self.MIDIdev.out) do
		devnamesout:Add(v.name)
	end
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"midi out:"),wx.wxGBPosition(row,0))
	local midioutCHLB=wx.wxCheckListBox(this, wx.wxID_ANY,wx.wxDefaultPosition,wx.wxDefaultSize,devnamesout)
	grid_sizer:Add(midioutCHLB,wx.wxGBPosition(row,1),wx.wxGBSpan(1,1),wx.wxEXPAND)
	for i,v in ipairs(self.MIDIdev.out) do
		midioutCHLB:Check(i-1,self.options.midiout[v.name] or false)
	end
	
	row = row + 1
	local devnamesin=wx.wxArrayString()
	for i,v in ipairs(self.MIDIdev.inp) do
		devnamesin:Add(v.name)
	end
	grid_sizer:Add(wx.wxStaticText(this, wx.wxID_ANY,"midi in:"),wx.wxGBPosition(row,0))
	local midiinCHLB=wx.wxCheckListBox(this, wx.wxID_ANY,wx.wxDefaultPosition,wx.wxDefaultSize,devnamesin)
	grid_sizer:Add(midiinCHLB,wx.wxGBPosition(row,1),wx.wxGBSpan(1,1),wx.wxEXPAND)
	for i,v in ipairs(self.MIDIdev.inp) do
		midiinCHLB:Check(i-1,self.options.midiin[v.name] or false)
	end
	
	local cont_sizer = wx.wxBoxSizer(wx.wxVERTICAL);
    cont_sizer:Add(grid_sizer, 0, wx.wxEXPAND + wx.wxALL, 5);
	local but_sizer = wx.wxBoxSizer(wx.wxHORIZONTAL);
    cont_sizer:Add(but_sizer, 0,  wx.wxALL, 5);
	local saveButton = wx.wxButton( this, self.ID_SAVE_BUTTON, "Save")
	local cancelButton = wx.wxButton( this, self.ID_CANCEL_BUTTON, "Cancel")
	local resetmidiButton = wx.wxButton( this, self.ID_RESET_MIDI_BUTTON, "Reset MIDI")
	but_sizer:Add( saveButton, 0, wx.wxALL, 3 )
	but_sizer:Add( cancelButton, 0,wx.wxALL, 3 )
	but_sizer:Add( resetmidiButton, 0,wx.wxALL, 3 )
    this:SetSizer(cont_sizer);
    cont_sizer:SetSizeHints(this);
	this:Connect(self.ID_SC_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			local path=self:FindSC()
			if path then
				scTC:SetValue(path)
			end
		end)
	this:Connect(self.ID_LILY_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			local path=self:FindLILY()
			if path then
				lilyTC:SetValue(path)
			end
		end)
	this:Connect(self.ID_SYNTHPATH_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			local path=self:FindSynthPath("Find synthdef path",Settings.options.SC_SYNTHDEF_PATH)
			if path then
				if string.sub(path,-1)~=path_sep then path=path..path_sep end 
				synthTC:SetValue(path)
			end
		end)
	local function set_base(TC,option,oldbase,newbase)
	
		--local orig = TC:GetValue()
		local orig = Settings.options[option]
		orig = orig:gsub(oldbase,newbase)
		TC:SetValue(orig)
	end
	this:Connect(self.ID_SCBASEAPPLY_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			local oldbase = Settings.options.basepath
			local newbase = baseTC:GetValue(path)
			
			-- modify TCs
			set_base(synthTC,"SC_SYNTHDEF_PATH",oldbase,newbase)
			set_base(scTC,"SCpath",oldbase,newbase)
			for i=0,pluginTC:GetCount()-1 do
				local orig = Settings.options.SC_PLUGIN_PATH[i+1]
				--local orig = pluginTC:GetString(i)
				orig = orig:gsub(oldbase,newbase)
				pluginTC:SetString(i,orig)
			end
		end)
	this:Connect(self.ID_SCBASE_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			local oldbase = Settings.options.basepath
			local path=self:FindSynthPath("Find basepath",Settings.options.basepath)
			if path then
				if string.sub(path,-1)~=path_sep then path=path..path_sep end 
				baseTC:SetValue(path)
			end
		end)
	this:Connect(self.ID_PLUGINS_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			local path=self:FindSynthPath("Find plugins",Settings.options.basepath)
			if path then
				--if string.sub(path,-1)~="\\" then path=path.."\\" end 
				pluginTC:Append(path)
			end
		end)
	this:Connect(self.ID_PLUGINS_DELETE_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			local sel=pluginTC:GetSelection()
			--print("delete ",sel," ",wxNOT_FOUND)
			if sel~=-1 then
				pluginTC:Delete(sel)
			end
		end)	
	this:Connect(self.ID_CANCEL_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event) this:Close() end)
	local function GetMidiOptions(self)
		self.options.midiout={}
		for i=1,midioutCHLB:GetCount() do
			if midioutCHLB:IsChecked(i-1) then
				self.MIDIdev.out[i].check=true
				self.options.midiout[self.MIDIdev.out[i].name]=true
			else
				self.MIDIdev.out[i].check=false
				self.options.midiout[self.MIDIdev.out[i].name]=false
			end
		end
		self.options.midiin={}
		for i=1,midiinCHLB:GetCount() do
			if midiinCHLB:IsChecked(i-1) then
				self.MIDIdev.inp[i].check=true
				self.options.midiin[self.MIDIdev.inp[i].name]=true
			else
				self.MIDIdev.inp[i].check=false
				self.options.midiin[self.MIDIdev.inp[i].name]=false
			end
		end
	end
	
	this:Connect(self.ID_RESET_MIDI_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			GetMidiOptions(self)
			--linda:send("exit_midi_thread",1)
			--if midilane.status == "running" or midilane.status == "waiting" then
				--pmidi.exit_midi_thread()	
			--end
			--thread_print("cancel midilane ",midilane:cancel(0.2))
			MidiClose()
			--thread_print(Settings.options.midiin,Settings.options.midiout,lanes,scriptlinda,midilinda)
			--midilane=pmidi.gen(Settings.options.midiin,Settings.options.midiout,lanes,scriptlinda,midilinda,
			--{print=thread_print,
			--prerror=thread_error_print,
			--prtable=prtable,
			--idlelinda = idlelinda})
			MidiOpen(self.options)
			--lanes.timer( midilinda, "wait", 1, 0 )	--wait a second
			--local key,val=midilinda:receive("wait") 
			--thread_print("status",midilane.status)
			--checkend(midilane)
			--assert(midilane,"midilane could not be created")
		end)
	local function strip(cad)
		return cad:gsub("^%s*(.-)%s*$","%1") --remove initial and final spaces
	end
	this:Connect(self.ID_SAVE_BUTTON, wx.wxEVT_COMMAND_BUTTON_CLICKED,
		function(event)
			GetMidiOptions(self)
			self.options.SCpath=scTC:GetValue()
			self.options.basepath=baseTC:GetValue()
			self.options.LILYpath=strip(lilyTC:GetValue())
			self.options.SC_SYNTHDEF_PATH=synthTC:GetValue()
			
			self.options.SC_PLUGIN_PATH={}
			for i=0,pluginTC:GetCount()-1 do
					self.options.SC_PLUGIN_PATH[i+1]=pluginTC:GetString(i)
			end
			self.options.SC_UDP_PORT=udpTC:GetValue()
			self.options.SC_BUFFER_SIZE= bsizeTC:GetValue()
			self.options.SC_SAMPLERATE= samprTC:GetValue()
            self.options.SC_SYSTEM_CLOCK = useclockC:IsChecked() and 1 or 0
			self.options.SC_USE_TCP = useTCP:IsChecked() and 1 or 0
			self.options.SC_AUDIO_DEVICE=Au_Dev_TC:GetValue()
			self.options.SC_NOUTS = tonumber(noutCH:GetValue())
			self.options.SC_NINS = tonumber(ninCH:GetValue())
			--prtable(self.MIDIdev)
			self:ConfigSave(file_settings)
			this:Close() 
		end)
	return self;
end
