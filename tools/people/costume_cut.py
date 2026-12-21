"""Pattern pieces shared by the winter wardrobe. Lengths are metres."""
from shape import *
from scipy.spatial import cKDTree


def fold(d, width):
    """A shallow compression fold, with a rolled lip either side of a crease."""
    u = d / width
    return (.72 * np.exp(-.64 * (u + 1.64)**2)
            + .39 * np.exp(-.86 * (u - 1.49)**2)
            - np.exp(-1.9 * u**2))


def fade(c, factor):
    return rgb(c) * np.asarray(factor)[..., None]


def xyz(x, y, z):
    return np.stack(np.broadcast_arrays(x, y, z), axis=-1)


def grid(u, v):
    return np.meshgrid(u, v, indexing="xy")


def circles(n):
    return np.arange(n) * TAU / n


def rim(m, points, radius, col, kind, bone, closed=False, axis=None):
    if closed:
        points = np.concatenate([points, points[:1]])
    m.tube(points, radius, col, kind, bone, n=5, axis=axis)

def topstitch(m, points, col, kind, bone, pitch=.0054, gauge=.00057, closed=False):
    """A thread repeatedly entering the cloth at constant distances.
    Keep this in the high-detail layer. One low-sided strand takes the
    curve of the edge and sinks down to a pinhole between each stitch.
    """
    if not m.close:
        return
    q=np.asarray(points)
    if closed:q=np.vstack([q,q[:1]])
    dist=np.r_[0.,np.linalg.norm(np.diff(q,axis=0),axis=1).cumsum()]
    if dist[-1]<pitch:return
    repeats=max(2,round(dist[-1]/pitch))
    # Move the high point slightly either side of centre, as on a line
    # of stitching through the two different thicknesses of a seam.
    j=np.arange(repeats*2+1)
    d=(j+.157*np.sin(j*2.95+m.seed)*(j%2))*dist[-1]/(2*repeats)
    rail=np.stack([np.interp(d,dist,p) for p in q.T],axis=1)
    width=gauge*(.107+.893*(j%2))*(1.+.119*np.sin(j*.412+m.seed))
    m.tube(rail,width,col,kind,bone,n=3)

def rolled_return(m, rail, inset, bias, col, kind, bone, *, across=UP):
    """Fold a cut edge into its facing, retaining a dark curved underside.
    Both rims are sampled from the visible fabric so the join is watertight.
    """
    if not m.mid:return
    t=np.linspace(0.,1.,m.select(3,3,2))[:,None,None]
    section=(1.-t)*rail+t*inset+4.*t*(1.-t)*bias
    wall=np.broadcast_to(np.asarray(across),rail.shape)
    u=np.r_[0.,np.linalg.norm(np.diff(rail,axis=0),axis=1).cumsum()]
    v=np.linalg.norm(section-section[0],axis=-1)
    paint=fade(col,.96-.30*t[:,:,0]+.089*np.sin(t[:,:,0]*math.pi*2.)+.024*np.sin(u*56.))
    m.surface(section,paint,kind,bone,uv=xyz(u,v,0.)[...,:2],out=wall)


def frame(normal, up=UP):
    """Local front (-Z) aligned to the garment's outward normal."""
    z = -norm(np.asarray(normal, float))
    x = norm(np.cross(up, z))
    return np.column_stack([x, np.cross(z, x), z])


