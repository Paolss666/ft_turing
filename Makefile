NAME = ft_turing
SRC_DIR = src
BUILD_DIR = _build
BYTE_DIR = $(BUILD_DIR)/byte
NATIVE_DIR = $(BUILD_DIR)/native

SOURCES = \
	$(SRC_DIR)/types.mli \
	$(SRC_DIR)/types.ml \
	$(SRC_DIR)/json_loader.mli \
	$(SRC_DIR)/json_loader.ml \
	$(SRC_DIR)/validate.mli \
	$(SRC_DIR)/validate.ml \
	$(SRC_DIR)/tape.mli \
	$(SRC_DIR)/tape.ml \
	$(SRC_DIR)/simulate.mli \
	$(SRC_DIR)/simulate.ml \
	$(SRC_DIR)/cli.ml \
	$(SRC_DIR)/main.ml

DEPS = yojson

all: native byte

install_deps:
	@command -v opam >/dev/null 2>&1 || (echo "Error: opam not found" && exit 1)
	@eval "$(opam env --shell=bash)"; opam install -y ocamlfind $(DEPS)

$(BYTE_DIR):
	mkdir -p $(BYTE_DIR)

$(NATIVE_DIR):
	mkdir -p $(NATIVE_DIR)

byte: install_deps | $(BYTE_DIR)
	@eval "$(opam env --shell=bash)"; \
	ocamlfind ocamlc -bin-annot -I $(SRC_DIR) -package yojson -linkpkg \
	-o $(NAME)_byte \
	$(SOURCES)

native: install_deps | $(NATIVE_DIR)
	@eval "$(opam env --shell=bash)"; \
	ocamlfind ocamlopt -I $(SRC_DIR) -package yojson -linkpkg \
	-o $(NAME) \
	$(SOURCES)

run: native
	./$(NAME) --help

test: native
	./scripts/smoke.sh

clean:
	rm -rf $(BUILD_DIR) *.cmi *.cmo *.cmx *.o *.cmt *.cmti src/*.cmi src/*.cmo src/*.cmx src/*.o src/*.cmt src/*.cmti

fclean: clean
	rm -f $(NAME) $(NAME)_byte

re: fclean all

.PHONY: all install_deps byte native run test clean fclean re
