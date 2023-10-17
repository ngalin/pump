classdef ChamberClass
   properties
      c_start
      c_end
      
      height
      length
      
      pressure
      temperature
      
      openToVent = 0
      
      %derived values:
      volume
      
      %constants:
      starting_pressure
      starting_volume
      starting_temperature
      
      atmospheric_pressure = 100e3;
      atmospheric_temperature = 295;
      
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
      
      function obj = setLocation(obj,c_start,c_end)
          c_start = mod(c_start+pi+2*pi,2*pi)-pi;
          c_end = mod(c_end+pi+2*pi,2*pi)-pi;
          
%         if (c_start < 0) 
%             c_start = c_start + 2*pi;
%         end
%         if (c_end < 0)
%             c_end = c_end + 2*pi;
%         end
        obj.c_start = c_start;
        obj.c_end = c_end;
      end
      
      function obj = updatePressureTemperatureAtmospheric(obj)
          obj.pressure = obj.atmospheric_pressure;
          obj.temperature = obj.atmospheric_temperature;
      end
      
      function vol = calculateVolume(obj) %volume in the angular sense, we don't know about the inner/outer radius, so can't calculate physical volume of chamber
          if (obj.c_start > obj.c_end)
              vol = obj.c_start - obj.c_end;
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