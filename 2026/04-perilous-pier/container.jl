# filename = "example.txt"
filename = "input.txt"

f = open(filename)
bars = readlines(f)
full_barcode = ""
for b in bars
    global full_barcode = full_barcode * b
end
close(f)

function reshape_str(bar_code, k)
    n = length(bar_code)
    q = div(n, k)
    r = n % k
    full = bar_code * ('?'^(k-r))
    return reshape(collect(full), k, div(length(full),k),)
end



function impression_cost(bar_code)
    k = 0
    goon = true
    while goon
        k += 1
        goon = false
        mat = reshape_str(bar_code, k)
        # println(mat)
        for i in 1:k
            s = Set(mat[i, :])
            delete!(s, '?')
            if length(s) > 1
                # println("Line ", i, " nok")
                goon = true
                continue
            end
        end
    end
    return k
end


I = sum(impression_cost.(bars))
println("Part  I: ", I)

II = impression_cost(full_barcode)
println("Part II: ", II)
