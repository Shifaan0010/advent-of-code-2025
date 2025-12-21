package main

import (
	"bufio"
	"fmt"
	"os"
)

func inBounds(r, c int, grid []string) bool {
	return 0 <= r && r < len(grid) && 0 <= c && c < len(grid[r])
}

func forEachNeighbor(grid []string, row, col int, foo func(pos Pos)) {
	for r := row - 1; r <= row+1; r += 1 {
		for c := col - 1; c <= col+1; c += 1 {
			if !inBounds(r, c, grid) || (r == row && c == col) {
				continue
			}

			foo(Pos{row: r, col: c})
		}
	}
}

func countAdjacent(grid []string, row, col int) int {
	count := 0

	for r := -1; r < 2; r += 1 {
		adjRow := row + r

		if !(0 <= adjRow && adjRow < len(grid)) {
			continue
		}

		for c := -1; c < 2; c += 1 {
			adjCol := col + c

			if inBounds(adjRow, adjCol, grid) && !(r == 0 && c == 0) && grid[adjRow][adjCol] == '@' {
				count += 1
			}
		}
	}

	return count
}

func incrementAdjacent(grid []string, adjCounts *[][]int, row int, col int) {
	forEachNeighbor(grid, row, col, func(pos Pos) {
		(*adjCounts)[pos.row][pos.col] += 1
	})
}

func countAdjacent2(grid []string, adjCounts *[][]int) {
	for r := 0; r < len(grid); r += 1 {
		for c := 0; c < len(grid[r]); c += 1 {
			if grid[r][c] == '@' {
				incrementAdjacent(grid, adjCounts, r, c)
			}
		}
	}
}

func part1(grid []string) int {
	count := 0

	for row := 0; row < len(grid); row += 1 {
		for col := 0; col < len(grid[row]); col += 1 {
			if grid[row][col] == '@' && countAdjacent(grid, row, col) < 4 {
				count += 1
			}
		}
	}

	return count
}

type Pos struct {
	row, col int
}

func part2(grid []string) int {
	count := 0

	visited := [][]bool{}
	for r := 0; r < len(grid); r += 1 {
		visited = append(visited, make([]bool, len(grid[r])))
	}

	adjCounts := [][]int{}
	for r := 0; r < len(grid); r += 1 {
		adjCounts = append(adjCounts, make([]int, len(grid[r])))
	}

	countAdjacent2(grid, &adjCounts)

	available := []Pos{}
	for r := 0; r < len(grid); r += 1 {
		for c := 0; c < len(grid[r]); c += 1 {
			if grid[r][c] == '@' && adjCounts[r][c] < 4 {
				available = append(available, Pos{
					row: r,
					col: c,
				})
				visited[r][c] = true
			}
		}
	}

	for len(available) > 0 {
		pos := available[0]
		available = available[1:]

		count += 1

		forEachNeighbor(grid, pos.row, pos.col, func(neigh Pos) {
			adjCounts[neigh.row][neigh.col] -= 1

			if grid[neigh.row][neigh.col] == '@' &&
				adjCounts[neigh.row][neigh.col] < 4 &&
				!visited[neigh.row][neigh.col] {
				available = append(available, neigh)
				visited[neigh.row][neigh.col] = true
			}
		})
	}

	return count
}

func main() {
	sc := bufio.NewScanner(os.Stdin)

	grid := []string{}

	for sc.Scan() {
		line := sc.Text()

		// fmt.Printf("%q\n", line)

		grid = append(grid, line)
	}

	fmt.Printf("Part 1: %d\n", part1(grid))
	fmt.Printf("Part 2: %d\n", part2(grid))
}
