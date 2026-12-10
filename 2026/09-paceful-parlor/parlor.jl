using DataStructures

POSSIBLE_PIPES = ['|', '-', 'F', '7', 'L', 'J']
c = Dict(
    '|' => 2,
    '-' => 3,
    'F' => 5,
    '7' => 7,
    'L' => 11,
    'J' => 13,
)
print_cost = DefaultDict(0, c)
get_cost(c) = print_cost[c]

function compute_cost(grid)
    n = length(grid)
    chars = permutedims(reduce(hcat, grid))   # chars[i,j] == grid[i][j]
    i = 0:n-1
    j = 0:n-1
    weights = (i .+ 1000 .* j') .+ 1
    return sum(get_cost.(chars) .* weights)
end



const CONNECTS = Dict(
    '|' => (N=true , S=true , E=false, W=false),
    '-' => (N=false, S=false, E=true , W=true ),
    'L' => (N=true , S=false, E=true , W=false),
    'J' => (N=true , S=false, E=false, W=true ),
    '7' => (N=false, S=true , E=false, W=true ),
    'F' => (N=false, S=true , E=true , W=false),
    '#' => (N=false, S=false, E=false, W=false)
)

const PIPE_CANDIDATES = ['|', '-', 'L', 'J', '7', 'F']

function get_all_possibles(i, j, grid)::Array{Char}
    possibles = []
    n = length(grid)

    for c in PIPE_CANDIDATES
        conn = CONNECTS[c]
        could_fit = true

        # North
        connect_north = conn.N                                          # do we need connection at north ?
        if i == 1                                                       # we're at the top
            could_fit &= !connect_north                                 # north connection is impossible
        elseif grid[i-1][j] != '.'                                      # north neighbor already has its value
            could_fit &= (connect_north == CONNECTS[grid[i-1][j]].S)    # We check is case above require connection to its south
        end
        # else, grid[i-1][j] is a ., so the connection would be compatible

        # South
        connect_south = conn.S                                          # do we need connection at south ?
        if i == n                                                       # we're at the bottom
            could_fit &= !connect_south                                 # south connection is impossible
        elseif grid[i+1][j] != '.'
            could_fit &= (connect_south == CONNECTS[grid[i+1][j]].N)    # We check is case below require connection to its north
        end

        # West
        connect_west = conn.W
        if j == 1                                                       # we're on the left column
            could_fit &= !connect_west
        elseif grid[i][j-1] != '.'
            could_fit &= (connect_west == CONNECTS[grid[i][j-1]].E)
        end

        # East
        connect_east = conn.E
        if j == n                                                       # we're on the right column
            could_fit &= !connect_east
        elseif  grid[i][j+1] != '.'
            could_fit &= (connect_east == CONNECTS[grid[i][j+1]].W)
        end

        if could_fit
            append!(possibles, c)
        end

    end

    return possibles
end

function complete_grid(grid)
    updated = true

    n = length(grid)
    while updated      # if we changes anything, we do it again !
        # println("=====")
        updated = false

        for i ∈ 1:n
            for j ∈ 1:n
                if grid[i][j] == '.'        # this trace could be changed
                    possibles = get_all_possibles(i, j, grid)

                    if length(possibles) == 1       # if only one could fit, then we change
                        grid[i][j] = possibles[1]
                        # println(" Updated to ", grid[i][j])
                        updated = true
                    end
                end
            end
        end

    end
end

mutable struct Connect
    N::Bool
    S::Bool
    E::Bool
    W::Bool
end

_ABOVE = ['F', '7', '|', '.']
_BELOW = ['J', 'L', '|', '.']
_LEFT = ['L', 'F', '-', '.']
_RIGHT = ['J', '7', '-', '.']

key(c::Connect) = (c.N, c.S, c.E, c.W)

connexion_corr = Dict(
    # N     S      E      W
    (true , true , false, false) => '|',
    (false, false, true , true)  => '-',
    (false, true , true , false) => 'F',
    (false, true , false, true)  => '7',
    (true , false, true , false) => 'L',
    (true , false, false, true)  => 'J',
)

function fullfill_grid(grid)
    updated = true

    n = length(grid)
    connect_4 = Connect(true, true, true, true)
    ### Connect matrix
    # Tell how many connection could come to this case
    # Exactly 2 connections => we find the shape that fits !
    # For cases treated, we don't care
    connect_matrix = [Connect(true, true, true, true) for i in 1:n, j in 1:n]
    for k in 1:n
        connect_matrix[begin, k].N = false      # top line
        connect_matrix[end, k].S = false        # bottom line
        connect_matrix[k, begin].W = false      # left column
        connect_matrix[k, end].E = false        # right column
    end

    while updated
        updated = false
        for i ∈ 1:n
            for j ∈ 1:n
                if grid[i][j] == '.'
                    if (i ≥ 2) && grid[i-1][j] ∉ _ABOVE     # check if a connection could come from above
                        connect_matrix[i, j].N = false
                    end
                    if (i ≤ n-1) && grid[i+1][j] ∉ _BELOW   # check if a connection could come from below
                        connect_matrix[i, j].S = false
                    end
                    if (j ≥ 2) && grid[i][j-1] ∉ _LEFT      # check if a connection could come from the left
                        connect_matrix[i, j].W = false
                    end
                    if (j ≤ n-1) && grid[i][j+1] ∉ _RIGHT   # check if a connection could come from the right
                        connect_matrix[i, j].E = false
                    end

                    c = connect_matrix[i, j]
                    the_count = count([c.N, c.S, c.E, c.W])
                    if the_count == 2         # if two connection are remaining, we can replace !
                        grid[i][j] = connexion_corr[key(c)]
                        println("grid[", i, ",", j, "] updated to ", grid[i][j])
                    elseif the_count ≤ 1
                        println("======== You shouldn't see this message !")
                    end
                end
            end
        end
    end
end

input_filename = "input.txt"


f = open(input_filename, "r")
lines = readlines(f)
close(f)
grid = collect.(lines)

# println("━━━━━━━━━━")
# for e in grid
#     println(String(e))
# end



complete_grid(grid)

# println("━━━━━━━━━━")
# for e in grid
    # println(String(e))
# end

I = compute_cost(grid)
println("I : ", I)

fullfill_grid(grid)

# println("━━━━━━━━━━")
# for e in grid
#     println(String(e))
# end