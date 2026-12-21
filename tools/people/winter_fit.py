"""Blocks for the north-line coats and padded trousers.

Numbers are millimetres on the full-size tailor's dummy, before the character's
height is applied. They describe the *outside* cloth including the lining and
winter layers. The skeleton, sleeve end, shoes and neck fittings are common.
"""
from dataclasses import dataclass
import numpy as np


@dataclass(frozen=True)
class Block:
    chest:int                  # breadth below the arms
    depth:int                  # chest, front to back
    waist:int                  # at the belt
    stomach:int                # belt, front to back
    hip:int                    # coat over the widest point of the seat
    cap:int                    # sleeve cap control span
    arm:int                    # width of the insulated sleeve at mid-biceps
    forearm:int                # sleeve over the wrist extensors
    knee:int                   # padded trouser knee
    calf:int                   # trouser leg at the boot top
    height:int                 # belt height
    hem:int                    # hem at the side seam
    fall:int                   # shoulder slope / additional drop
    pitch:int                  # anterior bow at waist (+) or seat (-)
    seat_scale:float=0.0       # passengers, to keep cushion contact in world metres

    @property
    def seated(self):
        return self.seat_scale>0.

    @property
    def belt(self):
        return self.height*.001

    @property
    def cap_half(self):
        return self.cap*.0005

    def body(self,kind):
        """Horizontal cross sections. A relatively flat front above the
        belt and a rounded seat below it give the shell a changing pitch.
        The highest section terminates at the existing collar seam.
        """
        # Anchor on the hips. Increasing insulation should not make the
        # skirt stand out like a hoop or drive a pocket behind the sleeve.
        h,b=self.hem,self.height
        w,d=self.chest,self.depth
        hip,waist=self.hip,self.waist
        stomach=self.stomach
        # Bias-cut skirts fall straight for a short distance before opening
        # enough to clear the upper leg when the wearer walks up the track.
        ease={"work":4,"shear":8,"great":38,"long":29,"padded":20}[kind]
        width=hip+ease
        if self.seated:width-=8
        hip_depth=stomach*.54+hip*.414
        # The vent on a walking coat needs fore/aft room for the stride.
        skirt=hip_depth+{"work":2,"shear":2,"padded":34,"great":54,"long":53}[kind]
        if self.seated:skirt=max(skirt,337 if kind in ("work","shear") else 354)
        tail=[[h,width-12,skirt-14,6],[h+6,width,skirt,6],
              [h+25,width+1,skirt+1,7],[h+48,width-2,skirt,8]]
        for y,width_mm,depth_mm,z in ((736,hip+18,hip_depth+28,10),(826,hip+3,hip_depth+10,14)):
            if y>tail[-1][0]+9:tail.append([y,width_mm,depth_mm,z])
        belly=self.pitch
        # Shoulder cloth is shortened laterally. Its curve and sleeve end
        # use the same parameterisation at every detail level.
        rows=tail+[
            [911,hip,hip_depth,12],
            [b-54,.63*waist+.37*hip,.6*stomach+.4*hip_depth,7.-.24*belly],
            [b-24,waist+6,stomach+6,4.-.5*belly],
            [b+2,waist,stomach,3.-.63*belly],
            [b+27,waist+7,stomach+6,1.-.93*belly],
            [b+52,waist+13,stomach+13,-belly],
            [1134,.71*waist+.29*w,.67*stomach+.33*d,-1.-belly],
            [1185,.54*waist+.46*w,.40*stomach+.6*d,-2.-.76*belly],
            [1238,.24*waist+.76*w,.96*d,-4.-.37*belly],
            [1284,w,d,-3.],
            [1316,w+4,d-4,1.],
            [1360,w+16,d-21,5.],
            [1402,w+16,d-51,5.],
            [1436,w+6,d*.727,4.],
            [1461,w*.862,d*.642,2.],
            [1483,w*.678,158,-1.],
            [1497,156,134,-9.]]
        values=np.asarray(rows,dtype=float)*.001
        values[:,1:3]*=.5
        return values


#                  rib   belt  hips shoulder arm forearm knee calf belt hem pitch
# The keeper's formal coat has a distinct waist. Pit work calls for eased
# backs and heavier sleeves. The purser and reader use different postures
# even when dressed in a long coat with the same fastening.
CUTS={
    "keeper":         Block(393,282,343,248,408,552,125,119,143,141,1029,626, 5,  2),
    "traveller":      Block(343,254,309,223,382,487,108,105,128,131,1044,756,14, -5),
    "medic":          Block(358,264,318,229,396,503,113,109,135,136,1031,728,10, -3),
    "parent":         Block(361,263,327,235,398,489,111,105,129,135,1027,618,16,  2),
    "technician":     Block(386,274,337,237,394,541,121,117,140,142,1032,815, 8, -1),
    "stoker":         Block(421,304,376,268,428,582,142,132,156,154,1006,822, 5,  7),
    "climber":        Block(396,284,339,246,404,550,129,123,147,143,1039,773, 7, -2),
    "teacher":        Block(339,243,302,213,378,477,103,101,124,126,1048,657,15, -4),
    "apprentice":     Block(335,249,301,218,369,481,107,104,126,129,1041,768,12, -5),
    "foreman":        Block(414,295,380,275,423,568,135,128,153,149,1003,809,10, 12),
    "coach_farewell": Block(342,254,306,221,381,483,109,105,129,131,1041,754,13, -6,.952),
    "coach_reader":   Block(387,272,353,254,409,529,117,112,138,141,1015,644,17,  8,1.010),
    "coach_porter":   Block(414,296,365,264,423,573,139,131,151,151,1017,816, 6,  4,1.022),
    "coach_pupil":    Block(329,246,298,219,363,476,104,102,124,127,1037,760,16, -3,.884),
    "coach_post":     Block(350,252,318,226,393,491,110,105,132,136,1037,652, 9, -2,.937),
    "coach_quarry":   Block(401,283,352,252,411,553,131,127,147,148,1014,808, 7,  5,.981),
}

def block(m,p):
    name=getattr(m,"face_name","")
    if name in CUTS:return CUTS[name]
    # Drafting previews sometimes use a fresh Builder without a portrait.
    return CUTS[{"great":"keeper","padded":"traveller","long":"teacher",
                 "shear":"stoker","work":"technician"}[p["coat"]]]
