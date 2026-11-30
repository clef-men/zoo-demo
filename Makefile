.PHONY : all
all : theories

.PHONY : theories
theories :
	@ dune build theories --display=short

.PHONY : lib
lib :
	@ dune build @lib/check @lib/all

.PHONY : ocaml2zoo
ocaml2zoo :
	@ ocaml2zoo . theories

.PHONY : install
install :
	@ dune build @install
	@ dune install

.PHONY : doc
doc :
	@ dune build @theories/doc

.PHONY : clean
clean :
	@ dune clean
