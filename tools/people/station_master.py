"""Zhong keeps the original service coat but has his own age, face and hair.
Build this character against the project's local CC0 mesh, without touching
the other residents or the base bake used by the original campaign.
"""
import head_sculpt as sculpt

def main():
    name="zhong"
    sculpt.CAST[name]=("male",.91,.835,.091,1.635,.12,.124,1.8,1.078)
    sculpt.FEATURES[name]=(4,"bb896d","7c746a",13.1,17.6,10.25,8.24,.24)
    sculpt.SCULPT[name]=(-.26,.62,1.13,1.33,.63,1.13,-.76,.86,1.25)
    sculpt.groom.CAST[name]=("807767",.732,"moustache","service")
    folder=sculpt.ROOT/".work"/"field13"
    folder.mkdir(parents=True,exist_ok=True)
    sculpt.bake([name],(0,1),folder)

if __name__=="__main__":
    main()
