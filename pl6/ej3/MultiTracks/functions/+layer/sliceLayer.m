classdef sliceLayer < nnet.layer.Layer
    % Permite leer la capa que agrupa canales en los pesos de MATLAB R2021a.
    properties
        connectID
        groups
        group_id
    end

    methods
        function salida = predict(capa, entrada)
            n = size(entrada,3) / capa.groups;
            canales = (capa.group_id - 1)*n + (1:n);
            salida = entrada(:,:,canales,:);
        end
    end
end
