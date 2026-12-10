using Graphs
using DataStructures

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

function graph_to_coord(g, n_e)
    size = Int(sqrt(n_e))
    coord = Dict{Int, Complex}()
    # println(size)
    degs = degree(g)
    first_corner = findall(==(2), degs)[begin]              # We get one corner
    coord[first_corner] = 0 + 0im                           # Coord (0, 0)
    first_neighbor = neighbors(g, first_corner)[begin]      # We get one of its neighbor
    coord[first_neighbor] = 1 + 0im                         # Coord (0, 1)
    row = [first_corner, first_neighbor]
    while degs[row[end]] > 2                          # We continue to run over the first row until we arrive at the next corner
        ns = neighbors(g, row[end])
        next_neighbor = -1
        for n in ns
            if (degs[n] <= 3) && (n ∉ keys(coord))                # There should be exactly one in this situation
               next_neighbor = n
               break
            end
        end
        @assert next_neighbor != -1
        append!(row, next_neighbor)
        coord[next_neighbor] = length(row)-1 + 0im      # Coord (k, 0)
    end

    function get_the_neighbor(v)
        ns = neighbors(g, v)
        for n ∈ ns
            if n ∉ keys(coord)
                return n
            end
        end
        @assert false       # Noramlly, we should'nt arrive here
    end

    for y ∈ 1:(size - 1)
        row = get_the_neighbor.(row)
        for (x, v) ∈ enumerate(row)
            coord[v] = (x-1) + y * im
        end
    end

    return coord
end

# just to round nuerical erros (exp(im*π) = -1.0 + 1.2246467991473532e-16im)
rotate(coords, angle) = Dict( k => round(c * exp(im*angle)) for (k, c) in coords)

shift(coords, shift) = Dict( k => c + shift for (k, c) in coords)

conjugate(coords) = Dict( k => conj(c) for (k, c) in coords)


function find_target(coords, known_positions, to_look)
    for angles in [0, π/2, π, -π/2]
        for reflect in [true, false]
            c = rotate(coords, angles)                  # First we apply one the symmetry on the coordinated (σ ∈ D4)
            if reflect
                c = conjugate(c)
            end
            the_shift = known_positions[1] - c[1]       # Then, we ensure that one of the three known position is correct
            c = shift(c, the_shift)

            # Finally we check the others
            if (c[2] == known_positions[2]) && (c[3] == known_positions[3])
                return c[to_look]
            end
        end
    end
    @assert false
end


# filename = "example.txt"
# known_positions = Dict{Int, Complex}(
#     1 => 11 + 20*im,
#     2 => 10 + 22*im,
#     3 => 12 + 20*im
# )
# target = 7

filename = "input.txt"
known_positions = Dict{Int, Complex}(
    1 => 47 + 30*im,
    2 => 29 + 59*im,
    3 => 56 + 35*im
)
target = 2026

g, n_e = parse_input(filename)

I = find_center(copy(g))
println("Part I  : ", I)

coord = graph_to_coord(g, n_e)

II = find_target(coord, known_positions, target)
println("Part II : ", Int(real(II)), ",", Int(imag(II)))