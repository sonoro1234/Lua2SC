
require("sc.synthdefSCgui")


faderExcessDb=3
faderBaseLog=(1/0.5)^(1/18) -- 1.05946
function db2faderPos(val,excess)
	excess = excess or faderExcessDb
	return clip(faderBaseLog ^ (val - excess),0,1)
end
function faderPos2db(pos,excess)
	excess = excess or faderExcessDb
	return excess + math.log(pos)/math.log(faderBaseLog)
end
----------------------------------------------------
_GUIAUTOMATE=true
GUIControls={}

function vumet(parent,busoff,width,height)
	busoff = busoff or 0
	parent = parent or panelMixer
	local panelVUMETER=addPanel{type="flexi",cols=2,parent=parent}
	for i=1,2 do
		local newcontrol = {
						--name="vu "..i,
						panel=panelVUMETER,
						value={0,0},
						typex="vumeter",
						vumeter="vumeter1b",
						busin=busoff+i-1,
						--label=0.00,
						halfdb=18,
						width = width,
						height = height,
						node = GetNode()
					}
		addControl(newcontrol)
	end
end

function _FreqScope(panel,scopesynth,busin,maxfreq,opt)
	scopesynth = scopesynth or "freqScopeLstLocal" 
	panel=panel or panelMasterV
	busin=busin or 0
	maxfreq = maxfreq or 22050
	opt = opt or {}
	return addControl{value={0,0}, typex="freqscope",width=512,height=400,miny=-1,maxy=1,busin=busin,node=GetNode(),scope=scopesynth,scopebufnum = GetBuffNum(),bins=opt.bins or 512,rate=opt.rate or 4,panel=panel,maxfreq=maxfreq}
end
function FreqScopeSt(panel,scopesynth,busin,maxfreq)
	busin = busin or 0
	table.insert(initCbCallbacks,function()_FreqScope(panel,scopesynth,busin,maxfreq)end)
	table.insert(initCbCallbacks,function()_FreqScope(panel,scopesynth,busin+1,maxfreq)end)
end
function FreqScope(panel,scopesynth,busin,maxfreq)
	--local args = {...}
	--table.insert(initCbCallbacks,function()_FreqScope(unpack(args))end)
	table.insert(initCbCallbacks,function() _FreqScope(panel,scopesynth,busin,maxfreq)end)
	--return _FreqScope(unpack(args))
	--return _FreqScope(panel,scopesynth,busin,maxfreq)
end

function _Scope(panel,scopesynth,busin)
	scopesynth = scopesynth or "scope_mn" 
	panel=panel or panelMasterV
	busin=busin or 0
	addControl{value={0,0}, typex="scope",width=512,height=200,miny=-1,maxy=1,busin=busin,node=GetNode(),scope=scopesynth,scopebufnum = GetBuffNum(),bins=441 * 2,rate=4,panel=panel}
end

function Scope(...)
	local args = {...}
	table.insert(initCbCallbacks,function()_Scope(unpack(args))end)
end
function ScopeSt(panel,scopesynth,busin)
	scopesynth = scopesynth or "scope_mn" 
	panel=panel or panelMasterV
	busin=busin or 0
	table.insert(initCbCallbacks,function()_Scope(panel,scopesynth,busin)end)
	table.insert(initCbCallbacks,function()_Scope(panel,scopesynth,busin+1)end)
end
function MIDIButton(value)
	local value = value or 40
	local panel =addPanel{type="vbox",parent=nil}
	local notetext = addControl{value=value, typex="text",name="midinote",label=0,panel=panel}
	local newcontrol = {value=0.9,min=0,max=2, typex="vslider",label=0,name="velocity",
			panel = panel,
			callback=function(value,str,c) 
					c:setLabel(string.format("%.2f",value),0)
			end}
	local notevel = addControl(newcontrol)
	addControl{value=0, typex="toggle",label=0,panel=panel,
			callback=function(value,str,c) 
					if value==1 then
						print(tonumber(notetext:val()))
						_midiEventCb(noteOn(tonumber(notetext:val()), 127*notevel.value, 0, 0))
					else
						_midiEventCb(noteOff(tonumber(notetext:val()),0, 0))
					end
			end}
