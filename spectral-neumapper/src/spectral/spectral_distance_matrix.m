function D = spectral_distance_matrix(X, faxis)
% SPECTRAL_DISTANCE_MATRIX  Pairwise L1 distance between spectra, integrated
% over frequency with the trapezoidal rule.
%
%   D(i,j) = trapz(faxis, abs(X(i,:) - X(j,:)))
%
% Inputs:
%   X     : (n, nFreq) one spectrum per row
%   faxis : (1, nFreq) frequency axis in Hz
% Output:
%   D     : (n, n) symmetric distance matrix with zero diagonal

n = size(X,1);
D = zeros(n,n);
for i = 1:n
    for j = i:n
        d = trapz(faxis, abs(X(i,:) - X(j,:)));
        D(i,j) = d;
        D(j,i) = d;
    end
end
end
