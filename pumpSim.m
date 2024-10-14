close all;clear clear all;
pressure_difference = 98e3;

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
rpm = 50;
time_step = 1/(rpm/60)/8; % 0.16;%5;%[second]
shaft1_motion_seq = [45, 180, 225, 360, 405, 540, 585, 720, 765]; %[degrees]
shaft2_motion_seq = [0, 45, 180, 225, 360, 405, 540, 585, 720]; %[degrees]

%need to calculate the acceleration required to move from one position to
%next, taking into account the starting speed of the shafts
%CORRECTION - this is not necessary, instead just update the
%"time_step" variable above
starting_speed = deg2rad(90)/time_step/2-0.1;
starting_speed = starting_speed;%/ 2;
c = c.setSpeedShafts(starting_speed,starting_speed);

% shaft1_dist_seq = shaft1_motion_seq(2:end) - shaft1_motion_seq(1:end-1);
% shaft1_halfDist_seq = shaft1_dist_seq / 2;
shaft1_halfDist_seq = deg2rad([67.5, 67.5, 22.5, 22.5, 67.5, 67.5, 22.5, 22.5, 67.5, 67.5, 22.5, 22.5]);
shaft1_accel_seq = (2*shaft1_halfDist_seq - 2*starting_speed * time_step) / time_step^2; %not multiplying by two, because we increase and decrease speed over the interval, to have starting speed, equal to ending speed, d = a*t^2/2
shaft2_halfDist_seq = deg2rad([22.5, 22.5, 67.5, 67.5, 22.5, 22.5, 67.5, 67.5, 22.5, 22.5, 67.5, 67.5]);
shaft2_accel_seq = (2*shaft2_halfDist_seq - 2*starting_speed * time_step) / time_step^2; 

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
outlet_pressure = inlet_pressure + pressure_difference;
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

del_t = 1e-6*10; %seconds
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

performanceChars