# TDA-Parkinson
Application of Topological Data Analysis (TDA) for Parkinson's diseases 

Classical Mapper: Pipeline overview

Neuron-based Classical Mapper is a MATLAB-based pipeline that applies Topological Data Analysis (TDA) to neuronal membrane-potential time series using their smoothed Fourier power spectra.
The pipeline analyses healthy and Parkinsonian globus pallidus internus (GPi) neuronal activity separately. Each neuron is represented by its frequency spectrum, and pairwise spectral distances are calculated. A two-dimensional t-SNE embedding is used as the Mapper lens, followed by overlapping cover construction and DBSCAN clustering. The resulting Mapper graphs reveal how neurons are grouped and connected based on their spectral characteristics.
1. Pipeline workflow

Input: Neuronal membrane-potential time series (samples × neurons)

Processing pipeline:

   1. Load neuronal time series

      Healthy and Parkinsonian datasets
      First 244 neurons from each condition
      Sampling interval: 0.1 ms

   2. Compute smoothed Fourier power spectra

      Remove mean from each neuronal time series
      Apply Fast Fourier Transform (FFT)
      Calculate one-sided power spectra
      Apply Gaussian smoothing with a window of 15 points

  3. Construct spectral representations

     One neuron per row
     One frequency bin per column
     Standardise spectral features using z-score normalisation for t-SNE

  4. Calculate pairwise spectral distances

     Compute integrated L1 distances between original smoothed spectra
     Use trapezoidal numerical integration

  5. Generate Mapper lens

     Apply t-SNE to standardised spectra
     Reduce spectral data to two dimensions
     Perplexity: 30

  6. Construct overlapping cover

     Divide two-dimensional t-SNE space into overlapping rectangular bins
     Number of bins per dimension: 6
     Overlap fraction: 30%

  7. Cluster neurons within each cover bin

     Apply DBSCAN using precomputed spectral distances
     Minimum points: 2
     Distance threshold: 10th percentile of all pairwise spectral distances

  8. Construct Classical Mapper graph

     Each DBSCAN cluster becomes a Mapper node
     Nodes are connected when they share at least one neuron
     Node size represents number of neurons
     Node colour represents mean dominant frequency

  9. Visualise healthy and Parkinsonian conditions

     Generate separate t-SNE visualisations
     Generate separate Mapper graphs
     Apply common frequency colour scale for comparison

 10. Export results

     t-SNE plots for both conditions
     Mapper graph figures for both conditions
