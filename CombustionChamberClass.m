classdef CombustionChamberClass
   properties
      %position of leading faces of shaft 1 and shaft 2, assuming two vanes
      %per shaft
      pos_shaft1 {mustBeNumeric} 
      pos_shaft2 {mustBeNumeric}
      theta {mustBeNumeric} 
      J_shaft1 {mustBeNumeric}
      J_shaft2 {mustBeNumeric} 
      
      r %shaft radius
      R %chamber radius
      d %chamber height
      l %lever arm
      A %vane area facing internally to chamber
      
      chamber1
      chamber2
      chamber3
      chamber4
      
      speed_shaft1
      speed_shaft2
      accel_shaft1
      accel_shaft2

      ext_torque_shaft1
      ext_torque_shaft2
      int_torque_shaft1
      int_torque_shaft2
      
      %vents:

      vent_number = 0;
      vent_start = [];
      vent_stop = [];
      vent_dir = [];
      inlet_pressure = -1;
      inlet_temperature = -1;
      outlet_pressure = -1;
      outlet_temperature = -1;
      
      %constants:
      polytropic_idx = 1.3
      INLET = -1;
      OUTLET = 1;
      
   end
   methods
      function chamber = CombustionChamberClass(pos1,pos2,vane_width,J1, J2, shaft_radius,chamber_radius,chamber_height,pressure,temperature) %assume pos1 is leading face of leading vane, pos2 is leading face of following vane
          chamber.pos_shaft1 = deg2rad(pos1);
          chamber.pos_shaft2 = deg2rad(pos2);
          chamber.theta = deg2rad(vane_width);
          chamber.J_shaft1 = J1;
          chamber.J_shaft2 = J2;
          
          chamber = calculateChamberLocations(chamber); %call to chamber constructor
          
          chamber = setChamberDimensions(chamber,shaft_radius,chamber_radius,chamber_height);
          chamber = calculateAncillaryValues(chamber);
