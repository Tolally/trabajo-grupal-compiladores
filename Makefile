block: parser.tab.cpp lex.yy.cpp
	g++ -o block parser.tab.cpp lex.yy.cpp

parser.tab.cpp parser.tab.hpp: parser.y
	bison -d -o parser.tab.cpp parser.y

lex.yy.cpp: scanner.l parser.tab.hpp
	flex -o lex.yy.cpp scanner.l

clean:
	rm -f block parser.tab.* lex.yy.cpp
