function out = mline(axes, varargin)
    out = [];
    for i=1:length(axes)
        out(i) = line(varargin{1:end}, 'Parent', axes(i));
    end
end