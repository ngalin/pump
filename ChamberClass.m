classdef ChamberClass
   properties
      c_start
      c_end
      
      height
      length
      
      pressure
      temperature
      moles
      
      openToVent = 0;
      openToVentNum = NaN;
      openToVentType = 0;
      
      %derived values:
      volume
      
      %constants:
      starting_pressure
      starting_volume
      starting_temperature
      
      atmospheric_pressure = 100e3;
      atmospheric_temperature = 295;
      R = 8.314; %[J / mol·K]
      polytropic_idx = 1.3;
      
   end
   methods
      function chamber = ChamberClass(pos1,pos2) %assume pos1 is leading face, pos2 is following face %TODO - insert check that this is correct
          chamber.c_start = pos1;
          chamber.c_end = pos2;
      end
      
      function obj = setSize(obj,height,length)
          obj.height = height;
          obj.length = length;
      end
      
      function obj = setPressure(obj,pressure)
          obj.starting_pressure = pressure;
      end
      
      function obj = setTemperature(obj,temperature)
          obj.starting_temperature = temperature;
      end
     
      function obj = setVolume(obj,volume)
         obj.starting_volume = volume; 
      end
      
      function moles = calcMoles(obj)
          moles = obj.pressure * obj.volume / obj.temperature;
      end
      
      function obj = setLocation(obj,c_start,c_end)
          if c_start < 0
              c_start = c_start + 2*pi;
          end
%           if c_start < c_end %sometimes the motion of vanes causes a small numerical error
%               c_end = c_start;
%           end
          c_start = mod(c_start+pi+2*pi,2*pi)-pi;
          c_end = mod(c_end+pi+2*pi,2*pi)-pi;
          obj.c_start = c_start;
          obj.c_end = c_end;
      end
      
      function obj = initVents(obj)
          obj.openToVent = 0;
          obj.openToVentNum = NaN;
          obj.openToVentType = 0;
      end
      
      function obj = setPressureTemperatureAtmospheric(obj)
          obj.pressure = obj.atmospheric_pressure;
          obj.temperature = obj.atmospheric_temperature;
          obj.moles = obj.calcMoles();
      end
      
      function obj = setPressureTemperatureVent(obj,pressure,temperature)
          obj.pressure = pressure;
          obj.temperature = temperature;
          obj.moles = obj.calcMoles();
      end
      
      function obj = updatePressureTemperature(obj)
          obj.volume = obj.calculateVolume();
          if obj.volume == 0
              obj.pressure = obj.starting_pressure;
              obj.temperature = obj.starting_temperature;
              obj.moles = 0;
          else
              obj.pressure = obj.starting_pressure * (obj.starting_volume/obj.volume)^obj.polytropic_idx;
              obj.temperature = obj.starting_temperature * (obj.volume / obj.starting_volume)^(1-obj.polytropic_idx);
              obj.moles = obj.calcMoles();
          end
      end
      
      function vol = calculateVolume(obj) %volume in the angular sense, we don't know about the inner/outer radius, so can't calculate physical volume of chamber
          if (obj.c_start > obj.c_end)
              vol = obj.c_start - obj.c_end;
          elseif abs(obj.c_start - obj.c_end) < 1e-4
              vol = 0;
          else
              vol = obj.c_start - obj.c_end + 2*pi;
          end
      end
      
      function printChamber(obj)
          disp(rad2deg(obj.c_start))
          disp(rad2deg(obj.c_end))
      end
      
      function printVolume(obj)
          disp(rad2deg(obj.calculateVolume)); 
      end
      
   end
end