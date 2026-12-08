
function get_input(example::Bool=false)
    if example
        return ("abcde", 60, 8)
    else
        return("mqgvswdt", 1243, 16)
    end
end

function get_password(seed, start, len)
    step = 1
    while true
        sub = reverse(seed[step:2*step-1])
        seed = seed * sub
        step += 1
        if length(seed) > start + len
            return seed[start:start+len-1]
        end
        # println(seed)
    end
end



seed, start, len = get_input(true)
# println(seed, " ", start, " ", len)

pass = get_password(seed, start, len)
println("I ", pass)
pass_2 = get_password(seed, start+100000000000000, len)
println("II ", pass_2)