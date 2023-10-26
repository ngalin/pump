close all;clear clear all;

ext_pressure = 100e3; %[Pa]
ext_temperature = 295; %[K]

r = 0.012904; %[m] shaft radius
R = 0.038711; %[m] vane outer radius
theta = (40/360)*pi; %[deg] vane angular width

d = 2*r; %[m] vane thickness
lever_arm = (R+r)/2; %[m] vane lever arm
vane_area = (R-r) * d;

J1 = 0.000623; %[kgm^2] - moment of inertia of vane (calculated from Python engine sim, using standard steel density)
J2 = J1; %[kgm^2] - moment of inertia of vane

%so, when moving from 40 to 180 degrees shaft1 has speed equal to
%(180-40)/time_step, and then from 180 to 220 degrees has a speed equal to
%(220-180)/time_step, etc. 
%c = CombustionChamberClass(45,-5,40,J1,J2,r,R,d,ext_pressure,ext_temperature);
c = CombustionChamberClass(45,0,40,J1,J2,r,R,d,ext_pressure,ext_temperature);

%speed, motion profile:
time_step = 0.01*4;%[second]
shaft1_motion_seq = [45, 180, 225, 360, 405, 540, 585, 720, 765]; %[degrees]
shaft2_motion_seq = [0, 45, 180, 225, 360, 405, 540, 585, 720]; %[degrees]

%need to calculate the acceleration required to move from one position to
%next, taking into account the starting speed of the shafts
starting_speed = 0;
c = c.setSpeedShafts(starting_speed,starting_speed);

% shaft1_dist_seq = shaft1_motion_seq(2:end) - shaft1_motion_seq(1:end-1);
% shaft1_halfDist_seq = shaft1_dist_seq / 2;
shaft1_halfDist_seq = deg2rad([67.5, 67.5, 22.5, 22.5, 67.5, 67.5, 22.5, 22.5, 67.5, 67.5, 22.5, 22.5]);
shaft1_accel_seq = (shaft1_halfDist_seq - starting_speed * time_step) / time_step^2; %not multiplying by two, because we increase and decrease speed over the interval, to have starting speed, equal to ending speed, d = a*t^2/2
shaft2_halfDist_seq = deg2rad([22.5, 22.5, 67.5, 67.5, 22.5, 22.5, 67.5, 67.5, 22.5, 22.5, 67.5, 67.5]);
shaft2_accel_seq = (shaft2_halfDist_seq - starting_speed * time_step) / time_step^2;

