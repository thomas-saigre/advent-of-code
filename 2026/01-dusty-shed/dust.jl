using DataStructures
using OrderedCollections
ids = []
f = open("input.txt")
lines = readlines(f)
for e in lines
    append!(ids, parse(Int, e))
end
o = OrderedDict(counter(ids))
s = sort(o; byvalue=true)
part_I = s.keys[end]*s.keys[end-1]*s.keys[end-2]
println("I : ", part_I)
part_II = s.keys[begin]*s.keys[begin+1]*s.keys[begin+2]
println("II: ", part_II)