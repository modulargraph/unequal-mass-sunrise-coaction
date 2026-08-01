.PHONY: all paper render verify verify-results verify-new-claims verify-symbolic \
	boundary diffexp2 polylog-comparison reproduce-periods reproduce-monodromies \
	reproduce differential-equation clean-tex

PDF_DIR := output/pdf
FINAL_PDF := $(PDF_DIR)/unequal_mass_sunrise_coaction.pdf
RENDER_DIR := tmp/pdf-pages
WOLFRAM_KERNEL ?= $(shell ./tools/find-wolfram-kernel.sh)
PYTHON ?= python3
DE2_CPP_THREADS ?= 2
WOLFRAM := "$(WOLFRAM_KERNEL)" -noinit -script
WOLFRAM_INSTALL_DIR ?= $(shell dirname "$$(dirname "$(WOLFRAM_KERNEL)")")
DIFFEXP2_DIR := vendor/diffexp_refactored
DIFFEXP2_BUILD_DIR := $(DIFFEXP2_DIR)/build
DIFFEXP2_LIBRARY := $(DIFFEXP2_BUILD_DIR)/cpp/diffexp2_librarylink.dylib

all: paper

paper: $(FINAL_PDF)

$(FINAL_PDF): main.tex
	mkdir -p $(PDF_DIR)
	tectonic main.tex --outdir $(PDF_DIR) --keep-logs --keep-intermediates
	cp $(PDF_DIR)/main.pdf $(FINAL_PDF)

render: $(FINAL_PDF)
	mkdir -p $(RENDER_DIR)
	pdftoppm -png -r 140 $(FINAL_PDF) $(RENDER_DIR)/page

verify: verify-results verify-new-claims verify-symbolic

verify-results:
	@test -n "$(WOLFRAM_KERNEL)" || (echo "No Wolfram kernel found"; exit 2)
	$(WOLFRAM) derivations/verify_saved_results.wls

verify-new-claims:
	@test -n "$(WOLFRAM_KERNEL)" || (echo "No Wolfram kernel found"; exit 2)
	$(WOLFRAM) derivations/verify_unequal_de.wls
	$(WOLFRAM) derivations/verify_sectorwise_deformation.wls
	$(WOLFRAM) derivations/verify_one_loop_deformation.wls
	$(WOLFRAM) derivations/verify_polylog_sunset_comparison.wls

diffexp2: $(DIFFEXP2_LIBRARY)

$(DIFFEXP2_LIBRARY):
	cmake -S $(DIFFEXP2_DIR) -B $(DIFFEXP2_BUILD_DIR) -G Ninja \
		-DCMAKE_BUILD_TYPE=Release \
		-DCMAKE_OSX_ARCHITECTURES=arm64 \
		-DWOLFRAM_INSTALL_DIR="$(WOLFRAM_INSTALL_DIR)"
	cmake --build $(DIFFEXP2_BUILD_DIR) -j4

verify-symbolic: diffexp2
	@test -n "$(WOLFRAM_KERNEL)" || (echo "No Wolfram kernel found"; exit 2)
	$(WOLFRAM) derivations/verify_boundaries.wls
	$(WOLFRAM) derivations/verify_unequal_de.wls
	DE2_CPP_THREADS=$(DE2_CPP_THREADS) $(WOLFRAM) derivations/verify_branch_prescription.wls

polylog-comparison:
	@test -n "$(WOLFRAM_KERNEL)" || (echo "No Wolfram kernel found"; exit 2)
	$(WOLFRAM) derivations/verify_polylog_sunset_comparison.wls

boundary:
	$(PYTHON) derivations/maximal_four_boundary_mpmath.py \
		--digits 360 --reported-digits 320 \
		--json-output output/verification/maximal_four_boundary_360.json
	$(PYTHON) derivations/maximal_four_boundary_mpmath.py \
		--digits 400 --reported-digits 330 \
		--json-output output/verification/maximal_four_boundary_400.json \
		--comparison-json output/verification/maximal_four_boundary_360.json \
		--boundary-output output/boundaries/maximal_four_boundary.wl

reproduce-periods: diffexp2 boundary
	@test -n "$(WOLFRAM_KERNEL)" || (echo "No Wolfram kernel found"; exit 2)
	DE2_CPP_THREADS=$(DE2_CPP_THREADS) $(WOLFRAM) derivations/transport_period_matrix.wls
	DE2_CPP_THREADS=$(DE2_CPP_THREADS) $(WOLFRAM) derivations/transport_maximal_four.wls
	$(WOLFRAM) derivations/reconstruct_period_constants.wls
	$(WOLFRAM) derivations/verify_period_coaction.wls
	$(WOLFRAM) derivations/verify_sectorwise_deformation.wls
	$(WOLFRAM) derivations/verify_one_loop_deformation.wls
	$(WOLFRAM) derivations/verify_discontinuity_cut_relations.wls
	$(WOLFRAM) derivations/verify_one_loop_comparison.wls
	$(WOLFRAM) derivations/verify_polylog_sunset_comparison.wls

reproduce-monodromies: diffexp2
	@test -n "$(WOLFRAM_KERNEL)" || (echo "No Wolfram kernel found"; exit 2)
	SUNRISE_MONODROMY_PRECISION=400 \
	SUNRISE_MONODROMY_EPS_ORDER=8 \
	SUNRISE_MONODROMY_DELTA_EXPONENT=150 \
	SUNRISE_MONODROMY_EXPANSION_ORDER=210 \
	SUNRISE_MONODROMY_SPATIAL_ORDER=42 \
	SUNRISE_MONODROMY_LARGE_X=10000 \
	SUNRISE_MONODROMY_REQUIRED_DIGITS=100 \
	SUNRISE_MONODROMY_RUN_CONTROL=1 \
	DE2_CPP_THREADS=$(DE2_CPP_THREADS) \
	$(WOLFRAM) derivations/transport_path_discontinuities.wls
	DE2_CPP_THREADS=$(DE2_CPP_THREADS) $(WOLFRAM) derivations/refine_direct_physical_return.wls
	DE2_CPP_THREADS=$(DE2_CPP_THREADS) $(WOLFRAM) derivations/build_regular_period_basis.wls
	DE2_CPP_THREADS=$(DE2_CPP_THREADS) $(WOLFRAM) derivations/transport_sequential_discontinuities.wls
	DE2_CPP_THREADS=$(DE2_CPP_THREADS) $(WOLFRAM) derivations/verify_transported_discontinuity_quotient.wls

reproduce: verify-symbolic reproduce-periods reproduce-monodromies paper verify-results

differential-equation:
	@test -n "$(WOLFRAM_KERNEL)" || (echo "No Wolfram kernel found"; exit 2)
	$(WOLFRAM) derivations/generate_unequal_de.wls

clean-tex:
	rm -f $(PDF_DIR)/main.aux $(PDF_DIR)/main.log $(PDF_DIR)/main.out
	rm -f $(PDF_DIR)/main.pdf $(PDF_DIR)/main.toc
