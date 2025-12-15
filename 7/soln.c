#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <assert.h>
#include <string.h>

#define B 1l

#define KB 1000l * B
#define MB 1000l * KB
#define GB 1000l * MB

#define KiB 1024l * B
#define MiB 1024l * KiB
#define GiB 1024l * MiB

#define ARENA_SIZE 64l * GiB

typedef struct Arena {
	void *buf;
	void *top;
} Arena;

Arena ArenaAlloc() {
	Arena arena = {
		.buf = malloc(ARENA_SIZE),
	};

	arena.top = arena.buf;

	return arena;
}

void ArenaFree(Arena *arena) {
	free(arena->buf);
	arena->buf = NULL;
}

void *ArenaPush(Arena *arena, uint64_t size) {
	// printf("ArenaPush: %p %lld %p\n", arena->top, size, arena->buf);

	assert(arena->top + size < arena->buf + ARENA_SIZE);

	void *ptr = arena->top;
	
	arena->top += size;

	return ptr;
}

void *ArenaPushZero(Arena *arena, uint64_t size) {
	void *ptr = ArenaPush(arena, size);

	memset(ptr, 0, size);

	return ptr;
}

void ArenaPop(Arena *arena, uint64_t size) {
	// printf("ArenaPop: %p %lld %p\n", arena->top, size, arena->buf);

	assert(arena->top - size >= arena->buf);
	
	arena->top -= size;

}

void ArenaPopZero(Arena *arena, uint64_t size) {
	ArenaPop(arena, size);

	memset(arena->top, 0, size);
}

typedef struct Grid {
	void *buf;

	uint64_t cols;
	uint64_t rows;
} Grid;

Grid ReadGrid(Arena *arena, FILE *file) {
	Grid grid = {};

	grid.buf = ArenaPush(arena, 0);

	char ch;
	int col = 0;

	while ((ch = fgetc(file)) != EOF) {
		// printf("read %c\n", ch);

		if (ch == '\n') {
			grid.rows += 1;

			assert(grid.cols == 0 || col == grid.cols);

			grid.cols = (grid.cols == 0) ? col : grid.cols;

			col = 0;
		} else {
			col += 1;

			char *p = ArenaPush(arena, sizeof(char));
			*p = ch;
		}
	}

	printf("Grid: %lld %lld %p\n", grid.rows, grid.cols, grid.buf);

	return grid;
}

void PopGrid(Arena *arena, Grid *grid) {
	ArenaPop(arena, sizeof(char) * grid->rows * grid->cols);
}

void PrintGrid(Grid *grid, FILE *file) {
	char (*gridBuf)[grid->cols] = grid->buf;
	for (int r = 0; r < grid->rows; r += 1) {
		for (int c = 0; c < grid->cols; c += 1) {
			fputc(gridBuf[r][c], file);
		}
		fputc('\n', file);
	}
}

uint64_t countBeamSplits(Grid *grid, uint64_t row, uint64_t col, uint8_t unique, uint8_t (*visited)[grid->cols], uint64_t (*splitCounts)[grid->cols]) {
	// printf("countBeamSplits: %lld %lld\n", row, col);

	assert(0 <= row && row < grid->rows && 0 <= col && col < grid->cols);


	// check if already visited
	if (visited != NULL) {
		if (visited[row][col] == 1) {
			return unique ? 0 : splitCounts[row][col];
		}

		visited[row][col] = 1;
	}

	if (row == grid->rows - 1) {
		return 0;
	}

	char (*gridBuf)[grid->cols] = grid->buf;

	uint64_t count;
	if (gridBuf[row][col] == '^') {
		count = 1 + countBeamSplits(grid, row, col + 1, unique, visited, splitCounts) + countBeamSplits(grid, row, col - 1, unique, visited, splitCounts);
	} else {
		count = countBeamSplits(grid, row + 1, col, unique, visited, splitCounts);
	}

	if (!unique) {
		splitCounts[row][col] = count;
	}

	return count;
}

uint64_t BeamSplits(Arena *arena, Grid *grid, uint8_t unique) {
	char (*gridBuf)[grid->cols] = grid->buf;
	
	uint64_t startCol = 0;
	for (int c = 0; c < grid->cols; c += 1) {
		if (gridBuf[0][c] == 'S') {
			startCol = c;
			break;
		}
	}

	uintptr_t visitedSize = sizeof(uint8_t) * grid->rows * grid->cols;
	uint8_t (*visited)[grid->cols] = ArenaPushZero(arena, visitedSize);

	uintptr_t countsSize = sizeof(uint64_t) * grid->rows * grid->cols;
	uint64_t (*counts)[grid->cols] = ArenaPushZero(arena, countsSize);

	uint64_t splitCount = countBeamSplits(grid, 0, startCol, unique, visited, counts);

	ArenaPop(arena, countsSize);
	ArenaPop(arena, visitedSize);

	return splitCount;
}

int main() {
	Arena arena = ArenaAlloc();

	Grid grid = ReadGrid(&arena, stdin);

	PrintGrid(&grid, stdout);

	printf("Unique Beam Splits: %lld\n", BeamSplits(&arena, &grid, 1));

	printf("Beam Count: %lld\n", BeamSplits(&arena, &grid, 0) + 1);

	// PopGrid(&arena, &grid);

	ArenaFree(&arena);
}