%          chamber = calculateInternalForces(chamber);
          
          chamber = setPressures(chamber,pressure);
          chamber = setTemperatures(chamber,temperature);
          chamber = setVolumes(chamber);
          chamber = calcMoles(chamber);
          
          chamber = initialiseChamberSpeedAccel(chamber,0,0);
          chamber = calculateInternalShaftForces(chamber);
      end
      
      function obj = insertVent(obj,v_start, v_stop,dir)
          obj.vent_number = obj.vent_number + 1;
          obj.vent_start(obj.vent_number) = v_start;
          obj.vent_stop(obj.vent_number) = v_stop;
          obj.vent_dir(obj.vent_number) = dir;
      end
      
      function obj = setInletPressureTemperature(obj, pressure, temperature)
          obj.inlet_pressure = pressure;
          obj.inlet_temperature = temperature;
      end
      
      function obj = setOutletPressureTemperature(obj, pressure, temperature)
          obj.outlet_pressure = pressure;
          obj.outlet_temperature = temperature;
      end
      
      function obj = initialiseChamberSpeedAccel(obj,speed,acceleration)
          obj.speed_shaft1 = speed;
          obj.speed_shaft2 = speed;
          obj.accel_shaft1 = acceleration;
          obj.accel_shaft2 = acceleration;
          obj.ext_torque_shaft1 = 0;
          obj.ext_torque_shaft2 = 0;
      end
      
      function obj = setChamberDimensions(obj,shaft_radius,chamber_radius,chamber_height)
          obj.r = shaft_radius;
          obj.R = chamber_radius;
          obj.d = chamber_height;          

          length = obj.R - obj.r;
          height = obj.d;
          
          obj.chamber1.height = height;
          obj.chamber2.height = height;
          obj.chamber3.height = height;
          obj.chamber4.height = height;
          
          obj.chamber1.length = length;
          obj.chamber2.length = length;
          obj.chamber3.length = length;
          obj.chamber4.length = length;
      end
      
      function obj = setPressures(obj,pressure) %change to calling setPressure
          obj.chamber1 = obj.chamber1.setPressure(pressure);
          obj.chamber2 = obj.chamber2.setPressure(pressure);
          obj.chamber3 = obj.chamber3.setPressure(pressure);
          obj.chamber4 = obj.chamber4.setPressure(pressure);
          
          obj.chamber1.pressure = pressure;
          obj.chamber2.pressure = pressure;
          obj.chamber3.pressure = pressure;
          obj.chamber4.pressure = pressure;
      end
      
      function obj = setTemperatures(obj,temperature) %change to calling setTemperature
          obj.chamber1 = obj.chamber1.setTemperature(temperature);
          obj.chamber2 = obj.chamber2.setTemperature(temperature);
          obj.chamber3 = obj.chamber3.setTemperature(temperature);
          obj.chamber4 = obj.chamber4.setTemperature(temperature);
          
          obj.chamber1.temperature = temperature;
          obj.chamber2.temperature = temperature;
          obj.chamber3.temperature = temperature;
          obj.chamber4.temperature = temperature;
      end
      
      function obj = calcMoles(obj)
          obj.chamber1.moles = obj.chamber1.calcMoles();
          obj.chamber2.moles = obj.chamber2.calcMoles();
          obj.chamber3.moles = obj.chamber3.calcMoles();
          obj.chamber4.moles = obj.chamber4.calcMoles();
      end
      
      function obj = setVolumes(obj)
          obj.chamber1 = obj.chamber1.setVolume(obj.chamber1.calculateVolume());
          obj.chamber2 = obj.chamber2.setVolume(obj.chamber2.calculateVolume());
          obj.chamber3 = obj.chamber3.setVolume(obj.chamber3.calculateVolume());
          obj.chamber4 = obj.chamber4.setVolume(obj.chamber4.calculateVolume());
          
          obj.chamber1.volume = obj.chamber1.calculateVolume();
          obj.chamber2.volume = obj.chamber2.calculateVolume();
          obj.chamber3.volume = obj.chamber3.calculateVolume();
          obj.chamber4.volume = obj.chamber4.calculateVolume();
      end
      
      function obj = calculateInternalShaftForces(obj) %forces acting in the anti-clockwise direction are considered positive
          obj.int_torque_shaft1 = (obj.chamber1.pressure - obj.chamber2.pressure + obj.chamber3.pressure - obj.chamber4.pressure) * obj.A * obj.l;
          obj.int_torque_shaft2 = -obj.int_torque_shaft1;
      end
      
      function obj = setSpeedShafts(obj,speed1,speed2)
          obj.speed_shaft1 = speed1;
          obj.speed_shaft2 = speed2;
      end
      
      function obj = moveShafts(obj,time_step,external_torque1,external_torque2)
          del_t = time_step;
          obj = obj.calculateInternalShaftForces();
          obj.accel_shaft1 = (obj.int_torque_shaft1 + external_torque1) / obj.J_shaft1;
          obj.accel_shaft2 = (obj.int_torque_shaft2 + external_torque2) / obj.J_shaft2;
          delta_speed1 = obj.accel_shaft1 * del_t;
          delta_speed2 = obj.accel_shaft2 * del_t;
          delta_pos1 = obj.speed_shaft1*del_t + obj.accel_shaft1*del_t^2/2;
          delta_pos2 = obj.speed_shaft2*del_t + obj.accel_shaft2*del_t^2/2;
          obj.pos_shaft1 = obj.pos_shaft1 + delta_pos1;
          obj.pos_shaft2 = obj.pos_shaft2 + delta_pos2;
          obj.speed_shaft1 = obj.speed_shaft1 + delta_speed1;
          obj.speed_shaft2 = obj.speed_shaft2 + delta_speed2; 
          obj = obj.updateChamberConditions(); %volumes, pressure, temperature and torques
      end
      
      function obj = updateChamberConditions(obj)
          obj = obj.updateChamberLocations();
          obj = obj.checkChambersOpenToVents();
          obj = obj.updateChamberPressuresTemperatures();
          obj = obj.updateChamberTorques();
      end
            
      function obj = updateChamberLocations(obj) %add sanity check that chambers are always 1,2,3,4
          obj.chamber1 = obj.chamber1.setLocation(obj.pos_shaft1 - obj.theta,obj.pos_shaft2);
          obj.chamber2 = obj.chamber2.setLocation(obj.pos_shaft2 - obj.theta + pi,obj.pos_shaft1);
          obj.chamber3 = obj.chamber3.setLocation(obj.pos_shaft1 - obj.theta + pi,obj.pos_shaft2 + pi);
          obj.chamber4 = obj.chamber4.setLocation(obj.pos_shaft2 - obj.theta,obj.pos_shaft1 + pi);
      end
      
