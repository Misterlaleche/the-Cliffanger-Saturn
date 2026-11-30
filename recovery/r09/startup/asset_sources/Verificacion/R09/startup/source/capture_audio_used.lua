local root=assert(os.getenv("ER_STARTUP_CAPTURE"))
local m=manager.machine
local frame=0
local log=assert(io.open(root.."/commands.tsv","w"))
log:write("frame\tseconds\tcommand\n")
local tap=m.devices[":audiocpu"].spaces.program:install_read_tap(0x140000,0x140000,"startup_audio",function(_,cmd)
log:write(string.format("%d\t%.12f\t%02x\n",frame,m.time:as_double(),cmd))
end)
emu.register_frame_done(function()
assert(tap)
frame=frame+1
if frame==2433 then log:close();m:exit() end
end,"frame")
