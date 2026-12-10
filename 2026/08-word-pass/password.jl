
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



function get_password_🧠(seed, start, len)
    size = length(seed)

    function get_char(pos)
        while pos >= size
            id = pos - size                             # index into the appended characters
            N = Int(floor((sqrt(1 + 8*id) + 1)/2))      # find N that generated index pos
            offset = id - N * (N-1)/2
            pos = Int((2*N - 2) - offset)
        end
        return seed[pos+1]
    end

    pass_idx = collect(0:len-1) .+ (start-1)            # Offset so the math still works
    p = get_char.(pass_idx)
    return String(p)
end



seed, start, len = get_input()
# println(seed, " ", start, " ", len)

pass = get_password(seed, start, len)
println("I ", pass)
# + 100000000000000
pass_2 = get_password_🧠(seed, start + 100000000000000, len)
println("II ", pass_2)