def stud(m, at, outer, size, tone, bone, *, enamel=None, horn=False, backing=None):
    """Sculpted shank button or press stud. The back is inside the cloth."""
    if not m.mid:
        return
    m.push(at, frame(outer))
    kind = LEATHER if horn else METAL
    n = m.select(12 if size<.01 else 14, 8, 5)
    angle = circles(n)[None, :]
    # The shank passes through the facing; the projecting edge catches
    # the light. The thin compression dimple is still visible in profile.
    rz = np.array([[.42, -.62], [.55,-.093], [.966, .017], [1., .172],
                   [.904, .336], [.756, .312], [.58, .223], [.22, .269], [.005, .277]])
    if not m.close:
        rz = rz[[0,2,4,8]]
    r, z = (rz * size).T[:, :, None]
    pts = xyz(r*np.cos(angle), r*np.sin(angle), -z)
    patina = np.interp(rz[:, 1], [-.25, .04, .188, .262, .303, .336],
                        [.36, .51, .71, .88, .76, 1.09])
    variation=.951+.066*np.cos(angle*3.+m.seed+at[1]*73.)+.064*np.sin(angle*5.+at[0]*55.)
    colour = fade(tone, patina[:, None]*variation)
    m.surface(pts, colour, kind, bone, out=FWD)
    if m.close and backing is not None:
        outer_r=np.array([.59,1.08,1.32,1.53])[:,None]
        ripple=.082*np.sin(3.*angle+at[1]*47.)
        z=np.array([-.213,.004,-.097,-.388])[:,None]+ripple
        skirt=xyz(outer_r*np.cos(angle),outer_r*np.sin(angle),-z)*size
        tone=fade(backing,np.array([.516,.625,.867,.939])[:,None]+ripple)
        m.surface(skirt,tone,CLOTH,bone,out=FWD)
    if m.close and enamel is not None:
        m.oval([0, 0, -.274*size], [size*.61, size*.61, size*.061], enamel,
               ENAMEL, bone, n=12, rows=4)
    if m.close and horn:
        for s in (-1, 1):
            m.oval([s*.245*size, 0., -.267*size], [size*.131, size*.12, size*.039],
                   "1f1c18", CLOTH, bone, n=6, rows=3)
        m.tube([[-.24*size, 0., -.285*size], [0., .031*size, -.34*size],
                [.24*size, 0., -.27*size]], .063*size, "87694c", CLOTH, bone, n=4)
    m.pop()


def welt(m, points, width, depth, col, kind, bone, *, normal=FWD, stitch=None,
         steps=1, rolled=True):
    """Bias tape or a stitched leather strap, extruded about its centreline.
    Normal may be a function of the strip, so shoulder straps can turn from
    chest to back without twisting at the highest point.
    """
    center = path(points, steps if m.close else 1)
    prescribed = normal(center) if callable(normal) else normal
    tangent = norm(np.gradient(center, axis=0))
    cross = norm(np.cross(tangent, prescribed))
    outer = norm(np.cross(cross, tangent))
    w = width * .5
    if rolled:
        section = np.array([[-.94,-1.], [.92,-1.], [1.,-.11], [.966,.65],
                            [.87,.84], [.7,.76], [0,1.], [-.7,.76],
                            [-.87,.84], [-.966,.65], [-1.,-.11]])
    else:
        section = np.array([[-.98,-1.], [.98,-1.], [1.,.13], [.91,.75],
                            [.0,.94], [-.91,.75], [-1.,.13]])
    if not m.close:
        section = section[[0,1,3,-2]]
    u, v = section.T
    offset = (u[None,:,None]*cross[:,None,:]*w
              + v[None,:,None]*outer[:,None,:]*depth*.5)
    length = np.r_[0., np.cumsum(np.linalg.norm(np.diff(center,axis=0),axis=-1))]
    uv = xyz(w*u[None,:],length[:,None],0.)[:,:,:2].copy()
    paint = fade(col, (.86+.14*v[None,:])*(1.+.022*np.sin(length[:,None]*71.)))
    m.surface(center[:,None,:]+offset,paint,kind,bone,out=offset,uv=uv)
    # A cut strap used to be open at both ends. Turn the edge through
    # the thickness before it enters the pocket, buckle or shoulder.
    if m.mid and np.linalg.norm(center[0]-center[-1])>.0005:
        for i,direction in ((0,-1),(-1,1)):
            end=center[i]+offset[i]
            lip=center[i]+offset[i]*.02+tangent[i]*direction*min(depth*.133,.001)
            m.surface(np.stack([end,lip]),rgb(col)*.729,kind,bone,out=tangent[i]*direction)
    if m.close and stitch is not None:
        for sign in (-1,1):
            thread = center + sign*cross*w*.746 + outer*depth*.396
            m.tube(thread, .00066, stitch, kind, bone, n=4)


