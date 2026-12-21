"""Only the far crowd outline is embedded in the indoor clothing."""
from shape import SKIN,HAIR
from portraits import Portrait

class Uncovered(Portrait):
    def make(self):
        m=self.m
        if m.mid:return
        m.face_name="admit_"+self.p["id"]
        m.loft([(1.381,.056,.058),(1.463,.055,.057,0,-.009),
                (1.505,.049,.051,0,-.024),(1.545,.05,.05,0,-.03),
                (1.594,.047,.046,0,-.029)],self.skin,SKIN,2,n=27,m=3)
        self.contour()
        if self.p['id']=='clerk':
            m.oval((0,1.603,.077),(.061,.049,.042),self.hair,HAIR,3,n=19,rows=11)
        if self.p['id']=='child':
            for side in (-1,1):
                m.oval((.069*side,1.597,.037),(.038,.06,.038),self.hair,HAIR,3,n=17,rows=11)
