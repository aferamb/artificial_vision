function detector = cargarYOLOv4Tiny(falloComplemento)
% Alternativa cuando MATLAB tiene Vision Toolbox pero falta el complemento.
% Usa los pesos de YOLOv4-tiny publicados por MathWorks para MATLAB R2021a.
if ~strcmp(falloComplemento.identifier, 'nnet_cnn:supportpackages:InstallRequired')
    rethrow(falloComplemento);
end

carpeta = fullfile(tempdir, 'pl6-yolov4-tiny');
pesos = fullfile(carpeta, 'YOLOv4-tiny-coco.mat');
if ~isfile(pesos)
    if ~isfolder(carpeta)
        mkdir(carpeta);
    end
    fprintf('Descargando los pesos de YOLOv4-tiny publicados por MathWorks.\n');
    url = 'https://ssd.mathworks.com/supportfiles/vision/deeplearning/models/yolov4/YOLOv4-tiny-coco.zip';
    zipPesos = websave(fullfile(carpeta, 'YOLOv4-tiny-coco.zip'), url, weboptions('Timeout', 120));
    unzip(zipPesos, carpeta);
end

datos = load(pesos, 'net');
clases = readlines(fullfile(fileparts(mfilename('fullpath')), 'clasesCOCO.txt'), 'EmptyLineRule', 'skip');
% Cada grupo de anclas corresponde a una de las dos salidas de la red.
anclas = {[82 81; 169 135; 319 344]; [27 23; 58 37; 82 81]};
detector = yolov4ObjectDetector(datos.net, clases, anclas, ModelName='tiny-yolov4-coco');
end
