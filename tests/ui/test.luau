local F = require("../../src/StarterPlayerScripts/Ui/Format")
local G = require("../../src/StarterPlayerScripts/Ui/Goal")
local fails = 0
local function eq(a, b, n) a = (a:gsub("\u{00A0}", " ")); if a ~= b then fails += 1; print("FAIL", n, a, "expected", b) end end
for _, c in {{0,"0"},{0.9,"0"},{950,"950"},{999.9,"999"},{1000,"1 k"},{1200,"1,2 k"},{1299,"1,2 k"},{15000,"15 k"},{99999,"99,9 k"},{123456,"123 k"},{999999,"999 k"},{3400000,"3,4 M"},{2.5e9,"2,5 Md"},{-5,"0"}} do eq(F.compact(c[1]), c[2], c[1]) end
eq(F.rate(0.5), "0,5", "rate"); eq(F.rate(71.5), "71,5", "rate2"); eq(F.rate(0), "0", "rate0")
eq(F.multiplier(1.3000000000000003), "×1,3", "m"); eq(F.multiplier(1), "×1", "m1"); eq(F.decimal(1.0), "1", "d")

local cat = { buildings = {{name="Manivelle",price=20},{name="Planches",price=60}}, pickaxes = {{name="Bois",price=0},{name="Fer",price=120}},
  backpacks = {{name="Toile",price=0},{name="Cuir",price=150}}, crystalValues = {quartz=3} }
local function st(o)
  local s = {coins=0,rebirths=0,pickaxe=1,backpack=1,bag={},bagCount=0,bagCapacity=10,buildings=0,collector=0,multiplier=1,rebirthCost=50000}
  for k,v in o do s[k]=v end
  return s
end
local function kind(o, k, n) eq(G.select(st(o), cat).kind, k, n) end
kind({}, "mine", "new")
kind({bag={quartz=3},bagCount=3}, "mine", "some")
kind({bag={quartz=7},bagCount=7}, "sell", "enough")
kind({coins=20}, "build", "buy first")
kind({bag={quartz=10},bagCount=10}, "full", "full")
kind({coins=60,buildings=1}, "build", "second")
kind({coins=10,buildings=1,collector=55}, "collect", "collect")
kind({coins=120,buildings=2}, "shop", "pick")
kind({coins=10,buildings=2,bag={quartz=50},bagCount=50,bagCapacity=60}, "sell", "sellfor")
kind({coins=50000,buildings=2}, "rebirth", "rb")
kind({coins=5,buildings=2,pickaxe=2,backpack=2}, "rebirth", "allbought")
kind({rebirths=1,rebirthCost=100000}, "build", "after rebirth")
kind({depthRecord=0}, "abyss", "first goal")
kind({depthRecord=0,bag={quartz=10},bagCount=10}, "full", "full before first goal")
kind({depthRecord=3,bag={quartz=10},bagCount=10}, "full", "full after abyss")
kind({depthRecord=3}, "mine", "guide kept")
kind({depthRecord=3,coins=120,buildings=1}, "shop", "upgrade pickaxe")
kind({depthRecord=3,coins=10,buildings=2}, "abyss", "beat record")
kind({depthRecord=3,coins=10,buildings=1,collector=55}, "collect", "collect with record")
kind({depthRecord=3,coins=50000,buildings=2}, "rebirth", "rebirth with record")
print(G.select(st({buildings=1}), cat).text)
print(fails == 0 and "OK" or ("FAILS " .. fails))
