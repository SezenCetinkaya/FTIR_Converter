clc;
clear;
close all;

%% AYARLAR
files = {'E15.1.1', 'E15.2.2', 'E15.3.3', 'E30.1.1', 'E30.2.2', 'E30.3.3'};

N = 3601;                          % 4000 -> 450 cm-1, 1 cm-1 adim (iki uc dahil)
x = linspace(4000, 450, N)';
outCsv = 'All_FTIR_E15_E30.csv';

numFiles   = numel(files);
allSpectra = NaN(N, numFiles);
validNames = cell(1, numFiles);
groupOf    = cell(1, numFiles);

% Grup renkleri: E15 mavi tonlari, E30 kirmizi tonlari
groupColors = containers.Map( ...
    {'E15', 'E30'}, ...
    {[0.00 0.30 0.70; 0.20 0.50 0.90; 0.45 0.70 1.00], ...
     [0.70 0.00 0.00; 0.90 0.25 0.20; 1.00 0.50 0.40]});
groupCount = containers.Map({'E15', 'E30'}, {0, 0});

figure('Color', 'w', 'Name', 'Tum spektrumlar');
hold on;

%% DOSYALARI OKU
for k = 1:numFiles
    filename = findSpFile(files{k});
    if isempty(filename)
        fprintf('FILE NOT FOUND: %s\n', files{k});
        continue;
    end

    [y, msg] = readPerkinElmerSp(filename);
    if isempty(y)
        fprintf('%s: %s\n', msg, filename);
        continue;
    end

    % Nokta sayisi farkliysa ortak x eksenine interpole et
    if numel(y) ~= N
        fprintf('UYARI: %s -> %d nokta (beklenen %d), interpole edildi\n', ...
            filename, numel(y), N);
        y = interp1(linspace(4000, 450, numel(y))', y, x);
    end

    allSpectra(:, k) = y;

    % Gosterim adi: listede yazdigin ad (dosya adi E30.1_001.sp olsa bile)
    dispName = files{k};
    validNames{k} = matlab.lang.makeValidName(dispName);

    % Grup (E15 / E30) ve renk
    grp = regexp(dispName, '^E\d+', 'match', 'once');
    groupOf{k} = grp;
    if isKey(groupColors, grp)
        n = groupCount(grp) + 1;
        groupCount(grp) = n;
        cmap = groupColors(grp);
        col = cmap(min(n, size(cmap, 1)), :);
    else
        col = [0.3 0.3 0.3];
    end

    plot(x, y, 'LineWidth', 1.2, 'Color', col, 'DisplayName', dispName);

    % Tek tek CSV
    T = table(x, y, 'VariableNames', {'Wavenumber', 'Transmittance'});
    writetable(T, [dispName '_FTIR.csv']);

    fprintf('SUCCESS: %-10s <- %-16s | %d nokta | Min: %6.2f | Max: %6.2f\n', ...
        dispName, filename, numel(y), min(y), max(y));
end

%% BIRLESIK CSV
validColumns = ~all(isnan(allSpectra), 1);
if ~any(validColumns)
    error('Hic gecerli spektrum okunamadi.');
end

Combined = array2table( ...
    [x, allSpectra(:, validColumns)], ...
    'VariableNames', ...
    matlab.lang.makeUniqueStrings([{'Wavenumber'}, validNames(validColumns)]));
writetable(Combined, outCsv);

%% GRAFIK 1: TUM SPEKTRUMLAR
formatFtirAxes('E15 vs E30 FTIR Spektrumlari');
hold off;

%% GRAFIK 2: GRUP ORTALAMALARI (ortalama +/- std)
groups = unique(groupOf(validColumns), 'stable');
figure('Color', 'w', 'Name', 'Grup ortalamalari');
hold on;
for g = 1:numel(groups)
    cols = validColumns & strcmp(groupOf, groups{g});
    Y  = allSpectra(:, cols);
    mu = mean(Y, 2);
    sd = std(Y, 0, 2);
    if isKey(groupColors, groups{g})
        cmap = groupColors(groups{g});
        col = cmap(1, :);
    else
        col = [0.3 0.3 0.3];
    end
    if size(Y, 2) > 1
        fill([x; flipud(x)], [mu + sd; flipud(mu - sd)], col, ...
            'FaceAlpha', 0.2, 'EdgeColor', 'none', 'HandleVisibility', 'off');
    end
    plot(x, mu, 'LineWidth', 1.6, 'Color', col, ...
        'DisplayName', sprintf('%s ortalama (n=%d)', groups{g}, size(Y, 2)));
end
formatFtirAxes('E15 vs E30 FTIR - Grup Ortalamalari (\pm std)');
hold off;

%% OZET
fprintf('\n========== OZET ==========\n');
fprintf('Toplam dosya     : %d\n', numFiles);
fprintf('Basariyla okunan : %d\n', sum(validColumns));
missing = files(~validColumns);
if ~isempty(missing)
    fprintf('Okunamayan       : %s\n', strjoin(missing, ', '));
end
fprintf('CSV kaydedildi   : %s\n', outCsv);
fprintf('==========================\n');


%% ===================== YEREL FONKSIYONLAR =====================

function formatFtirAxes(ttl)
    set(gca, 'XDir', 'reverse');
    xlabel('Wavenumber (cm^{-1})');
    ylabel('Transmittance (%)');
    title(ttl);
    legend('Location', 'best', 'Interpreter', 'none');
    xlim([450 4000]);
    grid on;
    box on;
end

function filename = findSpFile(name)
% Sirayla dener: ad, ad.sp, son uzanti yerine .sp, ve kok_*.sp
% (orn. 'E30.1.1' icin 'E30.1_001.sp' de bulunur)
    [p, b, ~] = fileparts(name);
    candidates = {name, [name '.sp'], fullfile(p, [b '.sp'])};
    filename = '';
    for c = candidates
        if isfile(c{1})
            filename = c{1};
            return;
        end
    end
    d = dir(fullfile(p, [b '_*.sp']));
    if ~isempty(d)
        filename = fullfile(d(1).folder, d(1).name);
    end
end

function [y, msg] = readPerkinElmerSp(filename)
% PerkinElmer .sp dosyasindan spektrumu okur.
% Veri blogu:  7C 8B [int32 blok uzunlugu] 16 75 [int32 veri uzunlugu] [double'lar]
% Offset ornek adinin uzunluguna gore degistigi icin sabit degil, aranarak bulunur.
    y = [];
    msg = '';

    fid = fopen(filename, 'r', 'ieee-le');
    if fid == -1
        msg = 'CANNOT OPEN';
        return;
    end
    raw = fread(fid, Inf, 'uint8=>uint8')';
    fclose(fid);

    dataStart = [];
    nPts = 0;
    hits = strfind(char(raw), char([124 139]));
    for i = hits
        if i + 11 <= numel(raw) && raw(i+6) == 22 && raw(i+7) == 117
            len = double(typecast(raw(i+8:i+11), 'int32'));
            if len > 0 && mod(len, 8) == 0 && i + 11 + len <= numel(raw)
                dataStart = i + 12;
                nPts = len / 8;
            end
        end
    end

    if isempty(dataStart)
        msg = 'DATA BLOCK NOT FOUND';
        return;
    end

    y = double(typecast(raw(dataStart : dataStart + nPts*8 - 1), 'double'))';

    if any(~isfinite(y))
        y = [];
        msg = 'INVALID DATA';
    end
end