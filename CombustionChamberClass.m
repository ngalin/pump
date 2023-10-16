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
      
      %constants:
      polytropic_idx = 1.3
      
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
          
          chamber = initialiseChamberSpeedAccel(chamber,0,0,0);
          chamber = calculateInternalShaftForces(chamber);
      end
      
      function obj = insertVent(obj,v_start, v_stop)
          obj.vent_number = obj.vent_number + 1;
          obj.vent_start(obj.vent_number) = v_start;
          obj.vent_stop(obj.vent_number) = v_stop;
      end
      
      function obj = initialiseChamberSpeedAccel(obj,speed,acceleration,torque)
          obj.speed_shaft1 = speed;
          obj.speed_shaft2 = speed;
          obj.accel_shaft1 = acceleration;
          obj.accel_shaft2 = acceleration;
          obj.ext_torque_shaft1 = torque;
          obj.ext_torque_shaft2 = torque;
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
          obj = obj.checkChambersOpenToVents();
      end
      
      function obj = checkChambersOpenToVents(obj)

          res = 0;
          for i = 1:1:obj.vent_number
              res = res + checkChamberOpenToVent(obj.chamber1.c_start,obj.chamber1.c_end,obj.vent_start(i),obj.vent_stop(i));
          end
          obj.chamber1.openToVent = res;
          
%           for i = 1:1:obj.vent_number
%               if mod(obj.chamber1.c_end,2*pi) > mod(obj.vent_start(i),2*pi) && mod(obj.chamber1.c_start,2*pi) > mod(obj.vent_start(i),2*pi)
%                   obj.chamber1.openToVent = 0;
%               elseif mod(obj.chamber1.c_start,2*pi) <  mod(obj.vent_stop(i),2*pi) && mod(obj.chamber1.c_end,2*pi) < mod(obj.vent_stop(i),2*pi)
%                   obj.chamber1.openToVent = 0;
%               else
%                   obj.chamber1.openToVent = 1;
%               end
%           end
          
          res = 0;
          for i = 1:1:obj.vent_number
              res = res + checkChamberOpenToVent(obj.chamber2.c_start,obj.chamber2.c_end,obj.vent_start(i),obj.vent_stop(i));
          end
          obj.chamber2.openToVent = res;
          
%           for i = 1:1:obj.vent_number
%               if mod(obj.chamber2.c_end,2*pi) > mod(obj.vent_start(i),2*pi) && mod(obj.chamber2.c_start,2*pi) > mod(obj.vent_start(i),2*pi)
%                   obj.chamber2.openToVent = 0;
%               elseif mod(obj.chamber2.c_start,2*pi) <  mod(obj.vent_stop(i),2*pi) && mod(obj.chamber2.c_end,2*pi) < mod(obj.vent_stop(i),2*pi)
%                   obj.chamber2.openToVent = 0;
%               else
%                   obj.chamber2.openToVent = 1;
%                   break
%               end
%           end
          
          res = 0;
          for i = 1:1:obj.vent_number
              res = res + checkChamberOpenToVent(obj.chamber3.c_start,obj.chamber3.c_end,obj.vent_start(i),obj.vent_stop(i));
          end
          obj.chamber3.openToVent = res;
          
%           for i = 1:1:obj.vent_number
%               if mod(obj.chamber3.c_end,2*pi) > mod(obj.vent_start(i),2*pi) && mod(obj.chamber3.c_start,2*pi) > mod(obj.vent_start(i),2*pi)
%                   obj.chamber3.openToVent = 0;
%               elseif mod(obj.chamber3.c_start,2*pi) <  mod(obj.vent_stop(i),2*pi) && mod(obj.chamber3.c_end,2*pi) < mod(obj.vent_stop(i),2*pi)
%                   obj.chamber3.openToVent = 0;
%               else
%                   obj.chamber3.openToVent = 1;
%                   break
%               end
%           end
          
          res = 0;
          for i = 1:1:obj.vent_number
              res = res + checkChamberOpenToVent(obj.chamber4.c_start,obj.chamber4.c_end,obj.vent_start(i),obj.vent_stop(i));
          end
          obj.chamber4.openToVent = res;
          
          
