function mhold(axes, varargin)
    for i=1:length(axes)
        hold(axes(i), varargin{1:end});
    end
end