%       function obj = updatePressureTemperature(~,chamber)
%           obj = chamber;
%       end
      
      function obj = checkChambersOpenToVents(obj)
          obj.chamber1.initVents();
          obj.chamber2.initVents();
          obj.chamber3.initVents();
          obj.chamber4.initVents();
          
          for i = 1:1:obj.vent_number
              res = checkChamberOpenToVent(obj.chamber1.c_start,obj.chamber1.c_end,obj.vent_start(i),obj.vent_stop(i)); 
              if res == 1
                  obj.chamber1.openToVent = res;
                  obj.chamber1.openToVentNum = i;
                  obj.chamber1.openToVentType = obj.vent_dir(i);
              end
          end
          
          for i = 1:1:obj.vent_number
              res = checkChamberOpenToVent(obj.chamber2.c_start,obj.chamber2.c_end,obj.vent_start(i),obj.vent_stop(i));
              if res == 1
                  obj.chamber2.openToVent = res;
                  obj.chamber2.openToVentNum = i;
                  obj.chamber2.openToVentType = obj.vent_dir(i);
              end
          end
          
          for i = 1:1:obj.vent_number
              res = checkChamberOpenToVent(obj.chamber3.c_start,obj.chamber3.c_end,obj.vent_start(i),obj.vent_stop(i));
              if res == 1
                  obj.chamber3.openToVent = res;
                  obj.chamber3.openToVentNum = i;
                  obj.chamber3.openToVentType = obj.vent_dir(i);
              end              
          end
          
          for i = 1:1:obj.vent_number
              res = checkChamberOpenToVent(obj.chamber4.c_start,obj.chamber4.c_end,obj.vent_start(i),obj.vent_stop(i));
              if res == 1
                  obj.chamber4.openToVent = res;
                  obj.chamber4.openToVentNum = i;
                  obj.chamber4.openToVentType = obj.vent_dir(i);
              end                 
          end
      end

      function res = sameQuadrant(~,loc1,loc2)
          temp_loc1 = mod(loc1,2*pi);
          temp_loc2 = mod(loc2,2*pi);
          if (temp_loc1 - temp_loc2) <= pi/2
              res = 1;
          else
              res = 0;
          end
      end
      
      function obj = updateChamberPressuresTemperatures(obj)
          obj.chamber1 = obj.chamber1.updatePressureTemperature();
          obj.chamber2 = obj.chamber2.updatePressureTemperature();
          obj.chamber3 = obj.chamber3.updatePressureTemperature();
          obj.chamber4 = obj.chamber4.updatePressureTemperature();

          if obj.chamber1.openToVent
              %obj.chamber1 = obj.chamber1.setPressureTemperatureAtmospheric();
              if obj.chamber1.openToVentType == obj.INLET
                obj.chamber1 = obj.chamber1.setPressureTemperatureVent(obj.inlet_pressure,obj.inlet_temperature);
              elseif obj.chamber1.openToVent == obj.OUTLET
                  obj.chamber1 = obj.chamber1.setPressureTemperatureVent(obj.outlet_pressure,obj.outlet_temperature);
              end
          end
          if obj.chamber2.openToVent
              %obj.chamber2 = obj.chamber2.setPressureTemperatureAtmospheric();
              if obj.chamber2.openToVentType == obj.INLET
                obj.chamber2 = obj.chamber2.setPressureTemperatureVent(obj.inlet_pressure,obj.inlet_temperature);
              elseif obj.chamber2.openToVent == obj.OUTLET
                  obj.chamber2 = obj.chamber2.setPressureTemperatureVent(obj.outlet_pressure,obj.outlet_temperature);
              end              
          end
          if obj.chamber3.openToVent
              %obj.chamber3 = obj.chamber3.setPressureTemperatureAtmospheric();
              if obj.chamber3.openToVentType == obj.INLET
                obj.chamber3 = obj.chamber3.setPressureTemperatureVent(obj.inlet_pressure,obj.inlet_temperature);
              elseif obj.chamber3.openToVent == obj.OUTLET
                  obj.chamber3 = obj.chamber3.setPressureTemperatureVent(obj.outlet_pressure,obj.outlet_temperature);
              end              
          end
          if obj.chamber4.openToVent
              %obj.chamber4 = obj.chamber4.setPressureTemperatureAtmospheric();
              if obj.chamber4.openToVentType == obj.INLET
                obj.chamber4 = obj.chamber4.setPressureTemperatureVent(obj.inlet_pressure,obj.inlet_temperature);
              elseif obj.chamber4.openToVent == obj.OUTLET
                  obj.chamber4 = obj.chamber4.setPressureTemperatureVent(obj.outlet_pressure,obj.outlet_temperature);
              end              
          end     
      end
      
      function obj = updateChamberTorques(obj)
          obj = obj.calculateInternalShaftForces();
      end
      
      function obj = calculateChamberLocations(obj)
          obj.chamber1 = ChamberClass(obj.pos_shaft1 - obj.theta,obj.pos_shaft2);
          obj.chamber2 = ChamberClass(obj.pos_shaft2 - obj.theta + pi,obj.pos_shaft1);
          obj.chamber3 = ChamberClass(obj.pos_shaft1 - obj.theta + pi,obj.pos_shaft2 + pi);
          obj.chamber4 = ChamberClass(obj.pos_shaft2 - obj.theta,obj.pos_shaft1 + pi);
          obj = checkAllAngles(obj);
      end
      
      function obj = calculateAncillaryValues(obj)
          obj.d = (obj.R - obj.r);
          obj.l = (obj.R + obj.r)/2;
          obj.A = (obj.R - obj.r) * obj.d;
      end
      
      function obj = checkAllAngles(obj)
          if obj.chamber1.c_start < 0
              obj.chamber1.c_start = obj.chamber1.c_start + 2*pi;
          end
          if obj.chamber1.c_end < 0
              obj.chamber1.c_end = obj.chamber1.c_end + 2*pi;
          end           
             
          if obj.chamber2.c_start < 0
              obj.chamber2.c_start = obj.chamber2.c_start + 2*pi;
          end
          if obj.chamber2.c_end < 0
              obj.chamber2.c_end = obj.chamber2.c_end + 2*pi;
          end  
          
          if obj.chamber3.c_start < 0
              obj.chamber3.c_start = obj.chamber1.c_start + 2*pi;
          end
          if obj.chamber3.c_end < 0
              obj.chamber3.c_end = obj.chamber3.c_end + 2*pi;
          end  
          
          if obj.chamber4.c_start < 0
              obj.chamber4.c_start = obj.chamber4.c_start + 2*pi;
          end
          if obj.chamber4.c_end < 0
              obj.chamber4.c_end = obj.chamber4.c_end + 2*pi;
          end  
      end
      
      function vol = calculateChamberVolume(obj,c_start,c_end)
          if (c_start > c_end)
              vol = c_start - c_end;
          elseif abs(obj.c_start - obj.c_end) < 1e-9
              vol = 0;
          else
              vol = c_start - c_end + 2*pi;
          end
          
          vol = (vol / (2*pi))*pi*obj.d*(obj.R^2 - obj.r^2);
      end
      
      function printChambers(obj)
          disp(rad2deg(obj.chamber1.c_start))
          disp(rad2deg(obj.chamber1.c_end))
          
          disp(rad2deg(obj.chamber2.c_start))
          disp(rad2deg(obj.chamber2.c_end))
          
          disp(rad2deg(obj.chamber3.c_start))
          disp(rad2deg(obj.chamber3.c_end))
          
          disp(rad2deg(obj.chamber4.c_start))
          disp(rad2deg(obj.chamber4.c_end))
      end
      
      function printVolumesMillileters(obj)
          disp(obj.calculateChamberVolume(obj.chamber1.c_start,obj.chamber1.c_end)*1000*1000); 
          disp(obj.calculateChamberVolume(obj.chamber2.c_start,obj.chamber2.c_end)*1000*1000);
          disp(obj.calculateChamberVolume(obj.chamber3.c_start,obj.chamber3.c_end)*1000*1000);
          disp(obj.calculateChamberVolume(obj.chamber4.c_start,obj.chamber4.c_end)*1000*1000);          
      end
      
   end
