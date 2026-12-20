# TDA-Parkinson
Application of Topological Data Analysis (TDA) for Parkinson's diseases 


## Table of contents

- [Overview](#overview)
- [Installation](#installation)
- [Dataset](#dataset)
- [Methodology](#methodology)
  - [Data preprocessing](#data-preprocessing)
  - [Feature extraction](#feature-extraction)
  - [Mapper algorithm](#mapper-algorithm)
- [Parameters](#parameters)
- [Results](#results)
- [Visualisation](#visualisation)
- [References](#references)
- [License](#license)


# Project name

## Overview 1

Project description.

## Installation

Installation instructions.

## Dataset

Dataset information.

## Methodology

### Data preprocessing

Preprocessing details.

### Feature extraction

Feature extraction details.

### Mapper algorithm

Mapper implementation details.

## Parameters

Parameter descriptions.

## Results

Results and findings.

## Visualisation

Graph visualisations.

## References

Research references.

## License

License information.

| Parameter | Description | Value |
|:----------|:-----------:|------:|
| Neurons | Number of neurons | 244 |
| Overlap | Cover overlap | 30% |
| Intervals | Number of intervals | 10 |


- Data preprocessing
- Feature extraction
- Dimensionality reduction
- Clustering
- Mapper graph construction


1. Load dataset
2. Preprocess signals
3. Compute distance matrix
4. Apply Mapper algorithm
5. Visualise results




Classical Mapper

Topological (Classical Mapper) analysis of neurons through their Fourier power spectra obtained from membrane-potential time series.

The pipeline accepts a matrix of neuronal time series, computes a smoothed power spectrum for each neuron, constructs a Classical Mapper graph using a two-dimensional t-SNE lens and DBSCAN clustering, and visualises neuronal groupings based on spectral similarity.

Healthy and Parkinsonian conditions are analysed separately using the same Mapper parameters.

Pipeline overview

Neuronal time series (samples × neurons)

   -> Smoothed Fourier power spectra (one per neuron)
   
   -> Spectral matrix (neurons × frequency bins)
   
   -> Z-score normalisation
   
   -> t-SNE embedding (2D Mapper lens)
   
   -> Overlapping rectangular cover (6 × 6 bins)
   
   -> DBSCAN clustering within each cover region using precomputed spectral distances
      
   -> Classical Mapper graph (nodes = neuronal clusters, edges = shared neurons)
      
   -> Node sizes and mean dominant frequencies
   
   -> Healthy and Parkinsonian Mapper graphs + t-SNE visualisations
      
Pairwise spectral distances are calculated independently from the original smoothed spectra using frequency-integrated L1 distance and supplied to DBSCAN during clustering.

Requirements

MATLAB with support for tsne, dbscan, graph, smoothdata and exportgraphics

Statistics and Machine Learning Toolbox

MATLAB R2020a or newer recommended

Healthy and Parkinsonian neuronal time-series datasets in .mat format or csv


Quick start

Open the Classical Mapper MATLAB script.

Specify the paths to the healthy and Parkinsonian datasets.

Configure the input variable names and neuronal selection.

Set the sampling interval and Mapper parameters.

Run the script to generate separate Mapper graphs and t-SNE visualisations for both conditions.

Using your own data


The pipeline expects a matrix of neuronal membrane-potential time series:


Rows: Time samples

Columns: Neurons

Time: Sampling interval specified in milliseconds

Example configuration:

healthyFile = 'data/healthy.mat';

pdFile = 'data/parkinsonian.mat';


healthyVar = 'yyq';

pdVar = 'gpi';


T_use_healthy = 20000;

T_use_pd = 10000;


neurons = 1:244;

dt_ms = 0.1;

The pipeline automatically transposes an input matrix when its number of rows is smaller than its number of columns.

Mapper parameters

params.numBins = 6;

params.overlapFrac = 0.3;


params.dbMinPts = 2;

params.dbEps = [];

params.dbEpsQuantile = 0.10;


params.lensDims = 2;

params.tsnePerplexity = 30;

Cover resolution: Six intervals per t-SNE dimension.

Cover overlap: Configured overlap fraction of 0.3.

Clustering: DBSCAN using precomputed spectral distances.

DBSCAN epsilon: 10th percentile of all pairwise spectral distances.

DBSCAN minimum points: Two.

Mapper lens: Two-dimensional t-SNE embedding.

Spectral processing


For each neuronal time series:

Remove the mean membrane potential.

Compute the Fast Fourier Transform (FFT).

Calculate the one-sided power spectrum.

Apply Gaussian smoothing with a window of 15 points.

Store the resulting spectrum as one row of the spectral matrix.

Spectral distances between neurons are calculated as:


d(i,j)=\int |P_i(f)-P_j(f)|\,df
where P_i(f) and P_j(f) represent the smoothed power spectra of neurons i and j.
The integral is approximated using MATLAB's trapezoidal integration function:

Q(i,j) = trapz(faxis, abs(Spec(i,:) - Spec(j,:)));

Mapper graph construction


The Classical Mapper graph is constructed through the following steps:


Apply z-score normalisation to the spectral matrix.

Generate a two-dimensional t-SNE embedding.

Partition the embedding into overlapping rectangular cover regions.

Apply DBSCAN within each cover region using the precomputed spectral distance matrix.

Represent each resulting cluster as a Mapper node.

Connect two nodes when they contain at least one common neuron.


Each Mapper node is characterised by:


Node size: Number of neurons belonging to the cluster.

Node position: Mean t-SNE coordinates of its neurons.

Node colour: Mean dominant frequency of its neurons.

Outputs

Notes

Spectral distance: trapz(faxis, abs(Spec(i,:) - Spec(j,:))).

Spectral normalisation: Z-score normalisation is applied before t-SNE, but original smoothed spectra are used for distance calculations.

Dominant frequency: Determined from the maximum spectral power, excluding the zero-frequency bin.

Graph connectivity: Mapper nodes are connected when they share at least one neuron.

Node colouring: Mean dominant frequency, using the turbo colour map.

Common colour scale: Both conditions use a fixed 0–80 Hz colour scale.

Reproducibility: The random seed is initialised using rng(7).

Condition comparison: Healthy and Parkinsonian datasets are analysed independently.

Cover implementation: The current cover uses step = (1 - overlapFrac) * binSize, with binSize = span / numBins. This does not cover the full t-SNE range and should be corrected for complete coverage.

Noise handling: If DBSCAN labels all neurons in a cover region as noise, the implementation retains the entire region as one Mapper node.

Graph handling: Isolated Mapper nodes may be omitted from MATLAB's graph object when constructing G from the edge list.

Repository layout

Research application


This Classical Mapper pipeline is designed to investigate the spectral organisation of neuronal activity in healthy and Parkinsonian GPi datasets.


It enables visual comparison of:


Neuronal clustering based on Fourier spectral characteristics.

Topological connectivity between neuronal groups.

Distribution of dominant frequencies across Mapper nodes.

Differences in Mapper graph organisation between healthy and Parkinsonian conditions.


Note: Graph metrics, node homogeneity, silhouette scores, component evaluation and frequency-band proportions are not calculated by the current implementation.

Citing

If you use this Classical Mapper pipeline in your research, please cite this repository (using GitHub's "Cite this repository" button if CITATION.cff is available) and the original Mapper paper:


Original Mapper method:


Singh, G., Mémoli, F., & Carlsson, G. (2007). Topological Methods for the Analysis of High Dimensional Data Sets and 3D Object Recognition. Eurographics Symposium on Point-Based Graphics.


Repository:


https://github.com/kostas-rostock/TDA-Parkinson


A repository-specific citation can be added once the authors, release version and publication details are confirmed.

License


The Classical Mapper pipeline is implemented in MATLAB using built-in functions and the Statistics and Machine Learning Toolbox.


The code is based on the classical Mapper methodology described by Singh et al. (2007).


Please refer to the repository's LICENSE file for applicable licensing terms.




