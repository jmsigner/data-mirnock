Red Deer Movement Dataset
================

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.18911728.svg)](https://doi.org/10.5281/zenodo.18911728)

This repository contains an example GPS telemetry dataset of red deer
(*Cervus elaphus*) of 20 individuals for animal movement analysis,
including data preparation and annotation, home range estimation, step
selection analysis.

## Contents

### Data

**Please make sure you cite all data correct, if used for publication**

- `data/env/elevation.tif`: ditigal elevation model of the study area.
- `data/env/esa_worldmap.tif`: ESA worldmap for the study area.
- `data/gps/gps.csv`: Raw location data.
- `data/gps/gps_annotated.rds`: Annotate steps for SSF.

### Scripts

- `src/ssf/1_prepare_steps.R`: Prepare data for fitting an SSF.
- `src/ssf/2_fit_ssf.R`: Fitting an SSF to multiple animals

### Other

- `README.Rmd` — This document

# Citation

- This data set: <https://doi.org/10.5281/zenodo.18911728>

- Zanaga, D., Van De Kerchove, R., Daems, D., De Keersmaecker, W.,
  Brockmann, C., Kirches, G., Wevers, J., Cartus, O., Santoro, M.,
  Fritz, S. , Lesiv, M. , Herold, M., Tsendbazar, N.-E., Xu, P.,
  Ramoino, F., & Arino, O. (2022). ESA WorldCover 10 m 2021 v200.
  10.5281/zenodo.7254221.

- Digital elevation model: <https://doi.org/10.5270/ESA-c5d3d65>