def sewn_sheet(m, points, color, kind, bone, normal=FWD, *, uv=None,
               depth=.003, stitch=None, borders=(True,True,True,True)):
    """A patch cut on an already curved surface. Turn its edges back towards
    the garment, with a separate thin piping fitted to the same boundary.
    """
    if uv is None:
        uv = points[..., :2].copy()
    m.surface(points,color,kind,bone,uv=uv,out=normal,wrap=False)
    if not m.mid:
        return
    cols = rgb(color)
    if cols.ndim == 1:
        cols = np.broadcast_to(cols,points.shape)
    outer = np.broadcast_to(normal,points.shape)
    # The four edge indices run around the perimeter.
    edges = [(0,slice(None)), (slice(None),-1),
             (-1,slice(None,None,-1)), (slice(None,None,-1),0)]
    for active, index in zip(borders,edges):
        if not active:
            continue
        rail, face, clr = points[index], outer[index], cols[index]
        if len(rail)<3:
            continue
        wall = np.stack([rail-face*depth,rail])
        edge_color = np.stack([clr*.53,clr*.84])
        m.surface(wall,edge_color,kind,bone,out=np.cross(face,np.gradient(rail,axis=0)),wrap=False)
        if m.close and stitch is not None:
            m.tube(rail, min(.0013,depth*.28), stitch,kind,bone,n=4)


def fur_edge(m,points,outer,color,bone,radius=.005,kind=FUR,seed=9):
    """A few tapered tufts follow the direction of the nap along a cut edge.
    Keep them short at silhouette to avoid a row of spheres or thick rope.
    """
    if not m.close:
        return
    rng = np.random.default_rng(seed+m.seed*39)
    guide = np.asarray(points)
    length = np.linalg.norm(np.diff(guide,axis=0),axis=1).sum()
    count = max(6, int(length/.0024))
    rail = path(guide, max(1, round(count/len(guide))))
    tangent = norm(np.gradient(rail, axis=0))
    exposed = norm(np.broadcast_to(outer, rail.shape)+.28*rng.normal(size=rail.shape))
    side = norm(np.cross(tangent, exposed))
    root = rail - exposed*radius*.4
    shaft = radius * (exposed*rng.uniform(1.09,1.5,(len(rail),1))
                      +tangent*rng.uniform(-1.01,.22,(len(rail),1))
                      +side*rng.uniform(-.8,.88,(len(rail),1)))
    # A serrated strip of linked tufts. Its shared valleys stay clear
    # of zero-area faces and invalid normals in the baked mesh.
    left = root - tangent*radius*.415
    right = root + tangent*radius*.417
    tip = root + shaft
    bottom = np.stack([left,root,right],axis=1).reshape(-1,3)
    top = np.stack([left+shaft*.16,tip,right+shaft*.21],axis=1).reshape(-1,3)
    tone = fade(color,rng.uniform(.76,1.13,len(rail)))
    tint = np.repeat(tone,3,axis=0)
    m.surface(np.stack([bottom,top]), np.stack([tint*.8,tint*1.19]), kind, bone,
              out=outer,wrap=False)


def ease_span(start, stop, distance, corner=.17):
    """Constant angular rate through a fold, easing in and out at its edges.

    Smoothstep has a comparatively steep centre. On the inside of an elbow
    that can move adjacent cloth rings through one another during flexion.
    This ramp leaves a wide, linear middle and has a continuous derivative.
    """
    x = np.clip((distance-start)/(stop-start), .0, 1.)
    return (x - .5*corner + (.5/corner) * (
        np.maximum(corner-x, 0.)**2 - np.maximum(x+corner-1., 0.)**2
    )) / (1.-corner)


def wrist_blend(v, arm):
    """Glove (0) to forearm (1), evaluated in the *same* bind space on
    the palm, inner rib, turned cuff, cuff fastener and coat shell.
    """
    wrist = np.asarray(BONES[arm+2])
    direction = norm(BONES[arm+1] - wrist)
    axial = v[...,1]-wrist[1]
    # Tilt the central loops with the forearm, then rejoin its outside
    # rings at the exact transverse plane used by arm_weights.gd.
    height = axial + .42*((v-wrist) @ direction - axial) * smooth(.054,.009,np.abs(axial))
    return ease_span(-.055, .054, height)


def arm_weights(group, arm, phase):
    """Glove=0, forearm=1, upper arm=2, spine=3. Only two influences
    at a time, leaving the bake step free to add corrective bend bones.
    """
    bones, w = group[4:6]
    phase = np.clip(phase.reshape(-1), .0, 3.)
    lo = np.minimum(phase.astype(int), 2)
    chain = np.array([arm+2, arm+1, arm, 1], np.int32)
    bones[:,0] = chain[lo]
    bones[:,1] = chain[lo+1]
    bones[:,2:] = 0
    w[:,1] = phase-lo
    w[:,0] = 1.-w[:,1]
    w[:,2:] = 0.


