using Graphs

filename = "example.txt"
# filename = "input.txt"

function parse_input(filename::String)
    f = open(filename)
    lines = readlines(f)
    close(f)

    n_v = -1
    edges = Dict{Int, Array{Int}}()
    so = Set()

    for l in lines
        s = split(l, "-")
        idx = parse(Int, s[1])
        n_v = max(n_v, idx)
        push!(so, idx)

        linked = parse.(Int, split(s[2], ","))
        for o in linked
            push!(so, o)
        end
        # println(idx, " connected to ", linked)
        n_v = max(n_v, maximum(linked))
        edges[idx] = linked

    end
    n_e = length(so)

    g = SimpleGraph(n_v)
    for idx in keys(edges)
        for v in edges[idx]
            add_edge!(g, idx, v)
        end
    end

    return g, n_e
end


function find_center(g)
    still_in = trues(nv(g))
    while sum(still_in) > 1
        # println("g has ", sum(still_in), " vertices.")
        degs = degree(g)
        verts = findall(<=(2), degs)
        # println("vert with 2 nb: ", verts)
        for v in verts
            if still_in[v]
                # println(v, " nb: ", neighbors(g, v))
                for nb in copy(neighbors(g, v))
                    rem_edge!(g, v, nb)
                    # println("removed edge from ", v, " to ", nb)
                end
                still_in[v] = false
            end
        end
    end
    _, maxind = findmax(still_in)
    return maxind
end

function coordinates(g, e)
    state = dijkstra_shortest_paths(g, e)
    path = enumerate_paths(state, [1, 2, 3])
    println(path)
end

function test_graph(g, n_e)
    degs = degree(g)
    verts = findall(==(2), degs)
    println("Numbers on corners : ", verts)
    state = dijkstra_shortest_paths(g, verts[1])
    path = enumerate_paths(state, verts[2:end])
    println(n_e)
    println(path)
    println(length.(path))
end

function graph_to_table(g, n_e)
    size = Int(sqrt(n_e))
    println(size)
    table = zeros(Int, size, size)
    println(table)
end

g, n_e = parse_input(filename)

I = find_center(copy(g))
println("Part I : ", I)

# test_graph(g, n_e)
graph_to_table(g, n_e)