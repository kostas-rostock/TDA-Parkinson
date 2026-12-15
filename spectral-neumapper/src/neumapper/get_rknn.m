function g = get_rknn(X,options)
% Function get_rknn
% Modified: kNN search uses a trapezoidal-L1 spectral distance over options.faxis
% instead of options.metric. See NOTICE.md.
% Inputs:
% 
% X : (num_obs, num_features) data matrix.
% options : struct containing several parameters.
%       - metric     : 'euclidean', 'cityblock', etc (see choices for pdist)    
%       - k          : int, parameter for reciprocal nearest neighbor graphs
% 
% Outputs:
% g : reciprocal kNN graph.
%%
% for column analysis only
%C = zeros(5001,size(X,2));
%for i=1:size(X,2)
%    [C(:,i),faxis]=fourierspect2(X(:,i),options.t);
%end
%for i = 1:size(C,2)
%    nrm = norm(C(:,i));
%    if nrm > 0
%        C(:,i) = C(:,i)/norm(C(:,i));
%    end
%end

distfunc = @(ZI, ZJ) trapz_distance(ZI, ZJ, options.faxis);
%X = C';
[nnid,~] = knnsearch(X,X,'K',options.k,'Distance',distfunc, 'NSMethod','exhaustive');
%%
% for time analysis
% not to be used for column analysis
%t_scaled = zscore(options.t);
%X_scaled = zscore(X);

%X_knn = [X, sqrt(options.lambda)*options.t];


%[nnid,~] = knnsearch(X_knn,X_knn,'K',options.k,'Distance',options.metric);
%% 
% original code
%[nnid,~] = knnsearch(X,X,'K',options.k,'Distance',options.metric);
n = size(nnid,1);
g = graph;
g = addnode(g,n);
for ii = 1:size(nnid,1)
    v = nnid(ii,:); %get vertices that ii points to
    w = max(nnid(v,:)==ii,[],2); %get vertices that also point back to ii
    e = [repmat(ii,sum(w),1),v(w)']; %build edges
    g = addedge(g,e(:,1),e(:,2));
end
g = simplify(g); % remove self loops
end


%%
function D = trapz_distance(ZI,ZJ, faxis)
    D = zeros(size(ZJ,1),1);
    for j = 1:size(ZJ,1)
        D(j) = trapz(faxis, abs(ZI - ZJ(j,:)));
    end
end