def sleeve_phase(shell, cap_start, arm):
    """Measure the bending regions along the real arm and the cloth.

    A nearly upright ring at the outer shoulder and a much shorter ring in
    the armpit should not advance through the bend at the same row number.
    Integrate the length of each meridian separately. The two cut edges stay
    fixed even if detail levels use different ring counts.
    """
    shoulder, elbow, wrist = np.array(BONES[arm:arm+3])
    direction = norm(norm(shoulder-elbow)+norm(elbow-wrist))
    axial = shell[...,1]-elbow[1]
    y = axial + .56*((shell-elbow) @ direction - axial) * smooth(.117,.016,np.abs(axial))
    # Space for compression in the inside crease and for stretching across
    # the olecranon. Avoid abrupt changes of width between meridians.
    forward = smooth(.087, -.047, shell[...,2])
    inner = smooth(.251, .193, np.abs(shell[...,0]))
    bend = ease_span(-.117, .130, y)
    # Retain space for the shorter inside cut without shifting the pure
    # forearm and wrist handoff planes.
    bend += .032*inner*(1.-forward)*np.sin(math.pi*bend)
    phase = wrist_blend(shell,arm)+bend
    cap = shell[cap_start:]
    lengths = np.linalg.norm(np.diff(cap,axis=0),axis=-1)
    travelled = np.vstack([np.zeros(lengths.shape[1]),np.cumsum(lengths,axis=0)])
    fraction = travelled/np.maximum(travelled[-1], 1.e-6)
    # Ease slowly out of the biceps, faster near the shoulder pivot.
    # A constant rate would twist the low axilla around a long lever.
    root = ease_span(.0,1.,fraction,corner=.16)**1.5
    # A pure upper-arm ring separates the two flexion regions. The lower
    # edge of the raglan stays free, but its cut edge is attached to spine.
    phase[cap_start:] += root
    phase[-1] = 3.
    return phase


def attach_sleeve(m, start, arm, shell, phase):
    """Bind every welt, patch and line of stitching to the underlying cut.

    For each detail vertex project to a nearby *triangle*, not just the
    closest vertex. This lets the cloth carry a thin appliqué around the
    elbow without pulling its corners apart. The surface data is used only
    while authoring. The runtime mesh keeps two ordinary weights.
    """
    base = m.groups[start]
    arm_weights(base,arm,phase)
    layers = m.groups[start+1:]
    if not layers:
        return
    # Builder uses a regular ring grid with one seam across the wrap.
    idx = faces(*shell.shape[:2], True)
    points = shell.reshape(-1,3)[idx]
    values = phase.reshape(-1)[idx]
    centre = points.mean(axis=1)
    tree = cKDTree(centre)
    detail = np.concatenate([g[0] for g in layers])
    # Project onto nearby triangles. A clamped and normalised barycentric
    # coordinate handles outside points on the turned edge of the cuff.
    _, candidates = tree.query(detail, k=9)
    p = points[candidates]
    a = p[:,:,0]
    ab,ac,ap = p[:,:,1]-a,p[:,:,2]-a,detail[:,None,:]-a
    def dot(u, v):
        return np.einsum('...i,...i->...', u, v)
    bb,cc,bc = dot(ab,ab),dot(ac,ac),dot(ab,ac)
    bp,cp = dot(ab,ap),dot(ac,ap)
    den = np.maximum(bb*cc-bc*bc,1.e-21)
    u,v = (cc*bp-bc*cp)/den,(bb*cp-bc*bp)/den
    bary = np.maximum(xyz(1.-u-v,u,v),.0)
    bary /= bary.sum(axis=-1,keepdims=True)
    residual = np.einsum('...i,...ij->...j',bary,p)-detail[:,None,:]
    k = np.argmin(dot(residual,residual),axis=1)
    row = np.arange(len(detail))
    mapped = dot(bary[row,k],values[candidates[row,k]])
    # The cuff extends beyond the outside skin at its turned lip. Use
    # the physical wrist plane there, as on the inner sleeve and glove.
    cuff = detail[:,1] < .948
    mapped[cuff] = wrist_blend(detail[cuff],arm)
    i = 0
    for group in layers:
        count = len(group[0])
        arm_weights(group,arm,mapped[i:i+count])
        i += count
