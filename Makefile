# Définitions des variables
CC = gcc
CFLAGS = -Wall -g

# Cibles
all: chart_parser

chart_parser: parser.tab.c lex.yy.c
	$(CC) $(CFLAGS) parser.tab.c lex.yy.c -o chart_parser -ljson-c

parser.tab.c: parser.y
	bison -d parser.y

lex.yy.c: lexer.l
	flex lexer.l

clean:
	rm -f chart_parser parser.tab.c parser.tab.h lex.yy.c

.PHONY: all clean
