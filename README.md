# Beyond Infrastructure: The Role of Digital Readiness in Shaping International ICT Trade

## Requirements

- Python 3.10 or later with a Jupyter-compatible editor. Install the packages with `python -m pip install -r requirements.txt`.
- Stata 18 with `ftools`, `reghdfe`, `ppmlhdfe` and `asdoc`.

## Replication

The data sources are described in the article and its appendix. Data files are excluded from this repository.

1. Place `ICT_EX.csv`, `ICT_serv_ex.csv`, `WDI.csv`, `WDI_infra.csv` and `ftri.csv` in `data/raw/`. Create `data/processed/` if needed.
2. Run `notebooks/01_data_preparation.ipynb` to prepare the trade panel and country-level indicators.
3. Run `notebooks/02_pca_infrastructure.ipynb` to construct a common infrastructure index for exporters and importers and generate `data/processed/dist_ict_final.csv`.
4. In Stata, set the working directory to the repository root and run `do "stata/dist_ict.do"`.

The tables and PCA diagnostics are saved in `outputs/tables/` and the figures in `outputs/figures/`. Stata displays the Wald tests for Table 5 in the Results window.

The original empirical analysis was conducted in 2025, using data available at the time, covering the period up to 2024. Subsequent revisions of the source datasets may result in minor differences in replicated results.

## License

The replication materials are distributed under the
[Creative Commons Attribution 4.0 International License](https://creativecommons.org/licenses/by/4.0/).
