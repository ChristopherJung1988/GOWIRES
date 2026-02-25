# GOWIRES v1.0: Global dataset of onshore wind turbines with site-specific historical (1989–2018) and future (2030–2059) wind resources (416,417 sites, 89 countries)

Welcome to the companion repository for the GOWIRES data descriptor (submitted to *Scientific Data*).  
It documents the full processing workflow used to assemble a global onshore wind-turbine dataset and the accompanying resource estimates.

---

## Overview

GOWIRES combines openly accessible wind-turbine locations from OpenStreetMap with official national registers and global wind-resource products.  
The resulting data set contains, 416,417 rows representing wind turbines distributed worldwide. For each wind turbine, there are 74 columns organized into five main categories.
> Note: The repository provides products that can be redistributed under the respective licences.  

---

## Repository structure

README.txt                – this file
LICENSE                   – license for the original content released here
NOTICE.txt                – attribution and license notes for third-party datasets
Metadata.xlsx		  - Metadata
GOWIRES_analysis.m        - Matlab Helper script

---

## Source data and licences

| Source (link) | Custodian | Licence / terms | Required attribution / notice |
|---------------|-----------|-----------------|-------------------------------|
| OpenStreetMap (wind-generator features) | OpenStreetMap contributors | Open Database Licence (ODbL) 1.0 | © OpenStreetMap contributors. Reuse permitted under ODbL 1.0. See <https://www.openstreetmap.org/copyright>. |
| Marktstammdatenregister (Germany) | Bundesnetzagentur | Nutzungsbedingungen des MaStR-Portals DL-DE->BY-2.0|https://www.govdata.de/dl-de/by-2-0|
| Éolien terrestre (France) | Ministère de la Transition Écologique / BRGM | Licence Ouverte / Open Licence | Contains information © Ministère de la Transition Écologique / BRGM, licensed under the Open Licence (Etalab). Modifications have been made; the original providers are not responsible for the use herein. |
| Vindbrukskollen (Sweden) | Länsstyrelserna | Creative Commons Attribution 4.0 (CC BY 4.0) | Contains data © Counties Administrative Boards (Länsstyrelserna), licensed under CC BY 4.0. Changes were made; no endorsement implied. |
| Canadian Wind Turbine Database | Natural Resources Canada | Open Government Licence – Canada | Contains information licensed under the Open Government Licence – Canada. Adapted from data provided by Natural Resources Canada. Modifications have been made; the Government of Canada is not responsible for the analyses presented. |
| U.S. Wind Turbine Database (USWTDB) | U.S. Geological Survey, U.S. Department of Energy, Lawrence Berkeley National Laboratory | Public domain (US Government works) | Contains data from USWTDB. The USGS, DOE and LBNL request acknowledgement and provide no warranty; the data have been modified for this study. |
| Copernicus Global Land Service: Land Cover 100 m | Copernicus / European Union | Creative Commons Attribution 4.0 (CC BY 4.0) | Contains modified Copernicus Service information © European Union, 2020. |
| USGS 250 m DEM | U.S. Geological Survey | Public domain (US Government works) | USGS makes no warranty, expressed or implied. |
| CMIP6 climate-model output (daily winds) | CMIP6 modelling groups | CMIP6 Data Policy | Data were obtained via authorised portals. Derived quantile statistics are provided; users must respect the CMIP6 terms (<https://www.wcrp-climate.org/wgcm-cmip/cmip6-citation-service>). |


For precise legal wording, see [`NOTICE.txt`](NOTICE.txt).

---

## Processing steps (short summary)

1. OSM aggregation:
   - Query wind-generator features using QGIS QuickOSM (`generator:source=wind`, `plant:source=wind`).  
   - Merge country-/region-level exports into a global layer.

2. Cleaning & filters:
   - Remove vertical-axis (`type=vertical_axis`) and `small_installation` entries.  
   - Deduplicate.

3. Integration of national registers:
   - Join national datasets (France, Sweden, Canada, USA, Germany) and cross-check completeness against OSM.  
   - Append missing locations from validated national sources.  

4. Attribute augmentation:
   - Merge technical attributes (rotor diameter, hub height, rated power) and national inventories.  
   - Compute specific rating when rotor diameter and rated power are present.

5. Site-characteristic sampling:
   - Sample elevation (USGS 250 m DEM), slope and aspect (ArcGIS *Slope* and *Aspect*) and land cover (Copernicus 100 m).  

6. Wind-resource statistics:
   - Convert GloWiSMo Kappa parameters to Weibull parameters via synthetic sampling and maximum likelihood.  
   - Derive mean wind speed and mean wind power density.  
   - For future scenarios (SSP2-4.5 / SSP5-8.5), perform quantile-mapping downscaling using CMIP6 daily 10 m winds.

Detailed steps are documented in the data descriptor paper.

---

## Usage and redistribution

- The harmonized layers are released under the license specified in `LICENSE`, **provided that the original source terms (see table above) are respected**.
- Cite all original data providers when reusing or publishing derived outputs. Suggested acknowledgement text for each source is given in `NOTICE.txt`.

---

## Citation

If you use the GOWIRES data please cite the data descriptor (details will be added when the article is accepted) and acknowledge the original data providers:

Author(s). Title (Year).  DOI. 

Contains data from: Bundesnetzagentur (MaStR), Ministère de la Transition Écologique / BRGM (GéoRisques), Länsstyrelserna (Vindbrukskollen), Natural Resources Canada, USGS / DOE / LBNL (USWTDB), OpenStreetMap contributors, Copernicus Land Service, GloWiSMo, CMIP6 modelling groups, etc. The data have been modified for the purposes of this study. 


---

## Disclaimer

All processing steps and derived datasets are provided “as is”. The authors of GOWIRES, and the original data custodians, make no warranties about completeness, accuracy or suitability for any particular purpose.  
Use at your own risk and observe all legal requirements when redistributing subsets or derivatives.

---

## Contact

For questions, suggestions or bug reports, please contact:

Christopher Jung and Dirk Schindler
Chair of Environmental Meteorology, University of Freiburg
christopher.jung@mail.unr.uni-freiburg.de

---

Thank you for using GOWIRES! Contributions (issues, pull requests) and feedback are welcome.