function out = mimagesc(axes, varargin)
    out = [];
    for i=1:length(axes)
        out(i) = imagesc(varargin{1:end}, 'Parent', axes(i));
    end
end