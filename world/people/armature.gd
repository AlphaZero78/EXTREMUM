extends RefCounted
## The 16 control joints are stable. Helpers form a short arc about each
## *same* anatomical pivot. The forearm also has a proximal and middle frame
## to let the sleeve rotate progressively about the radius and ulna.
const BASE=16
const PER_SIDE=11
const COUNT=BASE+2*PER_SIDE
const SEGMENTS=4
const PARENTS=[1,10,11,1,13,14]
const JOINTS=[10,11,12,13,14,15]
const NAMES=["Deltoid","Cubital","Carpal"]
static var body_skin:Skin

static func attach(actor:Skeleton3D,skin:Skin)->Skin:
	var points:PackedVector3Array=skin.get_meta("joint_origins")
	assert(actor.get_bone_count()==BASE and points.size()==BASE)
	var build=not is_instance_valid(body_skin)
	if build:body_skin=skin.duplicate()
	for side in 2:
		var root=10+3*side
		var suffix="L" if not side else "R"
		for k in PER_SIDE:
			var joint=k/3 if k<9 else 1
			var target=root+joint
			var id=actor.get_bone_count()
			var label=NAMES[joint]+str(k%3+1) if k<9 else ("Proximal" if k==9 else "Radius")
			actor.add_bone(label+suffix)
			actor.set_bone_parent(id,actor.get_bone_parent(target))
			actor.set_bone_rest(id,actor.get_bone_rest(target))
			if build:body_skin.add_bind(id,Transform3D(Basis.IDENTITY,-points[target]))
	assert(actor.get_bone_count()==COUNT and body_skin.get_bind_count()==COUNT)
	return body_skin

static func frames(actor:Skeleton3D,root:int,upper:Quaternion,hinge:Quaternion,fore:Quaternion,palm:Quaternion)->void:
	var offset=BASE if root==10 else BASE+PER_SIDE
	var neutral=actor.get_bone_rest(root).origin
	var slide=actor.get_bone_pose_position(root)
	for idx in 3:
		var at=(idx+1)*.25
		actor.set_bone_pose_position(offset+idx,neutral.lerp(slide,at))
		actor.set_bone_pose_rotation(offset+idx,Quaternion.IDENTITY.slerp(upper,at))
		actor.set_bone_pose_rotation(offset+3+idx,Quaternion.IDENTITY.slerp(hinge,at))
		actor.set_bone_pose_rotation(offset+6+idx,Quaternion.IDENTITY.slerp(palm,at))
	actor.set_bone_pose_rotation(offset+9,hinge)
	actor.set_bone_pose_rotation(offset+10,hinge.slerp(fore,.5))
