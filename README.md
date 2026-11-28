# FTIR Spectrum Analysis – MATLAB

## 1. Overview

This MATLAB script reads PerkinElmer FTIR `.sp` files, extracts spectral data, and generates individual and combined CSV files along with comparison plots.

The current version is configured to compare two sample groups:

- **E15:** Three measurements
- **E30:** Three measurements

A total of six measurements are processed. 

## 2. Requirements

- MATLAB
- Original PerkinElmer `.sp` measurement files
- MATLAB script containing the main code and local functions

No additional MATLAB toolbox is required for the operations used in this script.

## 3. Input Files

The filenames are specified in the `files` variable:

```matlab
files = {'E15.1.1', 'E15.2.2', 'E15.3.3', ...
         'E30.1.1', 'E30.2.2', 'E30.3.3'};
```

The script searches for the specified filenames and their `.sp` extensions. It can also search for files with a matching root name followed by an underscore (e.g., `E30.1_001.sp`).

**Important:** The input files must be accessible from MATLAB's current working directory or the specified file path.

## 4. How to Run

1. Place the `.sp` files in the MATLAB working directory.
2. Open the FTIR MATLAB script.
3. Update the `files` list according to the measurement filenames.
4. Check the spectral point count (`N`) if the measurement range or resolution changes.
5. Run the script.

The script automatically searches for the data block in each `.sp` file and extracts the spectral values.

## 5. Data Processing

The script performs the following operations:

- Reads binary data from PerkinElmer `.sp` files.
- Extracts transmittance values.
- Creates a wavenumber axis ranging from 4000 to 450 cm⁻¹.
- Interpolates measurements when their number of data points differs from the expected value.
- Groups measurements according to their sample labels (e.g., E15 and E30).
- Calculates the mean spectrum and standard deviation for each group.

The binary data extraction is handled by the local function `readPerkinElmerSp()`.

## 6. Generated Outputs

### CSV Files

**Individual CSV files**

Each measurement generates a separate CSV file containing:

- `Wavenumber`: Wavenumber values (cm⁻¹).
- `Transmittance`: Corresponding transmittance values.

Example:
- `E15.1.1_FTIR.csv`
- `E15.2.2_FTIR.csv`
- `E30.1.1_FTIR.csv`

**Combined CSV file**

`All_FTIR_E15_E30.csv`

Contains the wavenumber axis and all successfully extracted spectra in separate columns. This file is useful for further analysis and comparison.

### PNG / Figure Outputs

The script generates two MATLAB figures:

**Figure 1 – All Spectra**

Displays all individual E15 and E30 measurements on the same graph.

- E15 measurements: Blue shades.
- E30 measurements: Red shades.

**Figure 2 – Group Averages**

Displays the mean spectrum of each group together with its standard deviation (± SD).

- E15 group average
- E30 group average
- Shaded areas representing standard deviation

The figures can be exported from MATLAB as PNG files.

## 7. Important Parameters

| Parameter | Description |
|---|---|
| `files` | Input measurement filenames |
| `N` | Expected number of spectral data points |
| `x` | Wavenumber axis (4000–450 cm⁻¹) |
| `outCsv` | Name of the combined CSV output |
| `groupColors` | Colors used for E15 and E30 |
 
If the measurement range or resolution changes, the wavenumber axis and expected number of points should be checked.

## 8. Notes and Limitations

- The script is currently configured for the structure of the provided PerkinElmer `.sp` files.
- If the binary file format changes, the data extraction function may need modification.
- Missing or unreadable files are reported in the MATLAB Command Window.
- Interpolation is used when the number of data points differs between measurements.
- The standard deviation indicates the variation between measurements; it should not be interpreted as a direct measure of sample homogeneity.
- FTIR spectra can provide information about chemical composition, functional groups, and possible structural differences. Further interpretation is required before drawing conclusions about sample homogeneity.

## 9. Purpose of the Analysis

The generated spectra and CSV files are intended to support:

- Comparison of repeated measurements.
- Evaluation of spectral consistency within each sample group.
- Identification of similarities and differences between E15 and E30.
- Further investigation of sample composition and possible homogeneity differences.
