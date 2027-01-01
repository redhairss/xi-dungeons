-- luajit tests/run.lua SERVER : all the offline tests
local bad = 0
for _, name in ipairs({ 'shop', 'travel', 'tiers', 'behind', 'forms' }) do
    local ok = os.execute(string.format('luajit tests/%s.lua "%s" > /dev/null', name, arg[1])) -- (a number or true, by version of Lua)
    if ok ~= 0 and ok ~= true then bad = bad + 1; print('FAILED: ' .. name) end
end
print(bad == 0 and 'ALL PASSED' or bad .. ' failed'); os.exit(bad == 0 and 0 or 1)
