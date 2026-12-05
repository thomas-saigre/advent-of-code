using Memoize
using DataStructures
# [9] [*9] [/2] [1->9] [oct] [bksp]
btn_example = ["9", "*9", "/2", "1->9", "oct", "bksp"]
# [bksp] [0->3] [*6] [7] [oct] [*8] [1] [1->9] [/2]
btn_input = ["bksp", "0->3", "*6", "7", "oct", "*8", "1", "1->9", "/2"]

function appnd(val::String, digit::String)::String
    if val == "0"
        return digit
    else
        return val * digit
    end
end

function bksp(val::String)::String
    if length(val) == 1
        return "0"
    else
        return val[begin:end-1]
    end
end

function rpl(val::String, src::SubString, dst::SubString)::String
    return replace(val, src => dst)
end

function dvs(val::String, dd::String)::String
    return string(div(parse(Int, val), parse(Int, dd)))
end

function mtpl(val::String, mm::String)::String
    return string(parse(Int, val) * parse(Int, mm))
end

function oct(val::String)::String
    return string(parse(Int, val), base=8)
end

function push_btn(val::String, b::String)
    if b[1] == 'b'
        return bksp(val)
    elseif b[1] == 'o'
        return oct(val)
    elseif b[1] == '*'
        return mtpl(val, b[2:end])
    elseif b[1] == '/'
        return dvs(val, b[2:end])
    elseif occursin("->", b)
        instruction = split(b, "->")
        return rpl(val, instruction[1], instruction[2])
    else
        return appnd(val, b)
    end
end


@memoize function get_possibilities(val::String, npush::Int, buttons::Array{String})
    if npush == 0
        return Set{Int}(parse(Int, val))
    else
        res = Set{Int}()
        for b in buttons
            new_val = push_btn(val, b)
            union!(res, get_possibilities(new_val, npush-1, buttons))
        end
        return res
    end
end

function all_possibilities(init::String, buttons::Array{String})
    res = Set{Int}(parse(Int, init))
    q = Queue{String}()
    push!(q, init)
    while !isempty(q)
        top = popfirst!(q)
        for b in buttons
            new_val = push_btn(top, b)
            if length(new_val) <= 4
                new_val_int = parse(Int, new_val)
                if new_val_int ∉ res
                    push!(res, new_val_int)
                    push!(q, new_val)
                end
            end
        end
    end
    return res

end

s = get_possibilities("0", 3, btn_input)
println("I : ", sum(s))
s = all_possibilities("0", btn_input)
println("II: ", sum(s))