end

      function res = checkChamberOpenToVent(c_start,c_end,v_start,v_stop)
          alpha = c_start;%round(c_start,4); %this angle is between -180 and 180
          beta =  c_end;%round(c_end,4);   %this angle is between -180 and 180
          v_start_ = v_start;%round(v_start,4); %this angle is between -180 and 180
          v_stop_ = v_stop;%round(v_stop,4); %this angle is between -180 and 180

          %locate mid-point, and normalise all the angles around this mid
          %angle
          mid_angle = (alpha+beta)/2;
          alpha = alpha - mid_angle;
          beta = beta - mid_angle;
          v_start_ = v_start_ - mid_angle;
          v_stop_ = v_stop_ - mid_angle;
     
          %now renormalise all the angles to be between -180 and 180
          if alpha ~= deg2rad(180)
              alpha = mod(alpha+pi+2*pi,2*pi)-pi;
          end
          if beta ~= deg2rad(180)
              beta = mod(beta+pi+2*pi,2*pi)-pi;
          end
          if v_start_ ~= deg2rad(180)
              v_start_ = mod(v_start_+pi+2*pi,2*pi)-pi;
          end
          if v_stop_ ~= deg2rad(180)
              v_stop_ = mod(v_stop_+pi+2*pi,2*pi)-pi;
          end
          
