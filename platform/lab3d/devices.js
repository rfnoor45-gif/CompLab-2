/* the first stage's devices. Every part, name, text and page comes from the stage's three textbooks:
   a = «تجميع الحاسوب», b = «المبادئ الأساسية للحاسوب», c = «مبادئ الاتصالات والشبكات» */
export const BOOKS = { a: 's1-assembly', b: 's1-basics', c: 's1-comms' };
const P = (bg, acc, ink) => ({ bg: bg.split(' '), acc, ink });
const bronze = P('#3B2A24 #B26E49 #2B2120 #171313 #EFAE80 #E08F58', '#E9A777', '#22140D'), green = P('#143029 #47806A #0E231E #07130F #A3CDB8 #BFCBC4', '#B4DCC8', '#0D211B'), steel = P('#25272B #666E7A #17181B #0C0D0F #A9B9CF #93A6C2', '#C3CEDC', '#17191D'), ice = P('#2C3742 #6F8396 #222C36 #141B22 #C6D6E4 #6CA6DA', '#CFE0F0', '#17222D'), amber = P('#242220 #645443 #161514 #0B0A0A #DFA766 #E3983F', '#EBB06C', '#21170B'), blue = P('#1C2742 #4F6A9A #151E34 #0B101D #BACDF2 #7FA2EA', '#BCD0F6', '#101A30'), red = P('#33201F #8A4A46 #251616 #140C0D #F2B0A2 #E2695C', '#F2B3A6', '#2A1010'), cyan = P('#17333C #4C8595 #112A33 #08171D #D2F0F6 #74DDEF', '#A9E6F1', '#0D262E');
const board = () => import('./d-board.js'), drives = () => import('./d-drives.js'), cards = () => import('./d-cards.js'), pcs = () => import('./d-case.js'), net = () => import('./d-net.js'), desk = () => import('./d-desk.js');
/* a, e: starting direction of the camera in degrees. The size of every part is known in advance (sizes.js), so the view is framed before anything is built. first: the parts to build first */
export const DEVICES = [
  { id: 'pc', first: ['cover', 'front', 'body'], word: 'Computer', name: 'وحدة النظام', short: 'وحدة النظام', tag: 'System Unit', pal: bronze, a: -48, e: 16, get: async () => (await pcs()).PC },
  { id: 'mb', word: 'Motherboard', name: 'اللوحة الأم', short: 'اللوحة الأم', tag: 'Motherboard', pal: green, a: -24, e: 46, get: async () => (await board()).MB },
  { id: 'cpu', word: 'CPU', name: 'المعالج وتبريده', short: 'المعالج', tag: 'Processor', pal: bronze, a: 32, e: 26, get: async () => (await board()).CPU },
  { id: 'ram', word: 'RAM', name: 'الذاكرة العشوائية', short: 'الذاكرة', tag: 'Memory', pal: steel, a: 24, e: 22, get: async () => (await board()).RAM },
  { id: 'hdd', word: 'Hard Disk', name: 'القرص الصلب', short: 'القرص الصلب', tag: 'Hard Disk', pal: ice, a: -28, e: 44, get: async () => (await drives()).HDD },
  { id: 'cd', word: 'CD-ROM', name: 'مشغل الأقراص المدمجة', short: 'مشغل المدمجة', tag: 'CD-ROM Drive', pal: cyan, a: 26, e: 32, get: async () => (await drives()).CD },
  { id: 'fdd', word: 'Floppy', name: 'مشغل الأقراص المرنة', short: 'مشغل المرنة', tag: 'Floppy Disk Drive', pal: steel, a: 26, e: 38, get: async () => (await drives()).FDD },
  { id: 'floppy', word: 'Diskette', name: 'القرص المرن', short: 'القرص المرن', tag: 'Floppy Disk', pal: blue, a: 22, e: 44, get: async () => (await drives()).FLOPPY },
  { id: 'psu', word: 'Power', name: 'مجهز القدرة', short: 'مجهز القدرة', tag: 'Power Supply', pal: amber, a: 146, e: 24, get: async () => (await drives()).PSU },
  { id: 'gpu', word: 'Video', name: 'بطاقة العرض', short: 'بطاقة العرض', tag: 'Video Card', pal: blue, a: -26, e: 16, get: async () => (await cards()).GPU },
  { id: 'sound', word: 'Sound', name: 'بطاقة الصوت', short: 'بطاقة الصوت', tag: 'Sound Card', pal: red, a: -26, e: 16, get: async () => (await cards()).SOUND },
  { id: 'nic', word: 'Network', name: 'بطاقة الشبكة', short: 'بطاقة الشبكة', tag: 'Network Interface Card', pal: green, a: -32, e: 16, get: async () => (await cards()).NIC },
  { id: 'modem', word: 'Modem', name: 'بطاقة المودم', short: 'بطاقة المودم', tag: 'Modem Card', pal: green, a: -26, e: 16, get: async () => (await cards()).MODEM },
  { id: 'laptop', word: 'Laptop', name: 'الحاسوب الدفتري', short: 'الدفتري', tag: 'Laptop', pal: ice, a: 22, e: 30, get: async () => (await desk()).LAPTOP },
  { id: 'desk', word: 'Devices', name: 'الحاسوب وملحقاته', short: 'الملحقات', tag: 'Input and Output Devices', pal: bronze, a: 6, e: 20, get: async () => (await desk()).DESK },
  { id: 'net', word: 'Devices', name: 'أجهزة الشبكات', short: 'أجهزة الشبكات', tag: 'Network Devices', pal: blue, a: 14, e: 26, get: async () => (await net()).NET },
  { id: 'hub', word: 'Hub', name: 'المجمع', short: 'المجمع', tag: 'Hub', pal: steel, a: 152, e: 28, get: async () => (await net()).HUB },
  { id: 'twisted', word: 'Twisted', name: 'القابلو المجدول', short: 'المجدول', tag: 'Twisted Pair', pal: cyan, a: 26, e: 22, get: async () => (await net()).TP },
  { id: 'coax', word: 'Coaxial', name: 'القابلو المحوري', short: 'المحوري', tag: 'Coaxial Cable', pal: bronze, a: 26, e: 22, get: async () => (await net()).COAX },
  { id: 'fiber', word: 'Fiber', name: 'الليف الضوئي', short: 'الليف الضوئي', tag: 'Optical Fiber', pal: amber, a: 26, e: 22, get: async () => (await net()).FIBER }
];
export const device = id => DEVICES.find(d => d.id === id);
