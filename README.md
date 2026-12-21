# TDA-Parkinson
Application of Topological Data Analysis (TDA) for Parkinson's diseases 

# Classical Mapper

## Table of contents

- [Overview](#overview)
- [Pipeline overview](#pipeline-overview)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Using your own data](#using-your-own-data)
- [Mapper parameters](#mapper-parameters)
- [Spectral processing](#spectral-processing)
- [Mapper graph construction](#mapper-graph-construction)
- [Outputs](#outputs)
- [Notes](#notes)
- [Repository layout](#repository-layout)
- [Research application](#research-application)
- [Citing](#citing)
- [License](#license)


## Overview 

This project applies Topological Data Analysis (TDA) using the Classical Mapper algorithm to investigate the spectral characteristics of neuronal activity in healthy and Parkinsonian globus pallidus internus (GPi) datasets.

The pipeline accepts neuronal membrane-potential time series, computes smoothed Fourier power spectra and constructs Mapper graphs based on spectral similarities between neurons.

Each neuron is represented by its frequency spectrum. Pairwise spectral distances are calculated using frequency-integrated L1 distance, while t-distributed Stochastic Neighbour Embedding (t-SNE) provides a two-dimensional lens for Mapper construction.

Overlapping cover regions are generated in the t-SNE space, and Density-Based Spatial Clustering of Applications with Noise (DBSCAN) identifies groups of spectrally similar neurons within each region.

The resulting Mapper graphs represent neuronal clusters as nodes and connect nodes when they share neurons.

Healthy and Parkinsonian conditions are analysed separately using the same Mapper parameters.


## Pipeline overview
Neuronal time series (samples × neurons)

- Smoothed Fourier power spectra (one per neuron)
- Spectral matrix (neurons × frequency bins)
- Z-score normalisation
- t-SNE embedding (2D Mapper lens)
- Overlapping rectangular cover (6 × 6 bins)
- DBSCAN clustering within each cover region using precomputed spectral distances
- Classical Mapper graph (nodes = neuronal clusters, edges = shared neurons)
- Node sizes and mean dominant frequencies
- Healthy and Parkinsonian Mapper graphs + t-SNE visualisations

Pairwise spectral distances are calculated independently from the original smoothed spectra using frequency-integrated L1 distance and supplied to DBSCAN during clustering.

## Requirements

MATLAB with support for tsne, dbscan, graph, smoothdata and exportgraphics

Statistics and Machine Learning Toolbox

MATLAB R2020a or newer recommended

Healthy and Parkinsonian neuronal time-series datasets in .mat format or csv.


## Quick start
1. Open the Classical Mapper MATLAB script.
2. Specify the paths to the healthy and Parkinsonian datasets.
3. Configure the input variable names and neuronal selection.
4. Set the sampling interval and Mapper parameters.
5. Run the script to generate separate Mapper graphs and t-SNE visualisations for both conditions.


## Using your own data

The pipeline expects a matrix of neuronal membrane-potential time series:
- Rows: Time samples
- Columns: Neurons
- Time: Sampling interval specified in milliseconds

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

## Mapper parameters

params.numBins = 6;

params.overlapFrac = 0.3;


params.dbMinPts = 2;

params.dbEps = [];

params.dbEpsQuantile = 0.10;


params.lensDims = 2;

params.tsnePerplexity = 30;

- Cover resolution: Six intervals per t-SNE dimension.
- Cover overlap: Configured overlap fraction of 0.3.
- Clustering: DBSCAN using precomputed spectral distances.
- DBSCAN epsilon: 10th percentile of all pairwise spectral distances.
- DBSCAN minimum points: Two.
- Mapper lens: Two-dimensional t-SNE embedding.


## Spectral processing
For each neuronal time series:
1. Remove the mean membrane potential.
2. Compute the Fast Fourier Transform (FFT).
3. Calculate the one-sided power spectrum.
4. Apply Gaussian smoothing with a window of 15 points.
5. Store the resulting spectrum as one row of the spectral matrix.

Spectral distances between neurons are calculated as:

d(i,j)=\int |P_i(f)-P_j(f)|\,df

where P_i(f) and P_j(f) represent the smoothed power spectra of neurons i and j.

The integral is approximated using MATLAB's trapezoidal integration function:

Q(i,j) = trapz(faxis, abs(Spec(i,:) - Spec(j,:)));

## Mapper graph construction

The Classical Mapper graph is constructed through the following steps:

1. Apply z-score normalisation to the spectral matrix.
2. Generate a two-dimensional t-SNE embedding.
3. Partition the embedding into overlapping rectangular cover regions.
4. Apply DBSCAN within each cover region using the precomputed spectral distance matrix.
5. Represent each resulting cluster as a Mapper node.
6. Connect two nodes when they contain at least one common neuron.

Each Mapper node is characterised by:
- Node size: Number of neurons belonging to the cluster.
- Node position: Mean t-SNE coordinates of its neurons.
- Node colour: Mean dominant frequency of its neurons.

## Outputs

The pipeline generates the following figures in the current MATLAB working directory.

| File | Content | 
|:----------|:-----------:|
| t-SNE_Healthy.png | t-SNE embedding of healthy neurons coloured by dominant frequency | 
| t-SNE_PD.png | t-SNE embedding of Parkinsonian neurons coloured by dominant frequency | 
| Mapper_Graph_Healthy.png | Classical Mapper graph for healthy neurons | 
| Mapper_Graph_PD.png | Classical Mapper graph for Parkinsonian neurons |

All figures are exported at 300 dpi.

The MATLAB workspace also contains:

| Variable | Content | 
|:----------|:-----------:|
| outH | Classical Mapper results for healthy neurons | 
| outP | Classical Mapper results for Parkinsonian neurons | 
| Spec | Smoothed Fourier spectra | 
| SpecZ | Z-score-normalised spectral matrix |
| Q | Pairwise spectral distance matrix | 
| Lens | Two-dimensional t-SNE coordinates | 
| NodeList | Neuronal membership of each Mapper node | 
| NodeSizes | Number of neurons per node |
| NodeMeanDomFreq | Mean dominant frequency of each node | 
| G | Mapper graph connectivity | 
| NumNodes | Number of Mapper nodes | 
| NumEdges | Number of graph edges |


## Notes

- Spectral distance: trapz(faxis, abs(Spec(i,:) - Spec(j,:))).
- Spectral normalisation: Z-score normalisation is applied before t-SNE, but original smoothed spectra are used for distance calculations.
- Dominant frequency: Determined from the maximum spectral power, excluding the zero-frequency bin.
- Graph connectivity: Mapper nodes are connected when they share at least one neuron.
- Node colouring: Mean dominant frequency, using the turbo colour map.
- Common colour scale: Both conditions use a fixed 0–80 Hz colour scale.
- Reproducibility: The random seed is initialised using rng(7).
- Condition comparison: Healthy and Parkinsonian datasets are analysed independently.
- Cover implementation: The current cover uses step = (1 - overlapFrac) * binSize, with binSize = span / numBins.
- Noise handling: If DBSCAN labels all neurons in a cover region as noise, the implementation retains the entire region as one Mapper node.
- Graph handling: Isolated Mapper nodes may be omitted from MATLAB's graph object when constructing G from the edge list.


## Repository layout

The current implementation is contained in a single MATLAB script with the following functions:

| Function | Description | 
|:----------|:-----------:|
| Main script | Loads healthy and Parkinsonian datasets, executes the pipeline and exports figures | 
| neuron_mapper_spectral | Computes spectra, spectral distances, t-SNE embeddings and Mapper graphs | 
| fourierspect2 | Computes Gaussian-smoothed Fourier power spectra | 
| make_cover_bins | Constructs overlapping rectangular cover regions |
| plot_mapper_graph_neurons | Visualises Mapper graphs using node size and dominant frequency | 


## Research application

This Classical Mapper pipeline is designed to investigate the spectral organisation of neuronal activity in healthy and Parkinsonian GPi datasets.

It enables visual comparison of:

- Neuronal clustering based on Fourier spectral characteristics.
- Topological connectivity between neuronal groups.
- Distribution of dominant frequencies across Mapper nodes.
- Differences in Mapper graph organisation between healthy and Parkinsonian conditions.

## Citing

If you use this Classical Mapper pipeline in your research, please cite this repository (using GitHub's "Cite this repository" button if CITATION.cff is available) and the original Mapper paper:

### Original Mapper method:

Singh, G., Mémoli, F., & Carlsson, G. (2007). Topological Methods for the Analysis of High Dimensional Data Sets and 3D Object Recognition. Eurographics Symposium on Point-Based Graphics.

### Repository:


https://github.com/kostas-rostock/TDA-Parkinson

A repository-specific citation can be added once the authors, release version and publication details are confirmed.


## License

The Classical Mapper pipeline is implemented in MATLAB using built-in functions and the Statistics and Machine Learning Toolbox.


The code is based on the classical Mapper methodology described by Singh et al. (2007).


Please refer to the repository's LICENSE file for applicable licensing terms.

















