-- Regression: the fast watcher must receive the configured bounded hold.
-- This exercises the production publish path, not synthetic fast-state input.
package.path=(os.getenv('PG_SOURCE') or '/src')..'/package/root/usr/lib/?.lua;'..package.path
local ok,json=pcall(require,'luci.jsonc')
if not ok then
    local cjson=require 'cjson'
    json={parse=cjson.decode,stringify=cjson.encode}
    package.loaded['luci.jsonc']=json
end
local core=require 'proxy-guard.core'
for _,name in ipairs({'proxy-guard.settings','proxy-guard.passwall-path','proxy-guard.journal'}) do
    package.loaded[name]={}
end
package.loaded['proxy-guard.clients']={
    resolve=function(client)
        return {client=client or 'passwall',requested=client or 'passwall',available=true,
            socks_port=1070,installed={},required={},checks={},dns_mode='dnsmasq'}
    end,
    profile_matches=function() return false end,
    bind=function(c) return c end
}
package.loaded['proxy-guard.extensions']={
    heartbeat_state=function() return {} end,
    api_summary=function() return {} end
}
local worker=require 'proxy-guard.worker'
local publish
for i=1,100 do
    local name,value=debug.getupvalue(worker.tick,i)
    if not name then break end
    if name=='publish' then publish=value;break end
end
assert(publish,'worker.tick publish upvalue is available')
local captured
local replaced=false
for i=1,100 do
    local name=debug.getupvalue(publish,i)
    if not name then break end
    if name=='write' then
        assert(debug.setupvalue(publish,i,function(path,content)
            if path=='/var/run/proxy-guard/status.json' then captured=json.parse(content) end
        end))
        replaced=true
        break
    end
end
assert(replaced,'publish write upvalue is replaceable')
local function published(raw)
    captured=nil
    local c=core.config(raw)
    local s={config_stamp='fast-config-test'}
    publish(c,s)
    assert(captured and captured.fast_config,'publish emitted status with fast_config')
    return captured.fast_config
end
local enabled=published({enabled='1',mode='monitor',fast_hold_enabled='1',fast_hold_seconds='37'})
assert(enabled.hold_enabled==true,'UCI/core opt-in reaches the fast watcher')
assert(enabled.hold_seconds==37,'configured hold duration reaches the fast watcher')
local disabled=published({enabled='1',mode='monitor'})
assert(disabled.hold_enabled==false,'bounded hold remains opt-in by default')
assert(disabled.hold_seconds==300,'default hold duration reaches the fast watcher')
local explicit=published({enabled='1',mode='monitor',fast_hold_enabled='0',fast_hold_seconds='45'})
assert(explicit.hold_enabled==false,'explicit opt-out is preserved')
assert(explicit.hold_seconds==45,'duration remains published while disabled')
local base=core.config({enabled='1',mode='guard',fast_hold_enabled='0',fast_hold_seconds='300'})
local tuned=core.config({enabled='1',mode='guard',fast_hold_enabled='1',fast_hold_seconds='37'})
assert(worker.policy_stamp(base,{})==worker.policy_stamp(tuned,{}),
    'bounded-hold tuning does not replace the firewall policy')
local direct_default=published({enabled='1',mode='guard',passwall_watch='1'})
assert(direct_default.passwall_direct_hold==false and direct_default.direct_hold==false,
    'direct-only outage hold remains opt-in')
local default_with_path=core.config({enabled='1',mode='guard',passwall_watch='1'})
default_with_path.passwall_path='dual'
captured=nil
publish(default_with_path,{config_stamp='fast-config-test'})
assert(captured and captured.fast_config.passwall_direct_hold==false and
    captured.fast_config.passwall_foreign_hold==false and captured.fast_config.direct_hold==false,
    'both hold options stay off by default even with a verified PassWall path')
captured=nil
local direct=core.config({enabled='1',mode='guard',passwall_watch='1',passwall_direct_hold='1'})
direct.passwall_path='dual'
publish(direct,{config_stamp='fast-config-test'})
assert(captured and captured.fast_config.passwall_direct_hold==true and captured.fast_config.direct_hold==true,
    'configured direct-only outage hold reaches the fast watcher with the PassWall path')
local foreign=core.config({enabled='1',mode='guard',passwall_watch='1',passwall_foreign_hold='1'})
foreign.passwall_path='dual'
captured=nil
publish(foreign,{config_stamp='fast-config-test'})
assert(captured and captured.fast_config.passwall_foreign_hold==true and captured.fast_config.direct_hold==true,
    'foreign-only hold publishes the domestic policy and arms the shared held-interface lease')
local foreign_off=core.config({enabled='1',mode='guard',passwall_watch='1',passwall_foreign_hold='0'})
foreign_off.passwall_path='dual'
assert(worker.policy_stamp(foreign,{})~=worker.policy_stamp(foreign_off,{}),
    'enabling the foreign list rebuilds the path policy so its ranges are loaded')
local foreign_no_path=core.config({enabled='1',mode='guard',passwall_watch='1',passwall_foreign_hold='1'})
assert(worker.policy_stamp(foreign,{})~=worker.policy_stamp(foreign_no_path,{}),
    'a foreign hold without a verified path differs from an installed path policy')
captured=nil
publish(foreign_no_path,{config_stamp='fast-config-test'})
assert(captured and captured.fast_config.direct_hold==false,
    'foreign-only hold never offers a bypass without a verified PassWall path')
local direct_off=core.config({enabled='1',mode='guard',passwall_watch='1',passwall_direct_hold='0'})
local direct_on=core.config({enabled='1',mode='guard',passwall_watch='1',passwall_direct_hold='1'})
direct_off.passwall_path='dual';direct_on.passwall_path='dual'
assert(worker.policy_stamp(direct_off,{})==worker.policy_stamp(direct_on,{}),
    'direct-only hold is observation-only once its inert structures are installed')
local policy_stamp_fn
for i=1,100 do
    local name,value=debug.getupvalue(worker.tick,i)
    if not name then break end
    if name=='policy_stamp' then policy_stamp_fn=value; break end
end
assert(policy_stamp_fn,'worker.policy_stamp upvalue is available')
local fingerprint_at,original_fingerprint
for i=1,100 do
    local name,value=debug.getupvalue(policy_stamp_fn,i)
    if not name then break end
    if name=='fingerprint' then fingerprint_at=i; original_fingerprint=value; break end
end
assert(fingerprint_at,'policy_stamp fingerprint upvalue is replaceable')
local inspected
assert(debug.setupvalue(policy_stamp_fn,fingerprint_at,function(policy)
    inspected=policy
    return original_fingerprint(policy)
end))
worker.policy_stamp(foreign,{})
assert(inspected and inspected.schema==4 and inspected.passwall_path_schema==3,
    'installed PassWall policy requires schema 4 and path schema 3')
worker.policy_stamp(foreign_no_path,{})
assert(inspected and inspected.schema==4 and inspected.passwall_path_schema==nil,
    'policy without a verified PassWall path does not require path schema 3')
assert(debug.setupvalue(policy_stamp_fn,fingerprint_at,original_fingerprint))
print('PASS fast-config publish wiring assertions')
