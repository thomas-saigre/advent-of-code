using Bijections

input = "yvrybrryrbobrovvbrbrvovooyvrvrbbbvybborrbrbbbrryoyorbrbybrbvbvbrobrobrvoorbrvyvvvboboborvvvrryrobyovvobbyyyrorryvyvoyovybbrvrvvbyvroyrvvobvobvoyyrrvbooobbvovbvbboroobbvbbvvbryybrooybrvryobroboovrvvrbobbryrobvobbborrovyvvvbrrrybrvvvyrovvvvoororvoobbbbbyvooyvvovvooroovvvrybbvvrrbyvrooororboyyrvooyvboorvobbbbobrrrbvobvvbrvvvorrrvobvyovvvbyrrovbbboroovrroovoyrrrrvooybrbybrbbvboooobvvobyvyrrrbvbobbrybovbbvbvoobbvbrrvbyvobbbboorrvyorvvvvobrrvroovrrrrrbbobbvyrbvvrrvoorvrvrovobybvrbbvbbyvrvbrrbbyooroybbboorrrvbvbvoybyvbbyborrvvrbboyvrrvrbbvybrbvbyvybyybvbrbrvrbyrbrobobrbrovbvvvyvbyobrvobvrvryryvvrbvyrobbovbovryooroybbbvvvbbbbrvybbbrrorvvorrbobyybbrovyvrbbbrorvvyvvvvrrobyvrvbyvbbbrroorvvbvvvbbrrbyrrrbvbvrbrybroboobrrvbbvbrobyrbvbbbvbbybborrvbrrryyrrvbvybyorbbvoyrbyboobrbybroobbvbbbobbybovoooroovvvobyrovrybryovrryyorrbbbrbbyrrrroorrvvbovvvorbbyroybvrrobyvroyoyyrryrorrrbvvbyvobbbovbybyrvrryrvvbobbyobyybroyvvrrvrvboyvorvyyoboobryvbobbbrvbvyvrvyvb"
# input = "roygbvroygbvroygbv"

dist_mat = [[6 1 2 3 4 5]
    [5 6 1 2 3 4]
    [4 5 6 1 2 3]
    [3 4 5 6 1 2]
    [2 3 4 5 6 1]
    [1 2 3 4 5 6]]
# dist_mat[start, end]

b = Bijection{Char, Int}(
    'r' => 1,
    'o' => 2,
    'y' => 3,
    'g' => 4,
    'b' => 5,
    'v' => 6
)
next = Dict{Char, Int}('r'=>1, 'v'=>2, 'b'=>3, 'g'=>4, 'y'=>5, 'o'=>6)


function run(str)
    pos = 'r'
    dist = 0
    for c in str[begin:end]
        dist += dist_mat[b[pos], b[c]]
        pos = c
    end
    return dist
end

function sort_str(str)
    pp = collect(str)
    sort!(pp, by = x -> next[x])
    return join(pp)
end

println("I  = ", run(input))
# println(sort_str(input))
println("II = ", run(sort_str(input)))