%               alpha = obj.chamber4.c_start; %this angle is between -180 and 180
%               beta =  obj.chamber4.c_end;   %this angle is between -180 and 180
%               %first check if angles are smaller than -90 degrees
%               if alpha < -pi/2
%                   alpha = alpha + 2*pi;
%               end
%               if beta < -pi/2
%                   beta = beta + 2*pi;
%               end
%               
%               v_start = mod(obj.vent_start(i)+pi+2*pi,2*pi)-pi;
%               v_stop = mod(obj.vent_stop(i)+pi+2*pi,2*pi)-pi;
%               if v_start < -pi/2
%                   v_start = v_start + 2*pi;
%               end
%               if v_stop < -pi/2
%                   v_stop = v_stop + 2*pi;
%               end
%               
%               if (alpha < v_start && alpha > v_stop) || (beta < v_start && beta > v_stop)
%                   obj.chamber4.openToVent = 1;
%                   break
%               elseif (alpha > v_start && beta < v_stop)
%                   obj.chamber4.openToVent = 1;
%                   break
%               else
%                   obj.chamber4.openToVent = 0;
%                   if i == 2
%                       obj;
%                   end
%               end
%           end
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
          vol = obj.chamber1.calculateVolume();
          obj.chamber1.pressure = obj.chamber1.starting_pressure * (obj.chamber1.starting_volume/vol)^obj.polytropic_idx;
          obj.chamber1.temperature = obj.chamber1.starting_temperature * (vol / obj.chamber1.starting_volume)^(1-obj.polytropic_idx);
          
          vol = obj.chamber2.calculateVolume();
          obj.chamber2.pressure = obj.chamber2.starting_pressure * (obj.chamber2.starting_volume/vol)^obj.polytropic_idx;
          obj.chamber2.temperature = obj.chamber2.starting_temperature * (vol / obj.chamber2.starting_volume)^(1-obj.polytropic_idx);
          
          vol = obj.chamber3.calculateVolume();
          obj.chamber3.pressure = obj.chamber3.starting_pressure * (obj.chamber3.starting_volume/vol)^obj.polytropic_idx;
          obj.chamber3.temperature = obj.chamber3.starting_temperature * (vol / obj.chamber3.starting_volume)^(1-obj.polytropic_idx);
         
          vol = obj.chamber4.calculateVolume();
          obj.chamber4.pressure = obj.chamber4.starting_pressure * (obj.chamber4.starting_volume/vol)^obj.polytropic_idx;
          obj.chamber4.temperature = obj.chamber4.starting_temperature * (vol / obj.chamber4.starting_volume)^(1-obj.polytropic_idx);
      end
      
      function obj = updateChamberTorques(obj)
          obj = obj.calculateInternalShaftForces();
      end
%           
%           idx = 2;
% del_t = 1e-8; %[s]
% %anti-clockwise direction is positive
% for t = del_t:del_t:1.0 %some arbitrary end time, long enough for model to reach V_final
%     delta_speed_leading = vane_accel_leading(idx-1) * del_t;
%     delta_speed_following = vane_accel_following(idx-1) * del_t;
%     
%     vane_vel_leading(idx) = vane_vel_leading(idx-1) + delta_speed_leading;
%     vane_vel_following(idx) = vane_vel_following(idx-1) + delta_speed_following;
%     
%     delta_x_leading = vane_vel_leading(idx-1)*del_t + vane_accel_leading(idx-1)*del_t^2 / 2;
%     delta_x_following = vane_vel_following(idx-1)*del_t + vane_accel_following(idx-1)*del_t^2 / 2;
%     
%     vane_pos_leading(idx) = vane_pos_leading(idx-1) + delta_x_leading;
%     vane_pos_following(idx) = vane_pos_following(idx-1) + delta_x_following;
%     x(idx) = vane_pos_leading(idx) - vane_pos_following(idx);
%     
%     time(idx) = t;
%     
%     V(idx) = d * (R^2 - r^2) * x(idx) * 0.5;
%     
%     pressure(idx) = pressure(1) * (V(1)/V(idx))^polytropic_idx;
%     temperature(idx) = temperature(1)*(V(idx)/V(1))^(1-polytropic_idx);
%     Fp(idx) = pressure(idx-1) * 2 * vane_area;% - suction_pressure * area;
%     torque_from_gases(idx) = Fp(idx) * lever_arm;
%     
%     vane_torque_leading(idx) = -torque_to_apply + torque_from_gases(idx);
%     vane_torque_following(idx) = +torque_to_apply - torque_from_gases(idx);
%     vane_accel_leading(idx) = vane_torque_leading(idx) / vane_moment_of_inertia;
%     vane_accel_following(idx) = vane_torque_following(idx) / vane_moment_of_inertia;
% 
%     work(idx) = torque_from_gases(idx) * delta_x_leading - torque_from_gases(idx) * delta_x_following; %this is a product of torque applied by gases, and delta_x
%     vane_work_leading(idx) = -torque_to_apply * delta_x_leading;
%     vane_work_following(idx) = +torque_to_apply * delta_x_following;
%     
%     bisector_pos(idx) = (vane_pos_leading(idx)+vane_pos_following(idx))/2;
%     if (V(idx) <= V_initial/compression_ratio)
%         fprintf("ended loop as max compression achieved\n");
%         break;
%     end
%     if (bisector_pos(idx) >= pi/2) 
%         fprintf("ended loop as reached 90 deg rev\n");
%         break;
%     end
%     
%     idx = idx+1;
% end
%       end
      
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
          alpha = c_start; %this angle is between -180 and 180
          beta =  c_end;   %this angle is between -180 and 180
          %first check if angles are smaller than -90 degrees
          if alpha < -pi/2
              alpha = alpha + 2*pi;
          end
          if beta < -pi/2
              beta = beta + 2*pi;
          end
          
          v_start = mod(v_start+pi+2*pi,2*pi)-pi;
          v_stop = mod(v_stop+pi+2*pi,2*pi)-pi;
          if v_start < -pi/2
              v_start = v_start + 2*pi;
          end
          if v_stop < -pi/2
              v_stop = v_stop + 2*pi;
          end
          
          if (alpha < v_start && alpha > v_stop) || (beta < v_start && beta > v_stop)
              res = 1;
          elseif (alpha > v_start && beta < v_stop)
              res = 1;
          else
              res = 0;
          end
      end
      