# Predicting obesity-related phenotypes from the human gut microbiome

Interpretable machine learning on 16S rRNA OTU profiles from the MetaHIT cohort, used to classify obesity-related phenotypes and to rank the microbial clusters that drive each prediction with SHAP.

This repository accompanies the paper:

> Sánchez-Cárdenas, I.-T., Cárdenas, M.-I. *Predicting Obesity-Related Phenotypes from the Human Gut Microbiome Using Machine Learning.* CIABiomed 2025, Springer LNCS vol. 16148. https://doi.org/10.1007/978-3-032-10661-2_39


<img width="1906" height="1020" alt="image" src="https://github.com/user-attachments/assets/4ee5c566-881e-4c8d-a4fa-5622de3b570b" />

---

## Study summary

- **Data:** 16S rRNA amplicon data from the MetaHIT cohort (ENA accession ERP003612), originally profiled by Le Chatelier et al. (2013) using metagenomic sequencing. The 16S data for the same individuals is used here.
- **Samples:** 518 samples retained after quality control (Section 2.2 of the paper).
- **Features:** OTU clusters (`HL-*` columns), 58 in the raw dataset.
- **Target:** binary phenotype. Healthy (D006262) is coded 0; non-healthy (D050177 overweight, D009765 obesity) is coded 1.
- **Models:** XGBoost, LightGBM, Random Forest, CatBoost, GBM, Logistic Regression, Gaussian Naive Bayes (and SVM in the paper's methods).
- **Evaluation:** nested 5×5 stratified cross-validation. SMOTE is applied only to training folds. Feature selection with SHAP is done within each fold, followed by a fold-wise consensus of the top 20 OTUs.

<img width="1895" height="753" alt="image" src="https://github.com/user-attachments/assets/09313eab-8d1d-4cd7-a8d4-ccda48cb17c3" />


## Results

Nested 5×5 cross-validation, mean ± standard deviation across outer folds (Table 1 of the paper):

| Model | ROC AUC | PR AUC | Accuracy | F1-score |
|---|---|---|---|---|
| RandomForest | 0.678 ± 0.039 | 0.832 ± 0.044 | 0.698 ± 0.038 | 0.805 ± 0.027 |
| CatBoost | 0.674 ± 0.056 | 0.831 ± 0.055 | 0.706 ± 0.033 | 0.809 ± 0.018 |
| LightGBM | 0.667 ± 0.036 | 0.826 ± 0.041 | 0.682 ± 0.029 | 0.783 ± 0.025 |
| XGBoost | 0.646 ± 0.049 | 0.811 ± 0.051 | 0.678 ± 0.020 | 0.782 ± 0.014 |
| GBM | 0.610 ± 0.038 | 0.794 ± 0.036 | 0.639 ± 0.038 | 0.751 ± 0.027 |
| Logistic Regression | 0.587 ± 0.050 | 0.765 ± 0.036 | 0.420 ± 0.147 | 0.280 ± 0.321 |
| Naive Bayes | 0.580 ± 0.075 | 0.741 ± 0.048 | 0.580 ± 0.079 | 0.673 ± 0.090 |

Random Forest and CatBoost are statistically indistinguishable on this dataset, given the overlapping uncertainties.

### Biological interpretation

The top 20 SHAP-ranked OTU clusters are mostly from the phylum Firmicutes, especially Clostridiales (families Clostridiaceae, Lachnospiraceae and Ruminococcaceae). One cluster (HL-17) is annotated as *Odoribacter* (Bacteroidetes). Several clusters are only annotated to the order Clostridiales. The full list with taxonomy is in [`data/results/FINAL_shap_top20_features_with_taxonomy.csv`](data/results/FINAL_shap_top20_features_with_taxonomy.csv).

These results are associations in a cross-sectional dataset. They do not establish causality.

## Repository structure

```text
microbiome_obesity/
├── paper/
│   └── Sanchez-Cardenas_Cardenas_CIABiomed2025.pdf   # Paper (final version)
├── data/
│   ├── 01_exploratory_analysis.ipynb                 # Exploratory analysis, earlier pipeline (see Code status)
│   ├── 02_binary_benchmark_shap.ipynb                # Binary benchmark with SMOTE inside folds and SHAP selection
│   ├── eda.py                                        # Script version of the exploratory analysis
│   ├── download_samples.sh                           # Download script for the sequencing runs
│   ├── metadata.xlsx, bioproj.csv, filtered_samples.csv, ...   # Metadata and curated tables
│   ├── data_description                              # Description of the source dataset
│   ├── results/                                      # Nested CV metrics and final SHAP features
│   └── figures/                                      # Figures used in the paper
├── figures/                                          # Additional figures
└── README.md
```

## Reproducibility

The raw sequencing data are not included. The paper's data come from ENA accession ERP003612. The notebooks use the derived tables stored in `data/`.

To re-run the analysis:

1. Create a Python environment (Python 3.10 or later). The notebooks import `numpy`, `pandas`, `scikit-learn`, `imbalanced-learn`, `xgboost`, `lightgbm`, `catboost`, `shap`, `matplotlib` and `openpyxl` (for `metadata.xlsx`). A `requirements.txt` is not yet provided.
2. Run `data/02_binary_benchmark_shap.ipynb`, which contains the binary benchmark with SMOTE applied inside each training fold.
3. The nested CV outputs are in `data/results/`.

All models use `random_state=42`. Trained model files (`.pkl`) and `catboost_info/` are generated locally and are not tracked.

## Code status

The paper is the reference. The notebooks in this repository evolved during the project, so the following points should be checked before re-running:

- `data/results/` contains the nested CV outputs that match Table 1 and the top-20 features in Table 2 of the paper.
- `01_exploratory_analysis.ipynb` is an earlier exploratory analysis. It uses three classes (Healthy, Obese, Overweight) and leave-one-out cross-validation. These results are **not** reported in the paper.
- Some files in `data/` (for example `model_metrics_summary.csv`, and the `FIG3_*`/`fig3_*` tables) come from other runs and are not the numbers reported in the paper.

## Limitations

- The sample is relatively small and comes from a single cohort, which limits generalisability.
- The data are cross-sectional, so no causal or longitudinal conclusions can be drawn.
- Only 16S rRNA-derived taxonomic profiles are used, which does not capture microbial function, gene expression or metabolic output.

<img width="1907" height="752" alt="image" src="https://github.com/user-attachments/assets/49b93841-e046-4ad6-8a35-a2bb30c4a880" />

## Citation

If you use this code or the results, please cite:

```bibtex
@inproceedings{sanchezcardenas2025obesity,
  title     = {Predicting Obesity-Related Phenotypes from the Human Gut Microbiome Using Machine Learning},
  author    = {S{\'a}nchez-C{\'a}rdenas, Ivon-Teresa and C{\'a}rdenas, Martha-Ivon},
  booktitle = {CIABiomed 2025},
  series    = {Lecture Notes in Computer Science},
  volume    = {16148},
  publisher = {Springer},
  doi       = {10.1007/978-3-032-10661-2_39}
}
```

## References

- Le Chatelier, E., et al. Richness of human gut microbiome correlates with metabolic markers. *Nature* 500, 541–546 (2013). https://doi.org/10.1038/nature12506
- ENA accession ERP003612 (MetaHIT 16S rRNA amplicon data).
