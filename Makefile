OPENSCAD ?= /Applications/OpenSCAD-2021.01.app/Contents/MacOS/OpenSCAD
SCAD_FILE := name_puzzle.scad
WORD ?= NAME

BOARD_STL := board.stl
LETTERS_STL := letters.stl
PREVIEW_ASSEMBLY := preview_assembly.png
PREVIEW_BOARD := preview_board.png

CAMERA ?= 0,-190,210,0,0,0
IMG_SIZE ?= 1600,700
COLOR_SCHEME ?= Tomorrow

.PHONY: all board letters previews clean help

all: board letters

board: $(BOARD_STL)

letters: $(LETTERS_STL)

previews: $(PREVIEW_ASSEMBLY) $(PREVIEW_BOARD)

$(BOARD_STL): $(SCAD_FILE)
	$(OPENSCAD) -o $@ -D 'part="board"' -D 'word="$(WORD)"' $<

$(LETTERS_STL): $(SCAD_FILE)
	$(OPENSCAD) -o $@ -D 'part="letters"' -D 'word="$(WORD)"' $<

$(PREVIEW_ASSEMBLY): $(SCAD_FILE)
	$(OPENSCAD) -o $@ --imgsize=$(IMG_SIZE) --camera=$(CAMERA) --colorscheme=$(COLOR_SCHEME) -D 'part="assembly"' -D 'word="$(WORD)"' $<

$(PREVIEW_BOARD): $(SCAD_FILE)
	$(OPENSCAD) -o $@ --imgsize=$(IMG_SIZE) --camera=$(CAMERA) --colorscheme=$(COLOR_SCHEME) -D 'part="board"' -D 'word="$(WORD)"' $<

clean:
	rm -f $(BOARD_STL) $(LETTERS_STL) $(PREVIEW_ASSEMBLY) $(PREVIEW_BOARD)

help:
	@echo "Targets:"
	@echo "  make all       - Generate both $(BOARD_STL) and $(LETTERS_STL) (default)"
	@echo "  make board     - Generate $(BOARD_STL)"
	@echo "  make letters   - Generate $(LETTERS_STL)"
	@echo "  make previews  - Render preview PNGs ($(PREVIEW_ASSEMBLY), $(PREVIEW_BOARD))"
	@echo "  make clean     - Remove generated STL and preview PNG files"
	@echo ""
	@echo "Variables:"
	@echo "  WORD           - Word to spell on the puzzle (default: $(WORD))"
	@echo "  OPENSCAD       - Path to OpenSCAD binary (default: $(OPENSCAD))"
