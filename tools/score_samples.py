"""Additional VSCO 2 CE sections for the second half of the score.

This reads the same CC0 sample tree and SHA metadata as get_samples.py.
The release package contains finished performances only, not the source WAVs.
"""
from concurrent.futures import ThreadPoolExecutor
import json, re, sys
sys.dont_write_bytecode = True
import get_samples as stock

INSTRUMENTS = {
    "reed": ("Woodwinds/Clarinet/susLong", r"_[A-G]#?[234]_v[13]_rr1_sum\.wav"),
    "bassoon": ("Woodwinds/Bassoon/sus", r"_[A-G]#?[0123]_v1_1\.wav"),
    "solo": ("Strings/Solo Violin/Arco Vib", r"_[A-G]#?[345]_[pf]\.wav"),
    "pizz": ("Strings/Cello Section/pizzT", r"_v[12]_RR1\.wav"),
    "snap": ("Strings/Violin Section/Pizz", r"_v[12]_rr1\.wav"),
    "trumpet": ("Brass/Trumpet/sus", r"_v[13]_rr1\.wav"),
    "tuba": ("Brass/Tuba/sus", r"_v[13]_rr1_Mid\.wav"),
    "pipes": ("Keys/Organ/Loud", r"Rode_Man3Open_(01|07|13|19|25|31|37|43|49)\.wav"),
    "glock": ("Percussion/Glock", r"_medium_[A-G][456]\.wav"),
    "bars": ("Percussion/Marimba", r"_loud_01\.wav"),
    "snare": ("VSCO 1 Percussion/drums/snare/drum3_marching", r"_((p|f|pp)_[12]|mp_1)\.wav"),
    "tenor": ("VSCO 1 Percussion/drums/tenor/tenor_lower", r"_(mf|f|pp)_[12]\.wav"),
    "iron": ("VSCO 1 Percussion/varMetal/various", r"^brake_(mp|mf_1|fff)\.wav"),
    "clash": ("VSCO 1 Percussion/varMetal/Cymbals/clash", r"^crash_hit_(pp|ff)_loose\.wav")
}

if __name__ == "__main__":
    info=json.loads((stock.BASE / "tree.json").read_text(encoding="utf-8-sig"))
    assert info["sha"] == stock.REV
    stock.BASE = stock.BASE.parent / "score" / "layers"
    jobs = [(k,e) for k,(directory,rx) in INSTRUMENTS.items() for e in info["tree"]
            if e["path"].rsplit("/",1)[0] == directory and re.search(rx,e["path"].split("/")[-1],re.I)]
    print("Notes", len(jobs), "MiB", sum(e["size"] for _,e in jobs)//1048576,flush=True)
    with ThreadPoolExecutor(4) as pool:
        sizes=list(pool.map(stock.fetch,jobs))
    if not all(sizes):
        raise SystemExit("Missing samples. Rerun to resume.")
    print("All requested sections on disk.",flush=True)
