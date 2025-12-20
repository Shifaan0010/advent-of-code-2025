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
	assert(arena != NULL);

	free(arena->buf);
	arena->buf = NULL;
}

void *ArenaTop(Arena *arena) {
	assert(arena != NULL);

	return arena->top;
}

void *ArenaPush(Arena *arena, uint64_t size) {
	assert(arena != NULL);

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
	assert(arena != NULL);

	// printf("ArenaPop: %p %lld %p\n", arena->top, size, arena->buf);

	assert(arena->top - size >= arena->buf);
	
	arena->top -= size;

}

void ArenaPopZero(Arena *arena, uint64_t size) {
	ArenaPop(arena, size);

	memset(arena->top, 0, size);
}

