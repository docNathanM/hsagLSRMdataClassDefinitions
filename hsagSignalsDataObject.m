classdef hsagSignalsDataObject < dynamicprops & handle & matlab.mixin.CustomElementSerialization
    %hsagDynamicDataObject defines structured dynamic data
    % I need to sub-class this with dynamicprops so that I can use dynamic
    % property referencing to load the data from the input struct into the
    % data fields. This gives me two options ... I can either define a
    % variable as an hsagDataObject up front and set the field values
    % individually, or I can build a struct and load the entire struct into
    % the object as a "wrapper". I'm using the loadFromStruct() method from
    % dynamicprops to achieve this.

    properties
            eventNumber (1,1) double
                   nChs (1,1) double
                 nSamps (1,1) double
                rate_Hz (1,1) double
         sourceFileName string
       coord_originNote string %: 'Coordinate origin, (x,r,theta) = (0,0,0) is at ... \n\n'
             coord_X_in (1,:) double {mustBeVector,mustBeReal}
             coord_R_in (1,:) double {mustBeVector,mustBeReal}
        coord_Theta_deg (1,:) double {mustBeVector,mustBeReal}
                 chType (1,:) cell %: {1×16 cell}
                chLabel (1,:) cell %: {1×16 cell}
            chSerialNum (1,:) cell %: {1×16 cell}
             DAQchannel %: typ. (1,:) cell e.g. {'slot3:ai0', 'slot3:ai1', ...}
                 chGain (1,:) double {mustBeVector,mustBeReal}
                 chSens (1,:) double {mustBeVector,mustBeReal}
            chSensUnits (1,:) cell %: {'mV/psi', 'mV/(BTU/ft^2/sec)', ...}
               chOffset (1,:) double {mustBeVector,mustBeReal}
              chScaling (1,:) double {mustBeVector,mustBeReal}
              convertEQ string %: '([VoltsIN] / [chGain]) / ( chSens / chScaling )'
             isFiltered (1,:) logical {mustBeVector}
                 filter %: typ. empty if all isFiltered is false
          filterCommand string       %: 'y = filtfilt(calInfo.filter,x);  % apply filter with zero-phase shift'
             TzeroIndex (1,1) double {mustBeInteger,mustBeGreaterThanOrEqual(TzeroIndex,1)} = 1 % default to 0
    steadyIndexStartEnd (1,2) double {mustBeInteger} %: [1520002 2078720]
                rawData (:,:) double %: typically empty if all isFiltered is false
                   data (:,:) double %: reduced data in outputUnits
            outputUnits (1,:) cell   %: {1×16 cell}
                specEst (1,1) hsagSpecEstDataObject
    end
    properties (Dependent)
               time_sec (1,:) double
             meanValues (1,:) double
              stdValues (1,:) double 
                % specEst hsagSpecEstDataObject
    end
    % properties (Hidden)
    %     binFileName
    % end

    methods
% MAIN Constructor Method
        function obj = hsagSignalsDataObject(inputData)
            if nargin > 0 && isstruct(inputData)
                obj.loadFromStruct(inputData);
            end
        end

        function mnVal = get.meanValues(obj)
            if ( ~isempty(obj.data) && ...
                 ~isempty(obj.steadyIndexStartEnd) && ...
                 diff(obj.steadyIndexStartEnd)>1 )
                iA = obj.steadyIndexStartEnd(1);
                iB = obj.steadyIndexStartEnd(2);
                mnVal = mean(obj.data(iA:iB,:));                
            else
                mnVal = [];
            end
        end

        function stdVal = get.stdValues(obj)
            if ( ~isempty(obj.data) && ...
                 ~isempty(obj.steadyIndexStartEnd) && ...
                 diff(obj.steadyIndexStartEnd)>1 )
                iA = obj.steadyIndexStartEnd(1);
                iB = obj.steadyIndexStartEnd(2);
                stdVal = std(obj.data(iA:iB,:));                
            else
                stdVal = [];
            end
        end

        function obj = set.meanValues(obj,~)
            
        end

        function obj = set.stdValues(obj,~)

        end

        function t_sec = get.time_sec(obj)
            t_sec = (1/obj.rate_Hz)*(0:(obj.nSamps-1))';
            t_sec = t_sec - t_sec(obj.TzeroIndex);
        end

        function obj = set.time_sec(obj,~)
        end

% METHOD: setProperty
        function setProperty(obj, prop, value)
            if isprop(obj, prop)
                obj.(prop) = value;
            else
                error('Property %s does not exist in the class.', prop);
            end
        end

% METHOD: plotLoadsData
        function [fh,ah,ph] = plotTime(obj)
        
            [fh,ah] = nm_plotSpaceXY;

            pltT = obj.time_sec;
            pltV = obj.data(:,1);

            ph = plot(ah,pltT,pltV,'-k');
            ph.LineWidth = 0.5;
            ph.Color = [0 0 0];
            ph.DisplayName = obj.chLabel{1};

            startT = pltT(obj.steadyIndexStartEnd(1));
            endT = pltT(obj.steadyIndexStartEnd(2));
            lh1 = line(ah,startT*[1 1],ah.YLim);
            lh1.LineStyle = '--';
            lh1.Color = [0 0 1];
            lh1.LineWidth = 0.5;

            lh1 = line(ah,endT*[1 1],ah.YLim);
            lh1.LineStyle = '--';
            lh1.Color = [0 0 1];
            lh1.LineWidth = 0.5;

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
            fh.Position = [900 300 760 390];
            ah = axes;
            ah.XLabel.String = '$x$';
            ah.XLabel.Interpreter = 'latex';
            ah.XLabel.FontSize = 24;
            ah.YLabel.String = '$y$';
            ah.YLabel.Interpreter = 'latex';
            ah.YLabel.FontSize = 24;
            ah.FontSize = 20;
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
            if sObj.hasNameValue("binFileName")
                fN = sObj.binFileName;
                sObj.addNameValue("sourceFileName",fN);
                sObj.remove("binFileName")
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