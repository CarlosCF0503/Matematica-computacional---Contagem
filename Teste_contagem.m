% === Laboratório Vivo - Trilha 2: Contagem de Objetos ===

% Garante que o pacote de imagem está carregado
pkg load image;

clear all; close all; clc;

% --- 1. Leitura e Preparação ---
disp("Carregando imagem...");
img_rgb = imread('moedas5.jpeg'); % Curador de dados prepara isso
img_gray = rgb2gray(img_rgb);

% --- 2. Pré-processamento ---
% PONTO DE INTERAÇÃO: Tamanho do filtro (ex: [3 3], [5 5])
tamanho_filtro = [5 5];
disp(["Aplicando filtro de mediana: " num2str(tamanho_filtro(1)) "x" num2str(tamanho_filtro(2))]);
img_filtrada = medfilt2(img_gray, tamanho_filtro);

% --- 3. Segmentação (Limiarização) ---
% PONTO DE INTERAÇÃO: Valor do limiar (0.0 a 1.0)
% Usamos Otsu como padrão, mas podemos sobrescrever
limiar_auto = graythresh(img_filtrada);
disp(["Limiar automático (Otsu) calculado: " num2str(limiar_auto)]);

% A plateia pode escolher o limiar!
% limiar_manual = 0.4; % Descomente para teste manual
% img_bw = imbinarize(img_filtrada, limiar_manual);

img_bw = im2bw(img_filtrada, limiar_auto);
% --- 4. Pós-processamento (Morfologia) ---
% PONTO DE INTERAÇÃO: Tamanho mínimo do objeto (ex: 50, 150)
pixel_minimo = 100;
disp(["Removendo objetos menores que " num2str(pixel_minimo) " pixels..."]);
img_limpa = bwareaopen(img_bw, pixel_minimo);

disp("Preenchendo buracos internos...");
img_final_bw = imfill(img_limpa, 'holes');

% --- 5. Separação de Objetos (Watershed) ---
% Etapa crucial para separar moedas que estão se tocando.

disp("Calculando transformação de distância...");
% 1. Calcula a distância de cada pixel branco até o pixel preto mais próximo
D = bwdist(~img_final_bw);

% 2. Negamos a distância (centros das moedas viram "vales" ou "bacias")
D_neg = -D;

% 3. Aplicamos o Watershed para encontrar as "barragens" (linhas de separação)
% Isso pode criar "barragens" indesejadas em moedas únicas (over-segmentation)
% Para evitar isso, suavizamos os mínimos (imhmin)
% Tente ajustar o '1' (ex: 0.5, 1.5) se separar muito ou pouco
D_min = imhmin(D_neg, 1.4);
L = watershed(D_min);

disp("Aplicando linhas de separação (Watershed)...");
% 4. Aplicamos as linhas de separação (L == 0) na nossa imagem binária
img_separada = img_final_bw;
img_separada(L == 0) = 0;

% --- 5. Extração e Contagem (AGORA na imagem separada) ---
[matriz_rotulada, num_objetos] = bwlabel(img_separada, 8); % 8-conectividade

disp("Contagem finalizada!");

% --- 6. Visualização e Validação ---
% (O seu código de visualização abaixo funcionará,
% mas você pode querer adicionar uma visualização da imagem separada)

figure(1);
subplot(2, 2, 1);
imshow(img_rgb);
title('1. Imagem Original');

subplot(2, 2, 2);
imshow(img_filtrada);
title(['2. Pós-Filtro (' num2str(tamanho_filtro(1)) 'x' num2str(tamanho_filtro(2)) ')']);

subplot(2, 2, 3);
% Vamos mostrar a imagem *antes* do watershed para diagnóstico
imshow(img_final_bw);
title(['3. Binária Pós-Limpeza (Antes Watershed)']);

subplot(2, 2, 4);
% Mostra os objetos rotulados e coloridos (agora corrigidos)
imshow(label2rgb(matriz_rotulada, 'jet', 'k', 'shuffle'));
title(['4. Contagem Final: ' num2str(num_objetos) ' objetos']);
