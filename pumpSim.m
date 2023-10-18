close all;clear clear all;

ext_pressure = 100e3; %[Pa]
ext_temperature = 295; %[K]

r = 0.012904;
R = 0.038711;
theta = (40/360)*pi;

d = 2*r;
lever_arm = (R+r)/2;

J1 = 0.000623; %[kgm^2]
J2 = J1;

%c = CombustionChamberClass(45,-5,40,J1,J2,r,R,d,ext_pressure,ext_temperature);
c = CombustionChamberClass(40,0,40,J1,J2,r,R,d,ext_pressure,ext_temperature);
c = c.setSpeedShafts(0,0);

% % %IN VENTS:
% c = c.insertVent(deg2rad(0),deg2rad(-40));
% c = c.insertVent(deg2rad(180),deg2rad(140));
% 
% %OUT VENTS:
% c = c.insertVent(deg2rad(40),deg2rad(0));
% c = c.insertVent(deg2rad(-140),deg2rad(-180));

c = c.insertVent(deg2rad(5),deg2rad(-5));
c = c.insertVent(deg2rad(-175),deg2rad(175));

external_torque_vane1 = 0;
external_torque_vane2 = 1;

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

del_t = 1e-6; %seconds
N = 1e5/2;

for t = del_t:del_t:N*del_t %some arbitrary end time, long enough for model to reach V_final
    external_torque_vane1 = -c.int_torque_shaft1;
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

    if vol3(idx)*1e6 > 70
        idx;
    end

    temp1(idx) = c.chamber1.temperature;
    temp2(idx) = c.chamber2.temperature;
    temp3(idx) = c.chamber3.temperature;
    temp4(idx) = c.chamber4.temperature;
    
    chamber1_openToVent(idx) = c.chamber1.openToVent;
    chamber2_openToVent(idx) = c.chamber2.openToVent;
    chamber3_openToVent(idx) = c.chamber3.openToVent;
    chamber4_openToVent(idx) = c.chamber4.openToVent;
    
    moles1(idx) = c.chamber1.moles;
    moles2(idx) = c.chamber2.moles;
    moles3(idx) = c.chamber3.moles;
    moles4(idx) = c.chamber4.moles;
    
    if mod(idx,N/10) == 0
        disp(idx);
    end
end

total_moles = moles1 + moles2 + moles3 + moles4;

 