end
--for OscEP
function SliderControl(name,min,max,val)
	local min = min or 0
	local max = max or 1
	local name = name or ""
	local newcontrol = {value =val or min, min=min,max=max, typex="vslider", label=0, name=name, panel = MainUpPanel,
			callback=function(value,str,c) 
					c:setLabel(string.format("%.2f",value),0)
			end}
	local elcontrol= addControl(newcontrol)
	return FS(function() return elcontrol.value end,-1)
end


--GUIOPENED=false

-- only creates first time called (to be used in script from ER for example)
function SetMainPanel()
	MainPanel = MainPanel or addPanel{type="vbox",noname="main panel"}
	MainUpPanel = MainUpPanel or addPanel{type="hbox",parent = MainPanel, noname = "main_up"}
	MainDownPanel = MainDownPanel or addPanel{type="hbox",parent = MainPanel, noname = "main_down"}
	panelMixer = panelMixer or addPanel{type="hbox",parent=MainDownPanel}
	MainRightPanel = MainRightPanel or addPanel{type="vbox",parent = MainDownPanel, noname = "main_right"}
end
-- getkeywords would get crazy for guiAddPanel, so better call it on init
-- SetMainPanel()
local function pan2gui(val)
	return linearmap(1,-1,1,0,val)
end
local function gui2pan(val)
	return linearmap(1,0,1,-1,val)
