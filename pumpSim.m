close all;clear clear all;

ext_pressure = 100e3; %[Pa]
ext_temperature = 295; %[K]

r = 0.012904; %[m] shaft radius
R = 0.038711; %[m] vane outer radius
theta = (40/360)*pi; %[deg] vane angular width

d = 2*r; %[m] vane thickness
lever_arm = (R+r)/2; %[m] vane lever arm

J1 = 0.000623; %[kgm^2] - moment of inertia of vane (calculated from Python engine sim, using standard steel density)
J2 = J1; %[kgm^2] - moment of inertia of vane

%speed, motion profile:
time_step = 0.01;%[second]
shaft1_motion_seq = [45, 180, 225, 360, 405]; %[degrees]
shaft2_motion_seq = [0, 45, 180, 225, 360]; %[degrees]
% shaft1_motion_seq = [45, 112.5, 180, 202.5, 225, 292.5, 360];
% shaft1_dist_seq = shaft1_motion_seq(2:end) - shaft1_motion_seq(1:end-1);
% shaft1_halfDist_seq = shaft1_dist_seq / 2;
shaft1_halfDist_seq = deg2rad([67.5, 67.5, 22.5, 22.5, 67.5, 67.5, 22.5, 22.5]);
shaft1_accel_seq = shaft1_halfDist_seq / time_step^2; %not multiplying by two, because we increase and decrease speed over the interval, to have starting speed, equal to ending speed, d = a*t^2/2
shaft2_halfDist_seq = deg2rad([22.5, 22.5, 67.5, 67.5, 22.5, 22.5, 67.5, 67.5]);
shaft2_accel_seq = shaft2_halfDist_seq / time_step^2;

%converting the acceleration to torque: (this is the external torque to be
%applied to vanes as they move over the angular intervals given in
%shaft1/2_motion_seq:
%NOTE: need to apply the torque with alternating signs: acceleration
%followed by deceleration. 
shaft1_torq_seq = shaft1_accel_seq * J1;
shaft2_torq_seq = shaft2_accel_seq * J2;

%so, when moving from 40 to 180 degrees shaft1 has speed equal to
%(180-40)/time_step, and then from 180 to 220 degrees has a speed equal to
%(220-180)/time_step, etc. 
%c = CombustionChamberClass(45,-5,40,J1,J2,r,R,d,ext_pressure,ext_temperature);
c = CombustionChamberClass(45,0,40,J1,J2,r,R,d,ext_pressure,ext_temperature);
%later I think I can change the starting speed of the shafts independently
%of the external torque to increase the flow, but for now, leave it at zero
c = c.setSpeedShafts(100,100);

%VENT DEFINITIONS AND PLACEMENT:
INLET = -1;
OUTLET = 1;
% %IN VENTS:
c = c.insertVent(deg2rad(45),deg2rad(5),INLET); %#1
c = c.insertVent(deg2rad(-135),deg2rad(-175),INLET); %#2

%OUT VENTS:
c = c.insertVent(deg2rad(180),deg2rad(140),OUTLET); %#3
c = c.insertVent(deg2rad(0),deg2rad(-40),OUTLET); %#4


% % %IN VENTS:
% c = c.insertVent(deg2rad(0),deg2rad(-40));
% c = c.insertVent(deg2rad(180),deg2rad(140));
% 
% %OUT VENTS:
% c = c.insertVent(deg2rad(40),deg2rad(0));
% c = c.insertVent(deg2rad(-140),deg2rad(-180));
% 
% c = c.insertVent(deg2rad(5),deg2rad(-5));
% c = c.insertVent(deg2rad(-175),deg2rad(175));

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

ext_torque1(idx) = 0;%external_torque_vane1;
ext_torque2(idx) = 0;%external_torque_vane2;

del_t = 1e-6; %seconds
N = 3e5/2;
total_time = del_t*N

for t = del_t:del_t:N*del_t %some arbitrary end time
    if idx == 437
        idx;
    end
    external_torque_vane1 = 0;%-c.int_torque_shaft1;
    external_torque_vane2 = 0;%-c.int_torque_shaft2;
    
%     if pos1(idx) < deg2rad(112.5)
%         external_torque_vane1 = external_torque_vane1 + shaft1_torq_seq(1);
%     elseif (pos1(idx) >= deg2rad(112.5)) && (pos1(idx) < deg2rad(180))
%         external_torque_vane1 = external_torque_vane1 - shaft1_torq_seq(2);
%     elseif (pos1(idx) >= deg2rad(180)) && (pos1(idx) < deg2rad(202.5))
%         external_torque_vane1 = external_torque_vane1 + shaft1_torq_seq(3);
%     elseif (pos1(idx) >= deg2rad(202.5)) && (pos1(idx) < deg2rad(225))
%         external_torque_vane1 = external_torque_vane1 - shaft1_torq_seq(4);
%     elseif (pos1(idx) >= deg2rad(225)) && (pos1(idx) < deg2rad(292.5))
%         external_torque_vane1 = external_torque_vane1 + shaft1_torq_seq(5);
%     elseif (pos1(idx) >= deg2rad(292.5)) && (pos1(idx) < deg2rad(360))
%         external_torque_vane1 = external_torque_vane1 - shaft1_torq_seq(6);
%     else
%         idx;
%     end
%     if pos2(idx) < deg2rad(22.5)
%         external_torque_vane2 = external_torque_vane2 + shaft2_torq_seq(1);
%     elseif (pos2(idx) >= deg2rad(22.5)) && (pos2(idx) < deg2rad(45))
%         external_torque_vane2 = external_torque_vane2 - shaft2_torq_seq(2);
%     elseif (pos2(idx) >= deg2rad(45)) && (pos2(idx) < deg2rad(112.5))
%         external_torque_vane2 = external_torque_vane2 + shaft2_torq_seq(3);
%     elseif (pos2(idx) >= deg2rad(112.5)) && (pos2(idx) < deg2rad(180))
%         external_torque_vane2 = external_torque_vane2 - shaft2_torq_seq(4);
%     elseif (pos2(idx) >= deg2rad(180)) && (pos2(idx) < deg2rad(202.5))
%         external_torque_vane2 = external_torque_vane2 + shaft2_torq_seq(5);
%     elseif (pos2(idx) >= deg2rad(202.5)) && (pos2(idx) < deg2rad(225))
%         external_torque_vane2 = external_torque_vane2 - shaft2_torq_seq(6);
%     else
%         idx;
%     end
    
    ext_torque1(idx) = 0;%external_torque_vane1;
    ext_torque2(idx) = 0;%external_torque_vane2;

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
    
    if mod(idx,N/10) == 0
        disp(idx);
    end
end

total_moles = moles1 + moles2 + moles3 + moles4;

 