%           % and now, just make sure that if the angle happens to be 180
%           % degrees, it is not switched to -180 degrees:
%           
%           % sector:
%           if (alpha_t < 0 && alpha > 0) || (alpha_t > 0 && alpha < 0)
%               alpha = alpha_t*-1;
%           end
%           if (beta_t < 0 && beta > 0) || (beta_t > 0 && beta < 0)
%               beta = beta_t*-1;
%           end
%           if (v_start_t < 0 && v_start_ > 0) || (v_start_t > 0 && v_start_ < 0)
%               v_start_ = v_start_t*-1;
%           end
%           if (v_stop_t < 0 && v_stop_ > 0) || (v_stop_t > 0 && v_stop_ < 0)
%               v_stop_ = v_stop_t*-1;
%           end          
          
%           %first check if angles are smaller than -90 degrees
%           if alpha <= -pi/2
%               alpha = alpha + 2*pi;
%           end
%           if beta <= -pi/2
%               beta = beta + 2*pi;
%           end
%           if v_start_ <= -pi/2
%               v_start_ = v_start_ + 2*pi;
%           end
%           if v_stop_ <= -pi/2
%               v_stop_ = v_stop_ + 2*pi;
%           end
%           
%           %check that angles aren't equal to pi or -pi
%           if v_start_ ~= pi
%             v_start_ = mod(v_start_+pi+2*pi,2*pi)-pi;
%           end
%           if v_stop_ ~= pi
%             v_stop_ = mod(v_stop_+pi+2*pi,2*pi)-pi;
%           end
%           if v_start_ < -pi/2
%               v_start_ = v_start_ + 2*pi;
%           end
%           if v_stop_ < -pi/2
%               v_stop_ = v_stop_ + 2*pi;
%           end

            
          %now check if the chamber (alpha/beta) overlaps with given vent
          %(v_start_/v_stop_)
          if (v_start_ > alpha && v_stop_ > alpha) || (v_start_ < beta && v_stop_ < beta)
              res = 0;
          elseif (v_start_ < 0 && v_stop_ > 0) && (v_start_ < beta) && (v_stop_ > alpha)
              res = 0;
          else 
              res = 1;
          end
            
            
          
%           if (alpha < v_start_ && alpha > v_stop_) || (beta < v_start_ && beta > v_stop_)
%               res = 1;
%           elseif (alpha > v_start_ && beta < v_stop_)
%               res = 1;
%           else
%               res = 0;
%           end
      end
      