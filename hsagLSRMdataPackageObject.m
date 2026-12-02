classdef hsagLSRMdataPackageObject < dynamicprops & handle & matlab.mixin.CustomElementSerialization
%% hsagLSRMdataPackageObject defines structured data for LSRM Events
% I made this a sub-class with dynamicprops so that I can use dynamic
% property referencing to load data from the input struct even if the input
% struct does not exactly match the properties defined in the object.
% This gives two options to construct ... I can either define a
% variable as an hsagDataObject up front and set the field values
% individually, or I can build a struct and load the entire struct into
% the object as a "wrapper". I'm using the loadFromStruct() method from
% dynamicprops to achieve this.
%
% Author: N. Murray
% Data: {creation date unknown}
%
% 2024-05-16 NEM: Add `saveAsStruct` method to allow the data to be saved
% as a struct rather than as an object for portability/transparency. When
% loading the data bace into the workspace just call the constructor to
% initiate the instance of the class.

    properties
             eventNumber (1,1) double
                 expName string
        eventDescription string
            enclosureL_m (1,1) double
            enclosureD_m (1,1) double
                DateTime (1,1) datetime
               Tzero_sec (1,1) double
          steadyTime_sec (1,2) double
               P_atm_kPa (1,1) double
                pChamber % either empty [] or lsrmSignalsDataObject 
            pWall_Static % either empty [] or lsrmSignalsDataObject
           pWall_Dynamic % either empty [] or lsrmSignalsDataObject
       qDotWall_MEDTHERM % either empty [] or lsrmSignalsDataObject
    end

    methods
% MAIN Constructor Method
        function obj = hsagLSRMdataPackageObject(data)
            if nargin > 0 && isstruct(data)
                obj.loadFromStruct(data);
            end
        end

% METHOD: saveAsStruct
% I think there could be other ways of making this work, but this works
% well enough for now. The `for` loop creates a `struct` from the
% properties of the object. You can do this just by calling
%   s = struct(obj)
% but that throws some warning that indicates it isn't entirely safe, so
% I'm doing this with a loop to avoid any future issues.
% Note that `inputname` is a built-in function that just grabs the name of
% the input variable ... this always confuses me because in use I would
% actually write
%   dS.saveAsStruct('outFileName.mat')
% and the "name" of the first input is actually 'dS' ... the name of the
% object passed to the method.
% In any case, now I can call the `saveAsStruct` method and save the object
% to disk as a simple struct. In my "load" of the data I then need to load
% the struct and then call the class constructor like this ...
%    load('dataFileName.mat')  % loads 'dS'
%    dS = hsagDataObject(dS);
% NOTE: This is NOT recursive, so it does not reduce properties that are
% themselves objects to structs. Just be aware.
        function s = saveAsStruct(obj,fileName)
            
            varname = inputname(1);

            propNames = properties(obj);
            for cp = 1:numel(propNames)
                field = propNames{cp};
                s.(field) = obj.(field);
            end

            eval([varname ' = s;'])

            save(fileName,varname);
        end

% METHOD: setProperty
        function setProperty(obj, prop, value)
            if isprop(obj, prop)
                obj.(prop) = value;
            else
                error('Property %s does not exist in the class.', prop);
            end
        end

% METHOD: steadyMask
    % Provides a simple mask to collect the data from the "steady" part of
    % the event.
        function stdyMsk = steadyMask(obj)
            ci = 1:numel(obj.Time_sec);
            stdyMsk = (ci >= obj.steadyIndexStartEnd(1) & ...
                ci <= obj.steadyIndexStartEnd(2))';
        end

