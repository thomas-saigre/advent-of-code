# Assumptions verified from input :
#   - each robot can reach only one shelter (only one used actually)
#   - each robots are on the top line
#   - each shelter is on the bottom line

using Graphs

function build_graph(string)
    lines = split(string, '\n')

    # map (row, col) ↦ vertex index
    ids = Dict{Tuple{Int,Int}, Int}()
    chars = Dict{Tuple{Int,Int}, Char}()

    for (i, line) in enumerate(lines)
        for (j, c) in enumerate(line)
            if c in ('.', '@', 'S')
                ids[(i, j)]    = length(ids) + 1
                chars[(i, j)] = c
            end
        end
    end

    g = SimpleGraph(length(ids))

    for (pos, v) in ids
        i, j = pos
        for (di, dj) in ((-1, 0), (1, 0), (0, -1), (0, 1))
            neighbor = (i + di, j + dj)
            if haskey(ids, neighbor)
                add_edge!(g, v, ids[neighbor])
            end
        end
    end

    robots_pos  = [v for (pos, v) in ids if chars[pos] == '@']
    shelter_pos = [v for (pos, v) in ids if chars[pos] == 'S']

    return g, ids, robots_pos, shelter_pos
end


function parse_input(filename)
    f = open(filename, "r")
    maps = read(f, String)
    close(f)

    map_list = split(maps, "\n\n")
    return build_graph.(map_list)
end

function find_shelter(world)
    g, id, robots, shelters = world
    s = 0
    for r ∈ robots
        state = dijkstra_shortest_paths(g, r)
        path = enumerate_paths(state, shelters)
        s += sum(length.(path)) - 1
    end
    return s
end


res = parse_input("input.txt")

s = find_shelter.(res)
I = prod(s)
println("I : ", I)