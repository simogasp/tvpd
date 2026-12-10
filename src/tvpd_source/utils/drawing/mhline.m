function out = mhline(axes, varargin)
    out = [];
    for i=1:length(axes)
        out(i) = hline(varargin{1:end}, 'Parent', axes(i));
    end
end