% METHOD: plotRun
        function [fh,ah,ph] = plotChamberPressure(obj)
        %% plotRun() creates a plot of the Chamber Pressure for the Event.
        % Depends on nm_plotSpaceXY()

            [fh,ah] = obj.nm_plotSpaceXY();
            
            pltY = obj.pChamber.data;
            pltX = obj.pChamber.time_sec;
            ph = plot(ah,pltX,pltY);
            ah.XLabel.String = 'Time (sec)';
            ah.YLabel.String = ['Pressure (' obj.pChamber.outputUnits{1} ')'];
            ah.Title.String = 'Chamber Pressure';

            pChamberMN = obj.pChamber.meanValues;

            lnMN = line(ah,ah.XLim,pChamberMN*[1 1],...
                'Color',[1 0 0],'LineStyle','--');
            indxA = obj.pChamber.steadyIndexStartEnd(1);
            indxB = obj.pChamber.steadyIndexStartEnd(2);
            lnA = line(ah,pltX(indxA)*[1 1],ah.YLim,...
                'Color',0.6*[1 1 1],'LineStyle','--');
            lnB = line(ah,pltX(indxB)*[1 1],ah.YLim,...
                'Color',0.6*[1 1 1],'LineStyle','--');
        end

        function [fh,ah,ph] = plotDynamicWallPressure(obj)
        %% plotDynamicWallPressure() creates a plot of the pWall_Dynamic data.

            dSK = obj.pWall_Dynamic;

            if ( isempty(dSK) )
                fprintf('%s\n','pWall_Dynamic data is not available for this event.');
            else    
        
            [fh,ah] = obj.nm_plotSpaceXY;
            fh.Position(3:4) = [1100 500];


            pltT = dSK.time_sec;
            pltP = dSK.data;
            labls = dSK.chLabel;
        
            for n = 1:size(pltP,2)
        
                ph(n) = plot(ah, pltT, pltP(:,n));
                ph(n).Color = (n)/size(pltP,2) .* 0.8 * [1 1 0] + [0 0 1];
                ph(n).LineWidth = 2.0 - (n-1) * (1/size(pltP,2));
        
            end
            ph(1).Color = 'k';
            % ph(end).Color = 'r';
        
            ah.YLabel.String = ['Pressure (' dSK.outputUnits{1} ')'];
            ah.XLabel.String = 'Time (sec)';
            
            ah.XLim = [-0.5 2.4];
        
            % Define inset position [x y width height] (normalized units)
            insetPos = [0.38 0.483 0.43 0.40]; % Adjust as needed
        
            % Create inset axis
            insetAx = axes('Position', insetPos, 'Box', 'on');
        
            % Define inset time range
            tRange = [-0.002 0.04].*1000; % Adjust as needed
            idx = dSK.time_sec >= tRange(1) & dSK.time_sec <= tRange(2);
        
            % Plot inset data
            hold(insetAx, 'on');
            for n = 1:size(pltP,2)
                ph2(n) = plot(insetAx, pltT(idx).*1000,pltP(idx,n),...
                    'Color', ph(n).Color);
            end
            hold(insetAx, 'off');
        
            % Format inset axes
            insetAx.XLabel.String = 'Time (ms)';
            insetAx.YLabel.String = ['Pressure (' dSK.outputUnits{1} ')'];
            insetAx.XLim = tRange;
            insetAx.YLim = ah.YLim; % Match main axis Y limits for consistency
            insetAx.FontSize = 8;
            insetAx.XGrid = 'on';
            insetAx.YGrid = 'on';
        
            lh = legend(ah,ph,labls);
            lh.Interpreter = 'latex';
            lh.Location = 'bestoutside';
            lh.ItemHitFcn = @(src, event) toggleVisibility(event, ph, ph2);
        
            movegui(fh,'north')

            end

        end

        function [fh,ah,ph] = plotWallHeatFlux(obj)
        %% plotWallHeatFlux() plots the qDotWall_MEDTHERM data.

            dSM = obj.qDotWall_MEDTHERM;

            if ( isempty(dSM) )
                fprintf('%s\n','MEDTHERM data is not available for this event.');
            else    

            [fh,ah] = obj.nm_plotSpaceXY;
            fh.Position(3:4) = [1100 500];
        
            colorS = {'k' 'b' 'r'};

            pltM = dSM.data;
            lbls = dSM.chLabel;
        
            for n = 1:size(pltM,2)
        
                ph(n) = plot(ah, dSM.time_sec,...
                    pltM(:,n));
                ph(n).Color = (n)/size(pltM,2) .* 0.85 * [1 0 0];
                ph(n).LineWidth = 2.0 - (n-1)*0.6;
        
            end
        
            ah.YLabel.String = ['Heat Flux (' strrep(dSM.outputUnits{1},'^2','$^2$') ')'];
            ah.XLabel.String = 'Time (sec)';
            
            ah.XLim = [-0.5 2.4];
        
            lh = legend(ah,ph,lbls);
            lh.Interpreter = 'latex';
            lh.Location = 'bestoutside';
            lh.ItemHitFcn = @(src, event) toggleVisibilityOne(event, ph);
        
            movegui(fh,"north")
            end

        end

    end % end methods

    methods (Access = private)

        function loadFromStruct(obj, data)
            fields = fieldnames(data);
            for i = 1:numel(fields)
                field = fields{i};
                obj.(field) = data.(field);
            end
        end

    end % end PRIVATE METHODS

    methods (Static)

        function [ fh,ah ] = nm_plotSpaceXY()
        %nm_plotSpaceXY just sets a plot up the way I like.
        
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
            % Set plot defaults:
            set(0,'DefaultLineLineWidth',1.5)
            set(0,'DefaultLineMarkerSize',12)
            set(0,'DefaultAxesFontSize',16)
            set(0,'DefaultFigureColor',[1,1,1])
            set(0,'DefaultTextFontSize',12)
            set(0,'DefaultTextInterpreter','latex')
            set(0,'DefaultTextFontName','Times-Roman')
            %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        
            fh = figure;
            fh.Color = [1 1 1];
            fh.Position = [500 300 760 390];
            ah = axes;
            ah.XLabel.String = '$x$';
            ah.XLabel.Interpreter = 'latex';
            ah.XLabel.FontSize = 18;
            ah.YLabel.String = '$y$';
            ah.YLabel.Interpreter = 'latex';
            ah.YLabel.FontSize = 18;
            ah.FontSize = 14;
            ah.FontName = 'times';
            ah.Box = 'on';
            ah.NextPlot = 'add';
            ah.Color = 'none';

        end

        function modifyIncomingSerializationContent(sObj)
            % This fixes the renaming of the source file name property. I
            % had originally called this "binFileName" but in general the
            % source data could be any type of file, so I wanted it to be
            % general.
            if sObj.hasNameValue("pStatic")
                fN = sObj.pStatic;
                sObj.addNameValue("pWall_Static",fN);
                sObj.remove("pStatic")
            end
            if sObj.hasNameValue("pDynamic")
                fN = sObj.pDynamic;
                sObj.addNameValue("pWall_Dynamic",fN);
                sObj.remove("pDynamic")
            end
            if sObj.hasNameValue("qDot")
                fN = sObj.qDot;
                sObj.addNameValue("qDotWall_MEDTHERM",fN);
                sObj.remove("qDot")
            end
        end


    end % end STATIC METHODS

end % end classdef

function setMyFavoriteAxesProperties(ahandle)
    ahandle.XLabel.Interpreter = 'latex';
    ahandle.XLabel.FontSize = 24;
    ahandle.YLabel.Interpreter = 'latex';
    ahandle.YLabel.FontSize = 24;
    ahandle.FontSize = 20;
    ahandle.FontName = 'times';
    ahandle.Box = 'on';
    ahandle.NextPlot = 'add';
    ahandle.Color = 'none';
end

% Callback function to toggle visibility
function toggleVisibility(event, ph, ph2)
    idx = find(ph == event.Peer); % Get the index of the clicked legend entry
    if strcmp(ph(idx).Visible, 'on')
        ph(idx).Visible = 'off';
        ph2(idx).Visible = 'off';

    else
        ph(idx).Visible = 'on';
        ph2(idx).Visible = 'on';
    end
end

% Callback function to toggle visibility
function toggleVisibilityOne(event, ph)
    idx = find(ph == event.Peer); % Get the index of the clicked legend entry
    if strcmp(ph(idx).Visible, 'on')
        ph(idx).Visible = 'off';
        % ph2(idx).Visible = 'off';

    else
        ph(idx).Visible = 'on';
        % ph2(idx).Visible = 'on';
    end
end