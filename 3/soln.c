#include <stdio.h>
#include <assert.h>
#include <stdint.h>

#include "../arena.h"


// #define ADJ_BUF

typedef struct BatteryBank {
	size_t size;

#ifndef ADJ_BUF
	char *buf;
#endif
} BatteryBank;

typedef struct BatteryBankList {
	struct BatteryBankList *next;
	BatteryBank val;
} BatteryBankList;

BatteryBankList *PushBatteryBank(Arena *arena) {
	BatteryBankList *node = ArenaPushZero(arena, sizeof(BatteryBankList));

	node->val.size = 0;

#ifndef ADJ_BUF
	node->val.buf = ArenaTop(arena);
#endif

	return node;
}

char *BatteryBankBuf(BatteryBank *bank) {
	assert(bank != NULL);

#ifdef ADJ_BUF
	return (char  *)bank + sizeof(BatteryBank);
#else
	return bank->buf;
#endif
}

BatteryBankList *ReadBatteryBanks(FILE *file, Arena *arena) {
	BatteryBankList *list = PushBatteryBank(arena);
	
	BatteryBankList *node = list;

	char *buf = BatteryBankBuf(&node->val);
	char *bufEnd = buf;

	char ch;
	while ((ch = fgetc(file)) != EOF) {
		// printf("%c\n", ch);

		if (ch == '\n') {
			node->next = PushBatteryBank(arena);
			node = node->next;

			buf = BatteryBankBuf(&node->val);
			bufEnd = buf;

			continue;
		}

		ArenaPush(arena, sizeof(char));
		*bufEnd = ch;

		bufEnd += 1;
		node->val.size += 1;
	}

	return list;
}

void PrintBatteryBank(BatteryBank *bank, FILE *file) {
	char *buf = BatteryBankBuf(bank);

	fprintf(file, "%zu \"", bank->size);

	for (size_t i = 0; i < bank->size; i += 1) {
		fputc(buf[i], file);
	}

	fputc('\"', file);
}

void PrintBatteryBanks(BatteryBankList *node, FILE *file) {
	while (node != NULL) {
		PrintBatteryBank(&node->val, file);
		fputc('\n', file);

		node = node->next;
	}
}

// uint64_t intPow(uint64_t n, uint16_t k) {
// 	uint64_t res = intPow2(n, k);
// 	printf("pow(%llu, %llu) = %llu\n", n, k, res);
// 	return res;
// }

uint64_t intPow(uint64_t n, uint16_t k) {
	if (k == 0) {
		return 1;
	}

	if (k % 2 == 1) {
		return n * intPow(n * n, k / 2);
	} else {
		return intPow(n * n, k / 2);
	}
}

uint64_t removeNthDigit(uint64_t num, uint16_t n) {
	return ((num / intPow(10, n+1)) * intPow(10, n)) + num % intPow(10, n);
}

uint64_t MaxJoltage(BatteryBank *bank, uint16_t batteries) {
	uint64_t max = 0;

	char *buf = BatteryBankBuf(bank);

	for (uint64_t i = 0; i < bank->size; i += 1) {
		// reverse
		// uint8_t digit = buf[bank->size - i - 1] - '0';
		
		uint8_t digit = buf[i] - '0';

		if (i < batteries) {
			// max = digit * intPow(10, i) + max;
			max = 10 * max + digit;
			continue;
		}

		// uint64_t a = max - (max % 10) + digit;
		// uint64_t b = 10 * (max % 10) + digit;
		//
		// max = (a > b) ? (a > max) ? a : max : (b > max) ? b : max;


		uint64_t newMax = max;

		for (uint16_t j = 0; j < batteries; j += 1) {
			// uint64_t joltage = digit * intPow(10, batteries-1) + removeNthDigit(max, j);
			uint64_t joltage = digit + 10 * removeNthDigit(max, j);

			// printf("%llu %llu\n", max, joltage);

			newMax = (joltage > newMax) ? joltage : newMax;
		}

		max = newMax;
	}

	return max;
}

int main() {
	Arena arena = ArenaAlloc();

	BatteryBankList *banks = ReadBatteryBanks(stdin, &arena);

	PrintBatteryBanks(banks, stdout);

	printf("\nPart 1:\n");

	uint64_t joltageSum = 0;
	for (BatteryBankList *node = banks; node != NULL; node = node->next) {
		uint64_t joltage = MaxJoltage(&node->val, 2);
		printf("Max Joltage 2: %llu\n", joltage);

		joltageSum += joltage;
	}

	printf("Joltage Sum 2: %llu\n", joltageSum);

	printf("\nPart 2:\n");
	uint64_t joltageSum12 = 0;
	for (BatteryBankList *node = banks; node != NULL; node = node->next) {
		uint64_t joltage = MaxJoltage(&node->val, 12);
		printf("Max Joltage 12: %llu\n", joltage);

		joltageSum12 += joltage;
	}

	printf("Joltage Sum 12: %llu\n", joltageSum12);

	ArenaFree(&arena);
}
