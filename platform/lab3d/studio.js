/* light: an even, soft studio. Nothing in it casts a shadow and no side of a model is turned away from it.
   Three layers: a bright room all round (what metal and gloss reflect), ambient and sky/ground light on every surface, and a faint helper beside the viewer.
   The room and the helper turn with the viewer, so a device looks the way it does when it is turned in the hand: whichever side comes round is lit */
import { T } from './kit.js';
/* sky and ground light; the drawing library in use leaves this small class out */
class Sky extends Object.getPrototypeOf(T.AmbientLight) { constructor(sky, ground, i) { super(sky, i); this.isHemisphereLight = true; this.type = 'HemisphereLight'; this.groundColor = new T.Color(ground); this.position.set(0, 1, 0); this.updateMatrix(); } }
export function studio(renderer) {
  const scene = new T.Scene(), env = new T.Scene(), panel = (w, h, x, y, z, i) => { const m = new T.Mesh(new T.PlaneGeometry(w, h), new T.MeshBasicMaterial({ color: new T.Color(i, i, i), side: T.DoubleSide })); m.position.set(x, y, z); m.lookAt(0, 0, 0); env.add(m); };
  /* the room: no dark floor or corner, only a gentle fall from top to bottom and from the left to the right of the viewer, which is what gives a shape its form */
  const ball = new T.SphereGeometry(40, 48, 32), p = ball.attributes.position, c = new Float32Array(p.count * 3); for (let i = 0; i < p.count; i++) { const x = p.getX(i) / 40, y = p.getY(i) / 40, k = ROOM[0] + ROOM[1] * y - ROOM[2] * x; c.set([k, k, k], i * 3); }
  ball.setAttribute('color', new T.BufferAttribute(c, 3)); env.add(new T.Mesh(ball, new T.MeshBasicMaterial({ vertexColors: true, side: T.BackSide })));
  /* wide soft panels: bright shapes for metal and gloss to reflect, above and below alike */
  panel(22, 10, -8, 26, 9, 3.4); panel(22, 5, 9, 24, -14, 2.4); panel(6, 26, -25, 6, 13, 3.2); panel(3, 24, -14, 4, 27, 2.4); panel(4, 24, 28, 3, 4, 2.4); panel(26, 4, 0, 8, -29, 1.25); panel(22, 10, -7, -26, 8, 2.6); panel(18, 5, 9, -25, -10, 2);
  const g = new T.PMREMGenerator(renderer), rt = g.fromScene(env, .03, .1, 100, { size: 256 }); g.dispose(); env.traverse(o => { o.geometry?.dispose(); o.material?.dispose(); });
  scene.environment = rt.texture; scene.environmentIntensity = LIGHT.room;
  const lamps = to => { const aid = new T.DirectionalLight('#ffffff', LIGHT.aid); to.add(new T.AmbientLight('#ffffff', LIGHT.all), new Sky('#ffffff', '#d9dbde', LIGHT.sky), aid, aid.target); return aid; }, aid = lamps(scene), at = new T.Vector3();
  return { scene,
    /* an empty room with the very same light: surfaces are got ready in it, in exactly the form in which they are drawn later */
    twin() { const s = new T.Scene(); s.environment = scene.environment; s.environmentIntensity = scene.environmentIntensity; lamps(s); return s; }, dispose() { rt.dispose(); },
    /* called before every picture */
    face(cam) { const e = cam.matrixWorld.elements; scene.environmentRotation.y = Math.atan2(-e[2], e[0]); aid.target.position.set(0, 0, 0); aid.position.copy(at.set(-.55, .6, 1).applyQuaternion(cam.quaternion)); } };
}
const ROOM = [.42, .07, .1], LIGHT = { room: .85, all: .72, sky: .4, aid: .95 };