end
local function openchannels(SDefAutoGuis, panelMixer)
	if #GUIPlayers >0 then
		--paneles
		-- for i=1, #GUIPlayers do
			-- addPanel{tag=i,type="vbox"}
		-- end
		--local panelMixer=addPanel{type="hbox",cols=#GUIPlayers,parent=MainPanel}
		local panelcanales=addPanel{type="flexi",cols=#GUIPlayers,parent=panelMixer}
		--local panelcanales=addPanel{type="gridbag",cols=#GUIPlayers,parent=panelMixer}
		--onoff={}
		for i,player in ipairs(GUIPlayers) do 
			if player.isOscEP then
				local newcontrol = {
					panel=panelcanales, --panelcanales[i],
					value=player.channel.params.unmute or 1,
					variable={"unmute"},
					autogui = {node=player.channel.node,group=player.channel.group,param="unmute",name=player.name.."_unmute"},
					type=GUITypes.onOffButton,
					label=player.name or i,
					FormatLabel=function() return player.name or i end,
					callback=function(value,str,c) 
							--print("callback unmute ",player.channel.name," valor ",value)
							player.channel.params.unmute = value;
							player.channel:SendParam("unmute") 
						end
						--,notify={player.channel}
				}
				GUIControls[#GUIControls +1] = addControl(newcontrol)
				player.channel:RegisterControl(GUIControls[#GUIControls])
			end
		end
		--volumenes={}

		for i,player in ipairs(GUIPlayers) do
			if player.isOscEP then
				local newcontrol = {
					name="vol.",
					panel=panelcanales, --i,
					value=db2faderPos(amp2db(player.channel.params.level or 1)),
					variable={"level"},
					autogui = {node=player.channel.node,group=player.channel.group,param="level",name=player.name.."_vol"},
					type=GUITypes.vSlider,
					label=string.format("%.2f",amp2db(player.channel.params.level or 1)),
					Gui2Value=function(val) return db2amp(faderPos2db(val)) end,
					Value2Gui=function(val) return db2faderPos(amp2db(val)) end,
					FormatLabel=function(val) return string.format("%.2f",amp2db(val)) end,
					--callback=function(value,str,c) 
							--print("callback volumen ",player.channel.name," valor ",value," tag ",c.tag)
							--player.channel.params.level = value
							--player.channel:SendParam("level")
						--end
						notify={player.channel}
				}
                local cont=addControl(newcontrol)
				GUIControls[#GUIControls +1] = cont
				player.channel:RegisterControl(cont)
			end
		end
		--pans={}
		
		for i,player in ipairs(GUIPlayers) do
			if player.isOscEP then
				local newcontrol = {
					name="pan.",
					panel=panelcanales, --i,
					value=player.channel.params.pan or 0,
					variable={"pan"},
					autogui = {node=player.channel.node,group=player.channel.group,param="pan",name=player.name.."_pan"},
					--width = 40,
					--height = 30,
					type=GUITypes.knob, --GUITypes.hSlider,
					label=string.format("%.2f",player.channel.params.pan or 0),
					Gui2Value=function(val) return gui2pan(val) end,
					Value2Gui=function(val) return pan2gui(val) end,
					FormatLabel=function(val) return string.format("%.2f",val) end,
					--callback=function(value,str,c) 
							--print("callback volumen ",player.channel.name," valor ",value," tag ",c.tag)
							--player.channel.params.level = value
							--player.channel:SendParam("level")
						--end
						notify={player.channel}
				}
                local cont=addControl(newcontrol)
				GUIControls[#GUIControls +1] = cont
				player.channel:RegisterControl(cont)
			end
		end

		--sends={}
		for i2,fx in ipairs(Effects) do
		for i,player in ipairs(GUIPlayers) do
			--sends[i]={}
			if player.isOscEP then
				--for i2,fx in ipairs(Effects) do
					local newcontrol = {
						name=fx.name,
						panel=panelcanales, --i,
						--value=db2faderPos(amp2db(GUIPlayers[i].envios[i2].level)),
						value = GUIPlayers[i].envios[i2].level,
						variable={"level"},
						autogui = {node=player.envios[i2].node,group=player.envios[i2].group,param="level",name=player.name.."_sendfx"},
						type=GUITypes.knob,--GUITypes.hSlider ,--GUITypes.knob,
						label=string.format("%.2f",amp2db(GUIPlayers[i].envios[i2].level)),
                        Gui2Value=function(val) return db2amp(faderPos2db(val)) end,
                        Value2Gui=function(val) return db2faderPos(amp2db(val)) end,
                        FormatLabel=function(val) return string.format("%.2f",amp2db(val)) end,
						callback=function(value,str,c)
							--print("callback send",value)
							--error("bla bla")
                                player.envios[i2].level=value
                                player:SendLevel(i2,value) 
                            end,
						--notify={player.envios[i2]}
					}
					local cont = addControl(newcontrol)
					GUIControls[#GUIControls +1] = cont
					player.envios[i2].control = cont
				--end
			end
		end
		end
		--inserts={}
		for i,player in ipairs(GUIPlayers) do
			panelInserts=addPanel{type="vbox",parent=panelcanales}
			if player.isOscEP then
				for i2,insert in ipairs(player._inserts) do
					panelInsertsOne=addPanel{type="collapse",name=insert.name,parent=panelInserts}
					--print("insert:",insert,insert.name,insert.params)
					assert(insert.node and insert.group)
					local Sgui = openSynthdefGui(insert,panelInsertsOne,true,insert.usetext,1)
					SDefAutoGuis[#SDefAutoGuis+1] = {Sgui=Sgui,group=insert.group,node=insert.node,insert=insert}
				end
			end
		end	
	end
end

local function openchannelsGRID(SDefAutoGuis, panelMixer)
	if #GUIPlayers >0 then
		--paneles

		local halfPos =  0 -- math.floor(#GUIPlayers/2)
		local halfSpan = #GUIPlayers --- halfPos
		local panelcanales=addPanel{type="gridbag",parent=panelMixer}

		

		local row = 0
		-- solo
		local SOLORESTORE
		local SOLOcontrols  = {}
		local SOLOon = {}
		local function SOLOdo()
			for j,v in ipairs(OSCEPPlayers) do
				if SOLOon[j] then
					v.channel.params.unmute = 1
				else
					v.channel.params.unmute = 0
				end
				v.channel:SendParam("unmute")
			end
		end
		for i,player in ipairs(OSCEPPlayers) do 
			SOLOcontrols[i] = Toggle("solo",function(val) 
				--print("solo",player.name,val)
				-- save unmute vals
				if val==1 then
					print("solo",player.name,val)
					SOLOon[i] = true
					if not SOLORESTORE then
						SOLORESTORE = {}
						for j,pl in ipairs(OSCEPPlayers) do 
							SOLORESTORE[j]= pl.channel.params.unmute 
						end
					end
					SOLOdo()

				else
					print("unsolo",player.name,val)
					SOLOon[i] = nil
					if not next(SOLOon) then
						print"SOLORESTORE"
						for j,pl in ipairs(OSCEPPlayers) do
							pl.channel.params.unmute = SOLORESTORE[j]
							pl.channel:SendParam("unmute") 
						end
						SOLORESTORE = nil
					else
						SOLOdo()
					end
				end
				-- for j,ctl in ipairs(SOLOcontrols) do 
					-- if i~=j then ctl:val(0,false) end
				-- end
			end, true,{panel = panelcanales, pos={row,i-1}})
		end
		-- unmute
		row = row + 1
		for i,player in ipairs(GUIPlayers) do 
			if player.isOscEP then
				local newcontrol = {
					panel=panelcanales, --panelcanales[i],
					pos =  {row,i-1},
					value=player.channel.params.unmute or 1,
					variable={"unmute"},
					autogui = {node=player.channel.node,group=player.channel.group,param="unmute",name=player.name.."_unmute"},
					type=GUITypes.onOffButton,
					label=player.name or i,
					FormatLabel=function() return player.name or i end,
					callback=function(value,str,c) 
							--print("callback unmute ",player.channel.name," valor ",value)
							player.channel.params.unmute = value;
							player.channel:SendParam("unmute") 
						end
						--,notify={player.channel}
				}
				GUIControls[#GUIControls +1] = addControl(newcontrol)
				player.channel:RegisterControl(GUIControls[#GUIControls])
			end
		end
		row = row + 1
		--volumenes={}
		--addControl{typex="label", label="levels",panel=panelcanales, pos={row,halfPos},span={1,halfSpan}}
		for i,player in ipairs(GUIPlayers) do
			local panel = addPanel{type="hbox",parent=panelcanales,pos={row,i-1}}
			vumet(panel,player.channel.busin,8,100)
		end
		row = row + 1
		for i,player in ipairs(GUIPlayers) do
			if player.isOscEP then
				local newcontrol = {
					--name="vol.",
					panel=panelcanales, --i,
					pos = {row,i-1},
					value=db2faderPos(amp2db(player.channel.params.level or 1)),
					variable={"level"},
					autogui = {node=player.channel.node,group=player.channel.group,param="level",name=player.name.."_vol"},
					type=GUITypes.vSlider,
					label=string.format("%.2f",amp2db(player.channel.params.level or 1)),
					Gui2Value=function(val) return db2amp(faderPos2db(val)) end,
					Value2Gui=function(val) return db2faderPos(amp2db(val)) end,
					FormatLabel=function(val) return string.format("%.2f",amp2db(val)) end,
					--callback=function(value,str,c) 
							--print("callback volumen ",player.channel.name," valor ",value," tag ",c.tag)
							--player.channel.params.level = value
							--player.channel:SendParam("level")
						--end
						notify={player.channel}
				}
                local cont=addControl(newcontrol)
				GUIControls[#GUIControls +1] = cont
				player.channel:RegisterControl(cont)
			end
		end
		--pans={}
		row = row + 1
		addControl{typex="label", label="pans",panel=panelcanales, pos={row,halfPos},span={1,halfSpan}}
		row = row + 1
		for i,player in ipairs(GUIPlayers) do
			if player.isOscEP then
				local newcontrol = {
					--name="pan.",
					panel=panelcanales, --i,
					pos = {row,i-1},
					value=player.channel.params.pan or 0,
					variable={"pan"},
					autogui = {node=player.channel.node,group=player.channel.group,param="pan",name=player.name.."_pan"},
					--width = 40,
					--height = 30,
					type=GUITypes.knob, --GUITypes.hSlider,
					label=string.format("%.2f",player.channel.params.pan or 0),
					Gui2Value=function(val) return gui2pan(val) end,
					Value2Gui=function(val) return pan2gui(val) end,
					FormatLabel=function(val) return string.format("%.2f",val) end,
					--callback=function(value,str,c) 
							--print("callback volumen ",player.channel.name," valor ",value," tag ",c.tag)
							--player.channel.params.level = value
							--player.channel:SendParam("level")
						--end
						notify={player.channel}
				}
                local cont=addControl(newcontrol)
				GUIControls[#GUIControls +1] = cont
				player.channel:RegisterControl(cont)
			end
		end

		--sends={}

		for i2,fx in ipairs(Effects) do
		row = row + 1
		addControl{typex="label", label=fx.name.." send",panel=panelcanales, pos={row,halfPos},span={1,halfSpan}}
		row = row + 1
		for i,player in ipairs(GUIPlayers) do
			--sends[i]={}
			if player.isOscEP then
				--for i2,fx in ipairs(Effects) do
					local newcontrol = {
						--name=fx.name,
						panel=panelcanales, --i,
						pos = {row,i-1},
						--value=db2faderPos(amp2db(GUIPlayers[i].envios[i2].level)),
						value = GUIPlayers[i].envios[i2].level,
						variable={"level"},
						autogui = {node=player.envios[i2].node,group=player.envios[i2].group,param="level",name=player.name.."_sendfx"},
						type=GUITypes.knob,--GUITypes.hSlider ,--GUITypes.knob,
						label=string.format("%.2f",amp2db(GUIPlayers[i].envios[i2].level)),
                        Gui2Value=function(val) return db2amp(faderPos2db(val)) end,
                        Value2Gui=function(val) return db2faderPos(amp2db(val)) end,
                        FormatLabel=function(val) return string.format("%.2f",amp2db(val)) end,
						callback=function(value,str,c)
							--print("callback send",value)
							--error("bla bla")
                                player.envios[i2].level=value
                                player:SendLevel(i2,value) 
                            end,
						--notify={player.envios[i2]}
					}
					local cont = addControl(newcontrol)
					GUIControls[#GUIControls +1] = cont
					player.envios[i2].control = cont
				--end
			end
		end
		end
		--inserts={}
		row = row + 1
		addControl{typex="label", label="inserts",panel=panelcanales, pos={row,halfPos},span={1,halfSpan}}
		row = row + 1
		for i,player in ipairs(GUIPlayers) do
			panelInserts=addPanel{type="vbox",parent=panelcanales, pos = {row,i-1}}
			if player.isOscEP then
				for i2,insert in ipairs(player._inserts) do
					panelInsertsOne=addPanel{type="collapse",name=insert.name,parent=panelInserts}
					--print("insert:",insert,insert.name,insert.params)
					assert(insert.node and insert.group)
					local Sgui = openSynthdefGui(insert,panelInsertsOne,true,insert.usetext,1)
					SDefAutoGuis[#SDefAutoGuis+1] = {Sgui=Sgui,group=insert.group,node=insert.node,insert=insert}
				end
			end
		end	
	end
end

function opengui()
	print("opengui\n")
	if DONT_OPENGUI then return end
	
	--prtable("guiPanelTable",gui.guiPanelTable)
	----------------------------------------------

	
	SetMainPanel()
	--local panelMixer=addPanel{type="hbox",parent=MainPanel}
	local SDefAutoGuis = {}
	GUIPlayers= GUIPlayers or OSCPlayers
	
	--openchannels(SDefAutoGuis, panelMixer)
	openchannelsGRID(SDefAutoGuis, panelMixer)
	--fx={}
	---[[
	if #Effects > 0 then
	panelfxS=MainRightPanel --addPanel{type="hbox",name="Effects",parent=panelMixer}
	for i,fx in ipairs(Effects) do
		panelfx=addPanel{type="hbox",name=fx.name,parent=panelfxS}
		panelVolfx=addPanel{type="vbox",parent=panelfx}
		local newcontrol = {
			name="vol.",
			panel=panelVolfx,
			value=db2faderPos(amp2db(fx.channel.params.level or 1)),
			variable={"level"},
			autogui = {node = fx.channel.node,group = fx.channel.group, param = "level"},
			type=GUITypes.vSlider,
			label=string.format("%.2f",amp2db(fx.channel.params.level or 1)),
			Gui2Value=function(val) return db2amp(faderPos2db(val)) end,
			Value2Gui=function(val) return db2faderPos(amp2db(val)) end,
            FormatLabel=function(val) return string.format("%.2f",amp2db(val)) end,
			--callback=function(value,str,c)
					--fx.channel.params.level =value
					--fx.channel:SendParam("level")   
				--end
			notify={fx.channel}
		}
		local cont=addControl(newcontrol)
		GUIControls[#GUIControls +1] = cont
		fx.channel:RegisterControl(cont)
		
		panelParamfx=addPanel{type="flexi",cols=3,parent=panelfx}
		
		local Sgui = openSynthdefGui(fx,panelParamfx,true,false,3)
		SDefAutoGuis[#SDefAutoGuis+1] = {Sgui=Sgui,group=fx.group,node=fx.node}
	end
	end
	--]]
	-------master
	panelMasterV=addPanel{type="vbox",name="Master",parent=panelMixer}
	panelMaster=addPanel{type="hbox",parent=panelMasterV}
	--prtable(Master)
	local newcontrol = {
				name="vol.",
				panel=panelMaster, --i,
				value=db2faderPos(amp2db(Master.params.level or 1),6),
				autogui = {node = Master.node, group= Master.group, param = "level", name = "master level"},
				variable={"level"},
				type=GUITypes.vSlider,
				label=string.format("%.2f",amp2db(Master.params.level or 1)),
				Gui2Value=function(val) return db2amp(faderPos2db(val,6)) end,
				Value2Gui=function(val) return db2faderPos(amp2db(val),6) end,
				FormatLabel=function(val) return string.format("%.2f",amp2db(val)) end,
				--callback=function(value,str,c) 
						--print("callback volumen ",player.channel.name," valor ",value," tag ",c.tag)
						--player.channel.params.level = value
						--player.channel:SendParam("level")
					--end
				notify={Master}
			}
            local cont=addControl(newcontrol)
			GUIControls[#GUIControls +1] = cont
			Master:RegisterControl(cont)
			-- master inserts
			
			for _,insert in ipairs(Master._inserts) do
				panelInsertMaster = addPanel{type = "hbox",name = insert.name,parent = panelMaster}
				--panelInsertMaster2=addPanel{type="flexi",name=insert.name,parent=panelInsertMaster}
				print("Master insert:",insert.name)
				openSynthdefGui(insert,panelInsertMaster,true,false,3)
			end

	vumet(panelMaster)
	---FreqScopes
	for i,player in ipairs(GUIPlayers) do
		if player.freqscope then
			local panelFs = addPanel{type="collapse",name=player.name,parent=panelMasterV}
			_FreqScope(panelFs,nil,player.channel.busin)
		end
	end
	
	-------------MidiToOssc
	print("Miditooscgui beguin")
	for i=0,15 do
		if MidiToOsc and MidiToOsc.vars[i] then
			print("Miditooscgui",i)
			--volumen
			local player = MidiToOsc.vars[i]
			local panel = addPanel{type="vbox",parent=player.panelInst}  -- guiPanelTable[player.panelInst].parent

			local newcontrol = {
				name="vol.",
				panel=panel,
				value=db2faderPos(amp2db(player.channel.params.level or 1)),
				variable={"level"},
				type=GUITypes.vSlider,
				label=string.format("%.2f",amp2db(player.channel.params.level or 1)),
				Gui2Value=function(val) return db2amp(faderPos2db(val)) end,
				Value2Gui=function(val) return db2faderPos(amp2db(val)) end,
				FormatLabel=function(val) return string.format("%.2f",amp2db(val)) end,
				--callback=function(value,str,c) 
						--print("callback volumen ",player.channel.name," valor ",value," tag ",c.tag)
						--player.channel.params.level = value
						--player.channel:SendParam("level")
					--end
					notify={player.channel}
			}
            local cont=addControl(newcontrol)
			GUIControls[#GUIControls +1] = cont
			player.channel:RegisterControl(cont)
			--pans
			local newcontrol = {
					name="pan.",
					panel=panel, 
					value=player.channel.params.pan or 0,
					variable={"pan"},
					type=GUITypes.knob, --GUITypes.hSlider,
					label=string.format("%.2f",player.channel.params.pan or 0),
					Gui2Value=function(val) return gui2pan(val) end,
					Value2Gui=function(val) return pan2gui(val) end,
					FormatLabel=function(val) return string.format("%.2f",val) end,
					--callback=function(value,str,c) 
							--print("callback volumen ",player.channel.name," valor ",value," tag ",c.tag)
							--player.channel.params.level = value
							--player.channel:SendParam("level")
						--end
						notify={player.channel}
				}
                local cont=addControl(newcontrol)
				GUIControls[#GUIControls +1] = cont
				player.channel:RegisterControl(cont)
			--sends
			for i2,fx in ipairs(Effects) do
					local newcontrol = {
						name=fx.name,
						panel=panel, 
						--value=db2faderPos(amp2db(GUIPlayers[i].envios[i2].level)),
						value=player.envios[i2].level,
						variable={"level"},
						type=GUITypes.knob,--GUITypes.hSlider ,--GUITypes.knob,
						--label=string.format("%.2f",amp2db(GUIPlayers[i].envios[i2].level)),
                        Gui2Value=function(val) return db2amp(faderPos2db(val)) end,
                        Value2Gui=function(val) return db2faderPos(amp2db(val)) end,
                        FormatLabel=function(val) return string.format("%.2f",amp2db(val)) end,
						callback=function(value,str,c)
							--print("callback send",value)
							--error("bla bla")
                                player.envios[i2].level=value
                                player:SendLevel(i2,value) 
                            end,
						--notify={player.envios[i2]}
					}
					local cont = addControl(newcontrol)
					GUIControls[#GUIControls +1] = cont
					player.envios[i2].control = cont
				end
			--midi player inserts={}

			panelInserts=addPanel{type="vbox",parent=panel}
			--if player.isOscEP then
			for i2,insert in ipairs(player._inserts) do
				panelInsertsOne=addPanel{type="collapse",name=insert.name,parent=panelInserts}
				print("midi pl insert:",insert.name)
				openSynthdefGui(insert,panelInsertsOne,true,false,1)
			end
			--end

		------
		end
	end
	--------------
	guiUpdate()

	---------- autogui ---------------------------------------
	----------------------------------------------------------
---[[
	if DOAUTOGUI==nil then DOAUTOGUI = true end
	local up_time = 0.1
--[=[
	-- first SDefAutoGuis
	for i,ag in ipairs(SDefAutoGuis) do
		--prtable("update for",ag.insert.name,ag.insert.params)
		if DOAUTOGUI then
			if not (ag.group and ag.node) then
			prerror(ag.group, ag.node,ag.Sgui.name)
			error"non inited"
			--prtable(ag.Sgui)
			end
			--assert(ag.group and ag.node)
			ag.Sgui.update(up_time,ag.group,ag.node)
		end
	end

	-- then players
	local auto_nodes = {}
	local nodes_group = {}
	for i,ctl in ipairs(GUIControls) do
		--prtable(ctl)
		if ctl.autogui then
			--prtable(ctl.autogui)
			assert(ctl.autogui.node and ctl.autogui.group)
			nodes_group[ctl.autogui.node] = ctl.autogui.group
			auto_nodes[ctl.autogui.node] = auto_nodes[ctl.autogui.node] or {}
			auto_nodes[ctl.autogui.node][ctl.autogui.param] = ctl
		end
	end
	local Q = require"sc.queryTree"

	local function get_ctl(params)
		return function(syn)
			for k,ctl in pairs(params) do
				--print(syn.name,k,ctl.autogui.name,syn.mapped[k], syn.params[k] )
				local val = syn.mapped[k] or syn.params[k]
				if val then
					ctl:val(syn.mapped[k] or syn.params[k], false )
				else
					prerror(k,"param not found in",syn.name)
				end
			end
		end
	end
	
	local function update_controls()
		for node,params in pairs(auto_nodes) do
			Q.querySynthValues(node,get_ctl(params),nodes_group[node])
		end
		if DOAUTOGUI then
			QueueAction(up_time,{update_controls})
		end
	end
	if DOAUTOGUI then
	QueueAction(up_time,{update_controls})
	end
	--prtable("guiPanelTable2",gui.guiPanelTable)
--]=]

	-- first players

	local grouped_nodes = {}
	for i,ctl in ipairs(GUIControls) do
		--prtable(ctl)
		if ctl.autogui then
			--prtable(ctl.autogui)
			assert(ctl.autogui.node and ctl.autogui.group)
			grouped_nodes[ctl.autogui.group] = grouped_nodes[ctl.autogui.group] or {}
			local auto = grouped_nodes[ctl.autogui.group]
			auto[ctl.autogui.node] = auto[ctl.autogui.node] or {}
			auto[ctl.autogui.node][ctl.autogui.param] = ctl
		end
	end
	
	-- then SDefAutoGuis
	for i,ag in ipairs(SDefAutoGuis) do
		grouped_nodes[ag.group] = grouped_nodes[ag.group] or {}
		local auto = grouped_nodes[ag.group]
		auto[ag.node] = ag.Sgui.update_action()
	end
	
	local Q = require"sc.queryTree"

	local function action(syn, node, group)
		local params = grouped_nodes[group][node]
		if type(params)=="function" then --SDefAutoGuis
			--prerror("SDefAutoGuis",syn.name)
			params(syn)
		else
			for k,ctl in pairs(params) do
				--print(syn.name,k,ctl.autogui.name,syn.mapped[k], syn.params[k] )
				local val = syn.mapped[k] or syn.params[k]
				if val then
					ctl:val(syn.mapped[k] or syn.params[k], false )
				else
					prerror(k,"param not found in",syn.name)
				end
			end
		end
	end
	
	local function update_controls()
		for group,autonodes in pairs(grouped_nodes) do
			local nodes = {}
			for node,params in pairs(autonodes) do
				table.insert(nodes,node)
			end
			Q.queryGroupedSynthValues(nodes,action,group)
		end
		if DOAUTOGUI then
			QueueAction(up_time,{update_controls})
		end
	end
	if DOAUTOGUI then
	QueueAction(up_time,{update_controls})
	end
	--prtable("guiPanelTable2",gui.guiPanelTable)
--]]
end

table.insert(initCbCallbacks,opengui)