%converting the acceleration to torque: (this is the external torque to be
%applied to vanes as they move over the angular intervals given in
%shaft1/2_motion_seq:
%NOTE: need to apply the torque with alternating signs: acceleration
%followed by deceleration. 
shaft1_torq_seq = shaft1_accel_seq * J1;
shaft2_torq_seq = shaft2_accel_seq * J2;



%VENT DEFINITIONS AND PLACEMENT:
INLET = -1;
OUTLET = 1;
inlet_pressure = 100e3;
inlet_temperature = 295; 
outlet_pressure = 200e3;
outlet_temperature = 295;
c = c.setInletPressureTemperature(inlet_pressure,inlet_temperature);
c = c.setOutletPressureTemperature(outlet_pressure,outlet_temperature);
%IN VENTS:
c = c.insertVent(deg2rad(45),deg2rad(5),INLET); %#1
c = c.insertVent(deg2rad(-135),deg2rad(-175),INLET); %#2

%OUT VENTS:
c = c.insertVent(deg2rad(180),deg2rad(140),OUTLET); %#3
c = c.insertVent(deg2rad(0),deg2rad(-40),OUTLET); %#4

%constant external torque to be applied, could model torque to overcome
%friction:
external_torque_vane1 = 0;
external_torque_vane2 = 0;

idx = 1;
pos1(idx) = c.pos_shaft1;
pos2(idx) = c.pos_shaft2;

speed1(idx) = c.speed_shaft1;
speed2(idx) = c.speed_shaft2;

pressure1(idx) = c.chamber1.pressure;
pressure2(idx) = c.chamber2.pressure;
pressure3(idx) = c.chamber3.pressure;
pressure4(idx) = c.chamber4.pressure;

vol1(idx) = (c.chamber1.calculateVolume()/(2*pi))*pi*c.d*(c.R^2 - c.r^2);
vol2(idx) = (c.chamber2.calculateVolume()/(2*pi))*pi*c.d*(c.R^2 - c.r^2);
vol3(idx) = (c.chamber3.calculateVolume()/(2*pi))*pi*c.d*(c.R^2 - c.r^2);
vol4(idx) = (c.chamber4.calculateVolume()/(2*pi))*pi*c.d*(c.R^2 - c.r^2);

torque1(idx) = c.int_torque_shaft1;
torque2(idx) = c.int_torque_shaft2;

temp1(idx) = c.chamber1.temperature;
temp2(idx) = c.chamber2.temperature;
temp3(idx) = c.chamber3.temperature;
temp4(idx) = c.chamber4.temperature;

chamber1_openToVent(idx) = c.chamber1.openToVent;
chamber2_openToVent(idx) = c.chamber2.openToVent;
chamber3_openToVent(idx) = c.chamber3.openToVent;
chamber4_openToVent(idx) = c.chamber4.openToVent;

chamber1_openToVentNum(idx) = c.chamber1.openToVentNum;
chamber1_openToVentType(idx) = c.chamber1.openToVentType;
chamber2_openToVentNum(idx) = c.chamber2.openToVentNum;
chamber2_openToVentType(idx) = c.chamber2.openToVentType;
chamber3_openToVentNum(idx) = c.chamber3.openToVentNum;
chamber3_openToVentType(idx) = c.chamber3.openToVentType;
chamber4_openToVentNum(idx) = c.chamber4.openToVentNum;
chamber4_openToVentType(idx) = c.chamber4.openToVentType;

pos_chamber1_start(idx) = c.chamber1.c_start;
pos_chamber1_end(idx) = c.chamber1.c_end;
pos_chamber4_start(idx) = c.chamber4.c_start;
pos_chamber4_end(idx) = c.chamber4.c_end;

moles1(idx) = c.chamber1.moles;
moles2(idx) = c.chamber2.moles;
moles3(idx) = c.chamber3.moles;
moles4(idx) = c.chamber4.moles;

ext_torque1(idx) = external_torque_vane1;
ext_torque2(idx) = external_torque_vane2;

del_t = 1e-6*4; %seconds
N = 3e5/2*4;
total_time = del_t*N

for t = del_t:del_t:N*del_t %some arbitrary end time
    
    %compensate for any pressure imbalances inside the chamber:
    external_torque_vane1 = -c.int_torque_shaft1;
    external_torque_vane2 = -c.int_torque_shaft2;
    
    if pos1(idx) <= deg2rad(112.5)
        external_torque_vane1 = external_torque_vane1 + shaft1_torq_seq(1);
    elseif (pos1(idx) > deg2rad(112.5)) && (pos1(idx) <= deg2rad(180))
        external_torque_vane1 = external_torque_vane1 - shaft1_torq_seq(2);
    elseif (pos1(idx) > deg2rad(180)) && (pos1(idx) <= deg2rad(202.5))
        external_torque_vane1 = external_torque_vane1 + shaft1_torq_seq(3);
    elseif (pos1(idx) > deg2rad(202.5)) && (pos1(idx) <= deg2rad(225))
        external_torque_vane1 = external_torque_vane1 - shaft1_torq_seq(4);
    elseif (pos1(idx) > deg2rad(225)) && (pos1(idx) <= deg2rad(292.5))
        external_torque_vane1 = external_torque_vane1 + shaft1_torq_seq(5);
    elseif (pos1(idx) > deg2rad(292.5)) && (pos1(idx) <= deg2rad(360))
        external_torque_vane1 = external_torque_vane1 - shaft1_torq_seq(6);
    elseif (pos1(idx) > deg2rad(360)) && (pos1(idx) <= deg2rad(382.5))
        external_torque_vane1 = external_torque_vane1 + shaft1_torq_seq(7);        
    else
        idx
        break
    end
    if pos2(idx) <= deg2rad(22.5)
        external_torque_vane2 = external_torque_vane2 + shaft2_torq_seq(1);
    elseif (pos2(idx) > deg2rad(22.5)) && (pos2(idx) <= deg2rad(45))
        external_torque_vane2 = external_torque_vane2 - shaft2_torq_seq(2);
    elseif (pos2(idx) > deg2rad(45)) && (pos2(idx) <= deg2rad(112.5))
        external_torque_vane2 = external_torque_vane2 + shaft2_torq_seq(3);
    elseif (pos2(idx) > deg2rad(112.5)) && (pos2(idx) <= deg2rad(180))
        external_torque_vane2 = external_torque_vane2 - shaft2_torq_seq(4);
    elseif (pos2(idx) > deg2rad(180)) && (pos2(idx) <= deg2rad(202.5))
        external_torque_vane2 = external_torque_vane2 + shaft2_torq_seq(5);
    elseif (pos2(idx) > deg2rad(202.5)) && (pos2(idx) <= deg2rad(225))
        external_torque_vane2 = external_torque_vane2 - shaft2_torq_seq(6);
    elseif (pos2(idx) > deg2rad(225)) && (pos2(idx) <= deg2rad(292.5))
        external_torque_vane2 = external_torque_vane2 + shaft2_torq_seq(7);        
    else
        idx
        break
    end
    
    ext_torque1(idx) = external_torque_vane1;
    ext_torque2(idx) = external_torque_vane2;

    c = c.moveShafts(del_t,external_torque_vane1,external_torque_vane2); %here is where we apply external torque
    idx = idx+1;
    pos1(idx) = c.pos_shaft1;
    pos2(idx) = c.pos_shaft2;
    speed1(idx) = c.speed_shaft1;
    speed2(idx) = c.speed_shaft2;
    pressure1(idx) = c.chamber1.pressure;
    pressure2(idx) = c.chamber2.pressure;
    pressure3(idx) = c.chamber3.pressure;
    pressure4(idx) = c.chamber4.pressure;
    
    pos_chamber1_start(idx) = c.chamber1.c_start;
    pos_chamber1_end(idx) = c.chamber1.c_end;
    pos_chamber4_start(idx) = c.chamber4.c_start;
    pos_chamber4_end(idx) = c.chamber4.c_end;

    torque1(idx) = c.int_torque_shaft1;
    torque2(idx) = c.int_torque_shaft2;
    
    vol1(idx) = (c.chamber1.calculateVolume()/(2*pi))*pi*c.d*(c.R^2 - c.r^2);
    vol2(idx) = (c.chamber2.calculateVolume()/(2*pi))*pi*c.d*(c.R^2 - c.r^2);
    vol3(idx) = (c.chamber3.calculateVolume()/(2*pi))*pi*c.d*(c.R^2 - c.r^2);
    vol4(idx) = (c.chamber4.calculateVolume()/(2*pi))*pi*c.d*(c.R^2 - c.r^2);

    temp1(idx) = c.chamber1.temperature;
    temp2(idx) = c.chamber2.temperature;
    temp3(idx) = c.chamber3.temperature;
    temp4(idx) = c.chamber4.temperature;
    
    chamber1_openToVent(idx) = c.chamber1.openToVent;
    chamber1_openToVentNum(idx) = c.chamber1.openToVentNum;
    chamber1_openToVentType(idx) = c.chamber1.openToVentType;
    chamber2_openToVent(idx) = c.chamber2.openToVent;
    chamber2_openToVentNum(idx) = c.chamber2.openToVentNum;
    chamber2_openToVentType(idx) = c.chamber2.openToVentType;
    chamber3_openToVent(idx) = c.chamber3.openToVent;
    chamber3_openToVentNum(idx) = c.chamber3.openToVentNum;
    chamber3_openToVentType(idx) = c.chamber3.openToVentType;
    chamber4_openToVent(idx) = c.chamber4.openToVent;
    chamber4_openToVentNum(idx) = c.chamber4.openToVentNum;
    chamber4_openToVentType(idx) = c.chamber4.openToVentType;

    moles1(idx) = c.chamber1.moles;
    moles2(idx) = c.chamber2.moles;
    moles3(idx) = c.chamber3.moles;
    moles4(idx) = c.chamber4.moles;
    
    %chamber1_inflow(idx) = 
    if mod(idx,N/10) == 0
        disp(idx);
    end
end

total_moles = moles1 + moles2 + moles3 + moles4;
 
%calculating various pump performance parameters:
fprintf("The pump chamber dimensions are: \n");
fprintf("\t outer radius: %.2f [mm],\n",R*1000);
fprintf("\t inner radius: %.2f [mm],\n",r*1000);
fprintf("\t thickness: %.2f [mm],\n",d*1000);
fprintf("\t minimum volume: %.2f [mL],\n",2*min(vol1)*1e6);
fprintf("\t maximum volume: %.2f [mL].\n",2*max(vol1)*1e6);
min_volume = min(vol1);
max_volume = max(vol1);
delta_vol = (max_volume - min_volume)*1e6;
fprintf("The volume moved in/out is: %.2f mL\n",delta_vol);
fprintf("The pressure differential is: %.2f [kPa] (%.2f psi)\n",(outlet_pressure-inlet_pressure)/1e3,0.145038*(outlet_pressure-inlet_pressure)/1e3);
fprintf("The theoretical work done (area under the PV rectangle) is: %.2f [J]\n",(outlet_pressure-inlet_pressure)*(max(vol1)-min(vol1))*4);

end_idx = 55541;
vol_IN = 0;
del_vol = vol1(2:end_idx) - vol1(1:end_idx-1);
vol_IN = vol_IN + sum(del_vol(chamber1_openToVentType(1:end_idx) == INLET));
del_vol = vol2(2:end_idx) - vol2(1:end_idx-1);
vol_IN = vol_IN + sum(del_vol(chamber2_openToVentType(1:end_idx-1) == INLET));
del_vol = vol3(2:end_idx) - vol3(1:end_idx-1);
vol_IN = vol_IN + sum(del_vol(chamber3_openToVentType(1:end_idx) == INLET));
del_vol = vol4(2:end_idx) - vol4(1:end_idx-1);
vol_IN = vol_IN + sum(del_vol(chamber4_openToVentType(1:end_idx-1) == INLET));
fprintf("Volume INLET: %.2f mL\n", vol_IN*1e6);

vol_OUT = 0;
del_vol = vol1(2:end_idx) - vol1(1:end_idx-1);
vol_OUT = vol_OUT + sum(del_vol(chamber1_openToVentType(1:end_idx-1) == OUTLET));
del_vol = vol2(2:end_idx) - vol2(1:end_idx-1);
vol_OUT = vol_OUT + sum(del_vol(chamber2_openToVentType(1:end_idx) == OUTLET));
del_vol = vol3(2:end_idx) - vol3(1:end_idx-1);
vol_OUT = vol_OUT + sum(del_vol(chamber3_openToVentType(1:end_idx-1) == OUTLET));
del_vol = vol4(2:end_idx) - vol4(1:end_idx-1);
vol_OUT = vol_OUT + sum(del_vol(chamber4_openToVentType(1:end_idx) == OUTLET));
fprintf("Volume OUTLET: %.2f mL\n", vol_OUT*1e6);

fprintf("This inlet/outlet motion of fluid happens in: %.2f [ms]\n",sum(del_t*end_idx)*1e3);
fprintf("This translates to a flow rate of: %.2f [LPM]\n", vol_IN*1e6/1000 / (sum(del_t*end_idx))*60);

fprintf("The average speed of rotation of the vanes inside the chamber is: %.f [RPM]\n", (mean([speed1(1:end_idx) speed2(1:end_idx)]))*60/(2*pi));
fprintf("The average (min/max) torque required from electrical machine 1 is: %f (%f, %f) [Nm]\n", mean(ext_torque1(1:end_idx)), min(ext_torque1(1:end_idx)), max(ext_torque1(1:end_idx)));
fprintf("The average (min/max) torque required from electrical machine 2 is: %f (%f, %f) [Nm]\n", mean(ext_torque2(1:end_idx)), min(ext_torque2(1:end_idx)), max(ext_torque2(1:end_idx)));

%work calculations, work is: torque x del_pos
del_pos1 = pos1(2:end_idx) - pos1(1:end_idx-1);
work1 = del_pos1 .* ext_torque1(1:end_idx-1);
fprintf("The work done by EM1 over this period of time is: %.2f [J]\n", sum(work1));
del_pos2 = pos2(2:end_idx) - pos2(1:end_idx-1);
work2 = del_pos2 .* ext_torque2(1:end_idx-1);
fprintf("The work done by EM2 over this period of time is: %.2f [J]\n", sum(work2));
fprintf("The total work done by EMs is: %.2f [J]\n", (sum(work1)+sum(work2)));

%power calculations, power is: torque x speed
power1 = ext_torque1(1:end_idx) .* speed1(1:end_idx);
power2 = ext_torque2(1:end_idx) .* speed2(1:end_idx);
fprintf("The power required from EM1 over this period - ave (min, max) is: %.2f (%.2f, %.2f) [W]\n", mean(power1), min(power1), max(power1));
fprintf("The power required from EM2 over this period - ave (min, max) is: %.2f (%.2f, %.2f) [W]\n", mean(power2), min(power2), max(power2));

fprintf("We can use the torque required/delivered by EMs to calculate the relative (to inlet) pressure of the fluid inside the pump: force = torque / lever_arm, and pressure = force / area.\n");
fprintf("Knowing the moment of inertia of the vanes, and the force we need to apply to accelerate the vanes in order to achieve the motion we want,\n");
fprintf("we know that any force/torque on top of that is overcoming the force due to a pressure differential between the inlet/outlet chambers. \n");
fprintf("So, we use the 'internal torque', and calculate the pressure differential to be: %.2f [kPa].\n",mean(abs(torque1 / lever_arm / vane_area / 1e3 / 2)));


%print out chamber dimensions: