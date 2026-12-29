

--PlotEnv(Env({0,1,2,1,0},0.1,-4),0.4)
--[[
local dura = 0.05
local tt = 0.25
local t = {0,-1,-1,0,1,1,0,0}
local times = {tt,dura,tt,tt,dura,tt,0}
PlotEnv(Env(t,times,"lin",6,0),5)
--]]
	local f = {1,1,0,0,0}
	local tf = {0,0.1,3,0}
	PlotEnv(Env(f,tf,"lin",3,0),5)



