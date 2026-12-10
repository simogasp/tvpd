function out = mplot(axes, varargin)
    out = [];
    for i=1:length(axes)
        out(i) = plot(axes(i), varargin{1:end});
    end
end