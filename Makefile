.PHONY: all paper render diffexp python boundary samples periods discontinuities \
	relations baikov boundary-conditions check differential-equation

PDF_DIR := output/pdf
FINAL_PDF := $(PDF_DIR)/unequal_mass_sunrise_coaction.pdf
DIFFEXP_DIR := vendor/diffexp_refactored
DIFFEXP := $(DIFFEXP_DIR)/build/diffexp
PYTHON := .venv/bin/python

all: paper

paper: $(FINAL_PDF)

$(FINAL_PDF): main.tex
	mkdir -p $(PDF_DIR)
	tectonic main.tex --outdir $(PDF_DIR) --keep-logs
	cp $(PDF_DIR)/main.pdf $(FINAL_PDF)

render: $(FINAL_PDF)
	mkdir -p tmp/pdf-pages
	pdftoppm -png -r 140 $(FINAL_PDF) tmp/pdf-pages/page

# DiffExp 2.2 (C++; needs cmake, ninja, FLINT and Boost)
diffexp: $(DIFFEXP)

$(DIFFEXP):
	cmake -S $(DIFFEXP_DIR) -B $(DIFFEXP_DIR)/build -G Ninja \
		-DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF
	cmake --build $(DIFFEXP_DIR)/build -j4

python: $(PYTHON)

$(PYTHON):
	python3 -m venv .venv
	.venv/bin/pip install -q mpmath

# numerical boundary values for the fourth maximal-cut contour
boundary: python
	$(PYTHON) derivations/maximal_four_boundary_mpmath.py \
		--digits 360 --reported-digits 320 \
		--json-output output/verification/maximal_four_boundary_360.json
	$(PYTHON) derivations/maximal_four_boundary_mpmath.py \
		--digits 400 --reported-digits 330 \
		--json-output output/verification/maximal_four_boundary_400.json \
		--comparison-json output/verification/maximal_four_boundary_360.json \
		--boundary-output output/boundaries/maximal_four_boundary.wl

samples: diffexp python
	$(PYTHON) derivations/check_samples.py

baikov: diffexp python
	$(PYTHON) derivations/check_baikov.py

boundary-conditions: diffexp python
	$(PYTHON) derivations/check_boundary_conditions.py

periods: diffexp python
	$(PYTHON) derivations/compute_periods.py

discontinuities: diffexp python
	$(PYTHON) derivations/compute_discontinuities.py

relations: python
	$(PYTHON) derivations/check_relations.py

# Everything in the paper, from the boundary conditions (a few minutes).
# Transports are cached in output/cache; set SUNRISE_CACHE_DIR to an empty
# directory to recompute everything.
check: samples baikov boundary-conditions periods discontinuities relations

# optional: regenerate the differential equations (needs Mathematica and FIRE 7)
differential-equation:
	"$$(./tools/find-wolfram-kernel.sh)" -noinit -script derivations/generate_unequal_de.wls
