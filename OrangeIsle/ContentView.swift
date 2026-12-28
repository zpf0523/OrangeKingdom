import SwiftUI
import SpriteKit
import UIKit

// 《暖橙王国》横屏开放世界动作游戏
// 作者：赵鹏飞（暖橙色的飞）
// 左摇杆移动 · 右按键攻击/闪避/技能 · 大世界探索 · 建造家园部落王国
// 部落战争 · 军队养成 · 科技发展 · 剧情任务 · 地牢闯关

struct SaveData: Codable {
    var coins = 300, gems = 15, wood = 20, stone = 10, food = 20
    var xp = 0, kills = 0, gathered = 0, dungeonBest = 0
    var homeLv = 1, techLv = 0, armyLv = 1, soldiers = 0
    var buildings: [String] = []
    var quest = 0, tribeWins = 0
    var goldenTree = false
    var lastSeen: Double = 0
    var fragments: [String: Int] = [:]
    var unlockedChars: [String] = ["farmer"]
    var currentChar = "farmer"
    var trialUntil: [String: Double] = [:]
    var activityClaimed: [Int] = []
    var charStage: [String: Int] = [:]
    var cells = 0
    var wanted = 0
    var weapon = "木剑"
    var mutations: [String] = []
    var nickname = ""
    var avatar = "🍊"
    var signature = "种出一个王国！"
    var title = "拓荒者"
    var tutorialDone = false
    var lastLoginDay = ""
    var loginStreak = 0
    var seasonPoints = 0
    var seasonPremium = false
    var seasonClaimedFree: [Int] = []
    var seasonClaimedPremium: [Int] = []
    enum CodingKeys: String, CodingKey {
        case coins,gems,wood,stone,food,xp,kills,gathered,dungeonBest,homeLv,techLv,armyLv,
             soldiers,buildings,quest,tribeWins,goldenTree,lastSeen,fragments,unlockedChars,currentChar,trialUntil,activityClaimed,charStage,cells,wanted,weapon,mutations,nickname,avatar,signature,title,tutorialDone,lastLoginDay,loginStreak,seasonPoints,seasonPremium,seasonClaimedFree,seasonClaimedPremium
    }
    init() {}
    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        func i(_ k: CodingKeys, _ def: Int) -> Int { ((try? c.decodeIfPresent(Int.self, forKey: k)) ?? nil) ?? def }
        coins = i(.coins, 300); gems = i(.gems, 15); wood = i(.wood, 20)
        stone = i(.stone, 10); food = i(.food, 20); xp = i(.xp, 0)
        kills = i(.kills, 0); gathered = i(.gathered, 0); dungeonBest = i(.dungeonBest, 0)
        homeLv = i(.homeLv, 1); techLv = i(.techLv, 0); armyLv = i(.armyLv, 1)
        soldiers = i(.soldiers, 0)
        buildings = ((try? c.decodeIfPresent([String].self, forKey: .buildings)) ?? nil) ?? []
        quest = i(.quest, 0); tribeWins = i(.tribeWins, 0)
        goldenTree = ((try? c.decodeIfPresent(Bool.self, forKey: .goldenTree)) ?? nil) ?? false
        lastSeen = ((try? c.decodeIfPresent(Double.self, forKey: .lastSeen)) ?? nil) ?? 0
        fragments = ((try? c.decodeIfPresent([String: Int].self, forKey: .fragments)) ?? nil) ?? [:]
        unlockedChars = ((try? c.decodeIfPresent([String].self, forKey: .unlockedChars)) ?? nil) ?? ["farmer"]
        currentChar = ((try? c.decodeIfPresent(String.self, forKey: .currentChar)) ?? nil) ?? "farmer"
        trialUntil = ((try? c.decodeIfPresent([String: Double].self, forKey: .trialUntil)) ?? nil) ?? [:]
        activityClaimed = ((try? c.decodeIfPresent([Int].self, forKey: .activityClaimed)) ?? nil) ?? []
        charStage = ((try? c.decodeIfPresent([String: Int].self, forKey: .charStage)) ?? nil) ?? [:]
        cells = ((try? c.decodeIfPresent(Int.self, forKey: .cells)) ?? nil) ?? 0
        wanted = ((try? c.decodeIfPresent(Int.self, forKey: .wanted)) ?? nil) ?? 0
        weapon = ((try? c.decodeIfPresent(String.self, forKey: .weapon)) ?? nil) ?? "木剑"
        mutations = ((try? c.decodeIfPresent([String].self, forKey: .mutations)) ?? nil) ?? []
        nickname = ((try? c.decodeIfPresent(String.self, forKey: .nickname)) ?? nil) ?? ""
        avatar = ((try? c.decodeIfPresent(String.self, forKey: .avatar)) ?? nil) ?? "🍊"
        signature = ((try? c.decodeIfPresent(String.self, forKey: .signature)) ?? nil) ?? "种出一个王国！"
        title = ((try? c.decodeIfPresent(String.self, forKey: .title)) ?? nil) ?? "拓荒者"
        tutorialDone = ((try? c.decodeIfPresent(Bool.self, forKey: .tutorialDone)) ?? nil) ?? false
        lastLoginDay = ((try? c.decodeIfPresent(String.self, forKey: .lastLoginDay)) ?? nil) ?? ""
        loginStreak = ((try? c.decodeIfPresent(Int.self, forKey: .loginStreak)) ?? nil) ?? 0
        seasonPoints = ((try? c.decodeIfPresent(Int.self, forKey: .seasonPoints)) ?? nil) ?? 0
        seasonPremium = ((try? c.decodeIfPresent(Bool.self, forKey: .seasonPremium)) ?? nil) ?? false
        seasonClaimedFree = ((try? c.decodeIfPresent([Int].self, forKey: .seasonClaimedFree)) ?? nil) ?? []
        seasonClaimedPremium = ((try? c.decodeIfPresent([Int].self, forKey: .seasonClaimedPremium)) ?? nil) ?? []
    }
}

final class GameStore: ObservableObject {
    @Published var user = ""
    @Published var data = SaveData()
    @Published var toast = ""
    @Published var hp = 100
    @Published var maxHp = 100
    @Published var mode = "world"   // world / dungeon
    @Published var dungeonRoom = 0

    init() {
        user = UserDefaults.standard.string(forKey: "oi_user") ?? ""
        load()
    }
    var level: Int { data.xp / 100 + 1 }
    var power: Int {
        level * 100 + data.soldiers * (20 + data.armyLv * 15) + data.homeLv * 150
            + data.techLv * 200 + data.buildings.count * 80 + data.tribeWins * 300
    }
    var rankTitle: String {
        switch power {
        case ..<600: return "青铜"
        case ..<1200: return "白银"
        case ..<2200: return "黄金"
        case ..<3600: return "铂金"
        case ..<5500: return "钻石"
        case ..<8000: return "星耀"
        default: return "最强王者"
        }
    }
    var kingdomTitle: String {
        switch data.homeLv {
        case 1: return "🏕️ 营地"
        case 2: return "🏠 家园"
        case 3: return "🏘️ 村落"
        case 4: return "🛖 部落"
        case 5: return "🏰 城邦"
        default: return "👑 暖橙王国"
        }
    }
    func load() {
        if let d = UserDefaults.standard.data(forKey: "ok_save_\(user)"),
           let s = try? JSONDecoder().decode(SaveData.self, from: d) { data = s }
        maxHp = 100 + level * 10
        hp = maxHp
    }
    func save() {
        data.lastSeen = Date().timeIntervalSince1970
        if let d = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(d, forKey: "ok_save_\(user)")
        }
    }
    func login(name: String, password: String, register: Bool) -> String {
        let key = "oi_pw_\(name)"
        if register {
            if UserDefaults.standard.string(forKey: key) != nil { return "这个账号已存在，直接登录吧" }
            UserDefaults.standard.set(password, forKey: key)
        } else {
            guard UserDefaults.standard.string(forKey: key) == password else { return "账号或密码不对" }
        }
        user = name
        UserDefaults.standard.set(name, forKey: "oi_user")
        data = SaveData(); load(); save()
        return ""
    }
    func logout() {
        save(); user = ""
        UserDefaults.standard.removeObject(forKey: "oi_user")
    }
    func earn(_ n: Int) { data.coins += data.goldenTree ? n * 3 / 2 : n }
    var currentCharDef: CharDef { charDefs.first { $0.id == data.currentChar } ?? charDefs[0] }
    func stageOf(_ id: String) -> Int { min(max(data.charStage[id] ?? 1, 1), 5) }
    func stageMul(_ id: String) -> Double { [1.0, 1.0, 1.12, 1.25, 1.4, 1.6][stageOf(id)] }
    func ownsChar(_ id: String) -> Bool {
        data.unlockedChars.contains(id) || (data.trialUntil[id] ?? 0) > Date().timeIntervalSince1970
    }
    func dropFragment(_ id: String, chance: Int) {
        if Int.random(in: 1...100) <= chance {
            data.fragments[id, default: 0] += 1
            if let def = charDefs.first(where: { $0.id == id }) {
                toast = "🧩 获得【\(def.name)】碎片 \(data.fragments[id] ?? 0)/\(def.fragNeed)"
            }
        }
    }
}

// 剧情任务链
struct QuestDef { var title: String; var desc: String; var reward: Int }
let questDefs: [QuestDef] = [
    QuestDef(title: "序章 · 醒来", desc: "击败 3 只野怪，活下去", reward: 150),
    QuestDef(title: "第一章 · 扎根", desc: "采集 10 份资源，建起营地", reward: 200),
    QuestDef(title: "第二章 · 第一面旗帜", desc: "建造 2 座建筑", reward: 300),
    QuestDef(title: "第三章 · 招兵买马", desc: "招募 3 名士兵", reward: 400),
    QuestDef(title: "第四章 · 黑石部落的挑衅", desc: "攻打任意部落并获胜 1 次", reward: 600),
    QuestDef(title: "第五章 · 地牢的低语", desc: "地牢闯关到达第 3 间房", reward: 800),
    QuestDef(title: "第六章 · 科技之火", desc: "研究 2 项科技", reward: 1000),
    QuestDef(title: "第七章 · 王国崛起", desc: "家园升到 4 级（部落）", reward: 1500),
    QuestDef(title: "第八章 · 三部落联盟", desc: "部落战获胜 3 次", reward: 2500),
    QuestDef(title: "终章 · 暖橙王国", desc: "家园升到 6 级，加冕为王", reward: 6000),
]

// MARK: - 游戏场景（大世界 / 地牢）
final class GameScene: SKScene {
    weak var store: GameStore?
    var player: SKSpriteNode!
    var cam = SKCameraNode()
    var moveVec = CGVector.zero
    var facing: CGFloat = 1
    var enemies: [SKSpriteNode] = []
    var enemyHp: [ObjectIdentifier: Int] = [:]
    var resources: [SKSpriteNode] = []
    var soldiers: [SKSpriteNode] = []
    var tribeBases: [SKSpriteNode] = []
    var lastTime: TimeInterval = 0
    var attackCooldown: TimeInterval = 0
    var hurtCooldown: TimeInterval = 0
    var dungeonEnemiesLeft = 0
    let worldSize: CGFloat = 2400

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.35, green: 0.62, blue: 0.38, alpha: 1)
        camera = cam
        addChild(cam)
        buildWorld()
        spawnPlayer()
        refreshSoldiers()
    }

    func label(_ text: String, size: CGFloat) -> SKLabelNode {
        let l = SKLabelNode(text: text)
        l.fontSize = size
        l.verticalAlignmentMode = .center
        l.horizontalAlignmentMode = .center
        return l
    }
    func sprite(_ emoji: String, size: CGFloat, at pos: CGPoint, name: String) -> SKSpriteNode {
        let n = SKSpriteNode(color: .clear, size: CGSize(width: size, height: size))
        n.position = pos
        n.name = name
        n.addChild(label(emoji, size: size * 0.85))
        addChild(n)
        return n
    }

    func buildWorld() {
        // 地面装饰
        for _ in 0..<160 {
            let x = CGFloat.random(in: -worldSize/2...worldSize/2)
            let y = CGFloat.random(in: -worldSize/2...worldSize/2)
            let deco = ["🌿", "🌼", "🍄", "🌾"].randomElement() ?? "🌿"
            let n = label(deco, size: 26)
            n.position = CGPoint(x: x, y: y); n.zPosition = -5
            addChild(n)
        }
        // 可采集资源
        for _ in 0..<46 {
            let x = CGFloat.random(in: -worldSize/2+80...worldSize/2-80)
            let y = CGFloat.random(in: -worldSize/2+80...worldSize/2-80)
            if abs(x) < 220 && abs(y) < 220 { continue }
            let kind = ["tree", "rock", "orange"].randomElement() ?? "tree"
            let emoji = kind == "tree" ? "🌲" : kind == "rock" ? "🪨" : "🍊"
            resources.append(sprite(emoji, size: 64, at: CGPoint(x: x, y: y), name: "res_\(kind)"))
        }
        // 玩家家园（中心）
        _ = sprite("🏕️", size: 110, at: CGPoint(x: 0, y: 60), name: "home")
        let homeLabel = label("你的营地", size: 24)
        homeLabel.position = CGPoint(x: 0, y: 140); homeLabel.fontColor = .white
        addChild(homeLabel)
        // 三个敌对部落
        let tribes: [(String, String, CGPoint)] = [
            ("黑石部落", "🛖", CGPoint(x: -850, y: 750)),
            ("毒雾部落", "⛺", CGPoint(x: 880, y: 680)),
            ("血狼部落", "🏯", CGPoint(x: 60, y: -920)),
        ]
        for t in tribes {
            let base = sprite(t.1, size: 130, at: t.2, name: "tribe_\(t.0)")
            tribeBases.append(base)
            let l = label("⚔️ \(t.0)", size: 26)
            l.position = CGPoint(x: t.2.x, y: t.2.y + 95); l.fontColor = .red
            addChild(l)
            for i in 0..<4 {
                spawnEnemy(at: CGPoint(x: t.2.x + CGFloat(i * 70 - 105), y: t.2.y - 130),
                           emoji: "👺", hp: 60, name: "tribeGuard")
            }
        }
        // 野怪
        for _ in 0..<16 {
            let x = CGFloat.random(in: -worldSize/2+100...worldSize/2-100)
            let y = CGFloat.random(in: -worldSize/2+100...worldSize/2-100)
            if abs(x) < 320 && abs(y) < 320 { continue }
            spawnEnemy(at: CGPoint(x: x, y: y), emoji: ["🐺", "🦂", "👹"].randomElement() ?? "🐺",
                       hp: 40, name: "wild")
        }
        // 武器拾取点（换武器）
        let weapons = [("🗡️", "铁剑", CGPoint(x: 420, y: 300)),
                       ("🔫", "橙光炮", CGPoint(x: -520, y: 420)),
                       ("🪄", "星尘法杖", CGPoint(x: 640, y: -520)),
                       ("🐉", "龙息枪", CGPoint(x: -380, y: -880))]
        for w in weapons {
            _ = sprite(w.0, size: 62, at: w.2, name: "weapon_\(w.1)")
            let wl = label(w.1, size: 22)
            wl.position = CGPoint(x: w.2.x, y: w.2.y + 55); wl.fontColor = .yellow
            addChild(wl)
        }
        // 坐骑点
        _ = sprite("🐎", size: 76, at: CGPoint(x: 260, y: -160), name: "mount")
        let ml = label("坐骑（走近上马）", size: 22)
        ml.position = CGPoint(x: 260, y: -90); ml.fontColor = .white
        addChild(ml)
        // 地牢入口
        _ = sprite("🌀", size: 100, at: CGPoint(x: -700, y: -650), name: "dungeon")
        let dl = label("地牢入口（走近自动进入）", size: 24)
        dl.position = CGPoint(x: -700, y: -560); dl.fontColor = .cyan
        addChild(dl)
    }

    func spawnPlayer() {
        player = sprite(store?.currentCharDef.emoji ?? "🧑‍🌾", size: 72, at: CGPoint(x: 0, y: -80), name: "player")
        player.zPosition = 10
    }
    func refreshSoldiers() {
        guard let store = store else { return }
        for s in soldiers { s.removeFromParent() }
        soldiers = []
        for i in 0..<min(store.data.soldiers, 8) {
            let s = sprite("🛡️", size: 52, at: player.position, name: "soldier")
            s.zPosition = 9
            soldiers.append(s)
            _ = i
        }
    }
    func spawnEnemy(at pos: CGPoint, emoji: String, hp: Int, name: String) {
        let e = sprite(emoji, size: 62, at: pos, name: name)
        e.zPosition = 8
        enemies.append(e)
        enemyHp[ObjectIdentifier(e)] = hp
    }

    func attack() {
        guard let store = store, attackCooldown <= 0 else { return }
        attackCooldown = 0.35
        // 挥砍特效
        let slash = label("💥", size: 70)
        slash.position = CGPoint(x: player.position.x + facing * 70, y: player.position.y)
        slash.zPosition = 20
        addChild(slash)
        slash.run(SKAction.sequence([SKAction.fadeOut(withDuration: 0.18), SKAction.removeFromParent()]))
        let dmg = Int(Double(18 + store.level * 4 + store.data.techLv * 6) * store.currentCharDef.atkMul * store.stageMul(store.data.currentChar) * weaponMul(store.data.weapon))
        var hitAny = false
        for e in enemies {
            if distance(e.position, player.position) < 130 {
                hitAny = true
                damageEnemy(e, dmg)
            }
        }
        // 采集
        for r in resources where distance(r.position, player.position) < 110 {
            hitAny = true
            gather(r)
            break
        }
        // 攻打部落建筑
        for b in tribeBases where distance(b.position, player.position) < 150 {
            hitAny = true
            damageTribe(b, dmg)
        }
        if !hitAny { store.toast = "挥空了，靠近敌人/资源再攻击" }
    }
    func dash() {
        invincibleUntil = nowTime + 0.45
        store?.toast = "💨 翻滚闪避（无敌帧）"
        let dx = moveVec.dx == 0 && moveVec.dy == 0 ? facing : moveVec.dx
        let dy = moveVec.dy
        let len = max(sqrt(dx*dx + dy*dy), 0.01)
        player.position.x += dx / len * 180
        player.position.y += dy / len * 180
        clampPlayer()
        let ghost = label("💨", size: 50)
        ghost.position = player.position; ghost.zPosition = 15
        addChild(ghost)
        ghost.run(SKAction.sequence([SKAction.fadeOut(withDuration: 0.3), SKAction.removeFromParent()]))
    }
    func skill() {
        guard let store = store, store.data.gems >= 1 else {
            store?.toast = "技能需要 1 钻石"; return
        }
        store.data.gems -= 1
        let ring = label(skillEmoji(store.data.currentChar), size: 130)
        ring.position = player.position; ring.zPosition = 20
        addChild(ring)
        ring.run(SKAction.sequence([
            SKAction.scale(to: 1.6 + CGFloat(store.stageOf(store.data.currentChar)) * 0.35, duration: 0.35),
            SKAction.fadeOut(withDuration: 0.2),
            SKAction.removeFromParent()
        ]))
        let isKing = store.data.currentChar == "king"
        let dmg = Int(Double(45 + store.level * 8) * store.currentCharDef.atkMul * store.stageMul(store.data.currentChar) * (isKing ? 1.6 : 1.0))
        var hitCount = 0
        for e in enemies where distance(e.position, player.position) < 300 {
            if isKing && (e.position.x - player.position.x) * facing < 0 { continue }
            hitCount += 1
            damageEnemy(e, dmg)
        }
        if isKing && hitCount == 0 {
            store.toast = "👑 万橙归宗打空了！注意面朝方向"
            attackCooldown = 1.2
        }
        store.toast = "\(store.currentCharDef.emoji) \(store.currentCharDef.skill)！"
        if store.data.currentChar == "knight" { store.hp = min(store.maxHp, store.hp + 25) }
        if store.data.currentChar == "healer" { store.hp = min(store.maxHp, store.hp + 20) }
        if store.data.currentChar == "paladin" { store.hp = min(store.maxHp, store.hp + 20) }
        if store.data.currentChar == "phoenix" { store.hp = min(store.maxHp, store.hp + 35) }
        if store.data.currentChar == "cat" { store.hp = min(store.maxHp, store.hp + 10) }
        if store.data.currentChar == "king" { attackCooldown = max(attackCooldown, 0.9) }
        store.save()
    }
    func skillEmoji(_ id: String) -> String {
        switch id {
        case "archer": return "🏹✨"
        case "miner": return "💥🪨"
        case "mage": return "☄️✨"
        case "knight": return "🛡️💨"
        case "ninja": return "🥷🌀"
        case "dragon": return "🔥🐉"
        case "king": return "👑🍊✨"
        case "cat": return "🐱💢"
        case "fisher": return "🌊🎣"
        case "blacksmith": return "🔨💥"
        case "healer": return "☀️✨"
        case "pirate": return "💣💥"
        case "witch": return "🟣🌫️"
        case "berserker": return "🪓🩸"
        case "ranger": return "🍃🏹"
        case "paladin": return "⚔️☀️"
        case "frostqueen": return "❄️🌨️"
        case "phoenix": return "🔥🦅"
        default: return "🍊✨"
        }
    }
    var projectiles: [(SKSpriteNode, CGVector)] = []
    var enemySkillCooldown: TimeInterval = 3
    var invincibleUntil: TimeInterval = 0
    var nowTime: TimeInterval = 0
    var mounted = false
    func weaponMul(_ w: String) -> Double {
        switch w {
        case "铁剑": return 1.2
        case "橙光炮": return 1.45
        case "星尘法杖": return 1.6
        case "龙息枪": return 1.85
        default: return 1.0
        }
    }
    func enemyShoot(from e: SKSpriteNode) {
        let orb = sprite("🟣", size: 34, at: e.position, name: "orb")
        orb.zPosition = 18
        let dx = player.position.x - e.position.x
        let dy = player.position.y - e.position.y
        let len = max(sqrt(dx*dx + dy*dy), 1)
        projectiles.append((orb, CGVector(dx: dx/len * 260, dy: dy/len * 260)))
    }
    func gather(_ r: SKSpriteNode) {
        guard let store = store else { return }
        let kind = r.name ?? ""
        if kind.contains("tree") { store.data.wood += 3; store.toast = "🪵 木材 +3" }
        else if kind.contains("rock") { store.data.stone += 3; store.toast = "🪨 石料 +3" }
        else { store.data.food += 3; store.earn(15); store.toast = "🍊 食物 +3，金币 +15" }
        store.data.gathered += 1
        store.dropFragment("miner", chance: 25)
        store.data.xp += 3
        resources.removeAll { $0 === r }
        r.removeFromParent()
        // 资源再生到别处
        let x = CGFloat.random(in: -worldSize/2+80...worldSize/2-80)
        let y = CGFloat.random(in: -worldSize/2+80...worldSize/2-80)
        resources.append(sprite(kind.contains("tree") ? "🌲" : kind.contains("rock") ? "🪨" : "🍊",
                                size: 64, at: CGPoint(x: x, y: y), name: kind))
        store.save()
    }
    func damageEnemy(_ e: SKSpriteNode, _ dmg: Int) {
        guard let store = store else { return }
        let id = ObjectIdentifier(e)
        let hp = (enemyHp[id] ?? 40) - dmg
        enemyHp[id] = hp
        e.run(SKAction.sequence([
            SKAction.moveBy(x: facing * 26, y: 0, duration: 0.08),
            SKAction.colorize(with: .red, colorBlendFactor: 0.6, duration: 0.08),
            SKAction.colorize(withColorBlendFactor: 0, duration: 0.12)
        ]))
        if hp <= 0 {
            enemies.removeAll { $0 === e }
            e.removeFromParent()
            store.data.kills += 1
            store.data.seasonPoints += 10
            store.data.xp += 15
            let loot = Int.random(in: 20...60)
            store.earn(loot)
            store.toast = "击败敌人！金币 +\(loot)，经验 +15"
            store.dropFragment("archer", chance: 35)
            if store.mode == "dungeon" {
                dungeonEnemiesLeft -= 1
                if dungeonEnemiesLeft <= 0 { nextDungeonRoom() }
            } else if e.name == "wild" {
                // 野怪刷新
                let x = CGFloat.random(in: -worldSize/2+100...worldSize/2-100)
                let y = CGFloat.random(in: -worldSize/2+100...worldSize/2-100)
                spawnEnemy(at: CGPoint(x: x, y: y), emoji: "🐺", hp: 40 + store.level * 5, name: "wild")
            }
            store.save()
        }
    }
    func damageTribe(_ b: SKSpriteNode, _ dmg: Int) {
        guard let store = store else { return }
        let id = ObjectIdentifier(b)
        let hp = (enemyHp[id] ?? 600) - dmg - store.data.soldiers * 8
        enemyHp[id] = hp
        store.data.wanted = min(5, store.data.wanted + 1)
        store.toast = "攻打部落！通缉星级 \(String(repeating: "★", count: store.data.wanted)) 剩余耐久 \(max(hp, 0))"
        if hp <= 0 {
            tribeBases.removeAll { $0 === b }
            b.removeFromParent()
            store.data.tribeWins += 1
            store.data.xp += 120
            store.earn(800)
            store.data.gems += 10
            store.toast = "🎉 攻陷部落！金币 +800，钻石 +10"
            for _ in 0..<8 { store.dropFragment("knight", chance: 100) }
            store.save()
        }
    }
    func enterDungeon() {
        guard let store = store else { return }
        store.mode = "dungeon"
        store.dungeonRoom = 1
        backgroundColor = SKColor(red: 0.16, green: 0.12, blue: 0.28, alpha: 1)
        player.position = CGPoint(x: 0, y: -500)
        store.toast = "🌀 进入地牢第 1 间房！清空敌人前进"
        spawnDungeonRoom()
    }
    func spawnDungeonRoom() {
        guard let store = store else { return }
        let count = 3 + store.dungeonRoom
        dungeonEnemiesLeft = count
        for i in 0..<count {
            let x = CGFloat(i - count/2) * 130
            spawnEnemy(at: CGPoint(x: x, y: 260), emoji: ["👹", "🦇", "💀", "🕷️"].randomElement() ?? "👹",
                       hp: 45 + store.dungeonRoom * 18, name: "dungeon")
        }
    }
    func nextDungeonRoom() {
        guard let store = store else { return }
        store.data.dungeonBest = max(store.data.dungeonBest, store.dungeonRoom)
        let reward = store.dungeonRoom * 120
        store.earn(reward)
        store.dungeonRoom += 1
        store.toast = "🎁 清空房间！金币 +\(reward)，进入第 \(store.dungeonRoom) 间房"
        for _ in 0..<3 { store.dropFragment("mage", chance: 100) }
        store.data.cells += 5 + store.dungeonRoom * 2
        store.data.seasonPoints += 30
        player.position = CGPoint(x: 0, y: -500)
        spawnDungeonRoom()
        store.save()
    }
    func exitDungeon() {
        guard let store = store else { return }
        store.mode = "world"
        backgroundColor = SKColor(red: 0.35, green: 0.62, blue: 0.38, alpha: 1)
        for e in enemies where e.name == "dungeon" { e.removeFromParent() }
        enemies.removeAll { $0.name == "dungeon" }
        player.position = CGPoint(x: -700, y: -480)
        store.toast = "已离开地牢，回到大世界"
    }
    func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        sqrt((a.x-b.x)*(a.x-b.x) + (a.y-b.y)*(a.y-b.y))
    }
    func clampPlayer() {
        let limit = worldSize/2 - 40
        player.position.x = min(max(player.position.x, -limit), limit)
        player.position.y = min(max(player.position.y, -limit), limit)
    }

    override func update(_ currentTime: TimeInterval) {
        let dt = lastTime == 0 ? 0.016 : min(currentTime - lastTime, 0.05)
        lastTime = currentTime
        nowTime = currentTime
        attackCooldown -= dt
        hurtCooldown -= dt
        guard let store = store, player != nil else { return }
        // 移动
        let speed: CGFloat = 330 * CGFloat(store.currentCharDef.speedMul) * CGFloat(1.0 + Double(store.stageOf(store.data.currentChar) - 1) * 0.03) * (mounted ? 1.7 : 1.0)
        player.position.x += moveVec.dx * speed * CGFloat(dt)
        player.position.y += moveVec.dy * speed * CGFloat(dt)
        if moveVec.dx != 0 { facing = moveVec.dx > 0 ? 1 : -1 }
        clampPlayer()
        cam.position = player.position
        // 士兵跟随并自动攻击附近敌人
        for (i, s) in soldiers.enumerated() {
            let angle = CGFloat(i) * 0.9
            let target = CGPoint(x: player.position.x + cos(angle) * 95,
                                 y: player.position.y + sin(angle) * 95)
            s.position.x += (target.x - s.position.x) * 0.08
            s.position.y += (target.y - s.position.y) * 0.08
        }
        if attackCooldown <= 0, !soldiers.isEmpty {
            for e in enemies where distance(e.position, player.position) < 240 {
                damageEnemy(e, 6 + store.data.armyLv * 4)
                attackCooldown = 0.6
                break
            }
        }
        // 敌人 AI：靠近时追击并攻击
        for e in enemies {
            let d = distance(e.position, player.position)
            let aggro: CGFloat = store.mode == "dungeon" ? 1400 : 430
            if d < aggro && d > 62 {
                let es: CGFloat = e.name == "tribeGuard" ? 120 : 150
                e.position.x += (player.position.x - e.position.x) / d * es * CGFloat(dt)
                e.position.y += (player.position.y - e.position.y) / d * es * CGFloat(dt)
            } else if d <= 68 && hurtCooldown <= 0 && nowTime > invincibleUntil {
                hurtCooldown = 0.8
                let dmg = max(4, 12 - store.data.techLv * 2)
                store.hp -= dmg
                store.toast = "💢 受击 -\(dmg) 血量"
                if store.hp <= 0 {
                    store.hp = store.maxHp
                    if store.mode == "dungeon" { exitDungeon() }
                    player.position = CGPoint(x: 0, y: -80)
                    store.data.coins = max(0, store.data.coins - 100)
                    store.toast = "💀 你倒下了，在营地复活（金币 -100）"
                    store.save()
                }
            }
        }
        // 敌人技能：远程毒液弹（法师/毒雾守卫）+ 冲锋（野狼）
        enemySkillCooldown -= dt
        if enemySkillCooldown <= 0 {
            enemySkillCooldown = 2.6
            for e in enemies where distance(e.position, player.position) < 520 && distance(e.position, player.position) > 180 {
                enemyShoot(from: e)
                store.toast = "🟣 敌人释放毒液弹，快闪避！"
                break
            }
        }
        for (orb, vel) in projectiles {
            orb.position.x += vel.dx * CGFloat(dt)
            orb.position.y += vel.dy * CGFloat(dt)
            if distance(orb.position, player.position) < 46 {
                orb.removeFromParent()
                projectiles.removeAll { $0.0 === orb }
                if hurtCooldown <= 0 && nowTime > invincibleUntil {
                    hurtCooldown = 0.8
                    store.hp -= 10
                    store.toast = "🟣 被毒液弹命中 -10"
                    if store.hp <= 0 {
                        store.hp = store.maxHp
                        if store.mode == "dungeon" { exitDungeon() }
                        player.position = CGPoint(x: 0, y: -80)
                        store.toast = "💀 你倒下了，在营地复活"
                    }
                }
            } else if abs(orb.position.x) > worldSize || abs(orb.position.y) > worldSize {
                orb.removeFromParent()
                projectiles.removeAll { $0.0 === orb }
            }
        }
        // 武器拾取点（换武器）
        let weapons = [("🗡️", "铁剑", CGPoint(x: 420, y: 300)),
                       ("🔫", "橙光炮", CGPoint(x: -520, y: 420)),
                       ("🪄", "星尘法杖", CGPoint(x: 640, y: -520)),
                       ("🐉", "龙息枪", CGPoint(x: -380, y: -880))]
        for w in weapons {
            _ = sprite(w.0, size: 62, at: w.2, name: "weapon_\(w.1)")
            let wl = label(w.1, size: 22)
            wl.position = CGPoint(x: w.2.x, y: w.2.y + 55); wl.fontColor = .yellow
            addChild(wl)
        }
        // 坐骑点
        _ = sprite("🐎", size: 76, at: CGPoint(x: 260, y: -160), name: "mount")
        let ml = label("坐骑（走近上马）", size: 22)
        ml.position = CGPoint(x: 260, y: -90); ml.fontColor = .white
        addChild(ml)
        // 武器/坐骑拾取
        for child in children {
            guard let n = child as? SKSpriteNode, let nm = n.name else { continue }
            if nm.hasPrefix("weapon_") && distance(n.position, player.position) < 70 {
                let w = String(nm.dropFirst(7))
                if store.data.weapon != w {
                    store.data.weapon = w
                    store.toast = "🗡️ 拾取武器【\(w)】攻击提升！"
                    store.save()
                }
            }
            if nm == "mount" && distance(n.position, player.position) < 80 && !mounted {
                mounted = true
                store.toast = "🐎 上马！移速大幅提升"
            }
        }
        // 通缉追兵：星级越高刷怪越频繁
        if store.data.wanted >= 3 && enemySkillCooldown <= 0.1 && Int.random(in: 1...100) <= 30 {
            spawnEnemy(at: CGPoint(x: player.position.x + 420, y: player.position.y),
                       emoji: "💂", hp: 70, name: "guard")
            store.toast = "🚨 通缉追兵来了！"
        }
        // 地牢入口检测
        if store.mode == "world" && distance(player.position, CGPoint(x: -700, y: -650)) < 80 {
            enterDungeon()
        }
    }
}

// MARK: - 界面
struct ContentView: View {
    @StateObject var store = GameStore()
    @State var splashDone = false
    var body: some View {
        ZStack {
            LinearGradient(colors: [Color.orange.opacity(0.9), Color.purple.opacity(0.8)],
                           startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
            if !splashDone { SplashView { splashDone = true } }
            else if store.user.isEmpty { LoginView(store: store) }
            else { GameScreen(store: store) }
        }
    }
}

// 开屏加载动画（大厂手游风）：出品方 → 游戏名 → 加载进度
struct SplashView: View {
    var onDone: () -> Void
    @State var progress: Double = 0
    @State var titleScale: CGFloat = 0.6
    @State var studioOpacity: Double = 0
    let tips = ["正在加载暖橙大陆…", "正在唤醒黄金橙树…", "正在集结三大部落…",
                "正在开启地牢之门…", "正在召集 19 位英雄…"]
    var body: some View {
        ZStack {
            if let cover = UIImage(named: "Cover") {
                Image(uiImage: cover).resizable().scaledToFill().ignoresSafeArea()
            }
            LinearGradient(colors: [Color.black.opacity(0.15), Color.black.opacity(0.65)],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 14) {
                Spacer()
                Text("🍊 暖橙色的飞 出品")
                    .font(.headline).foregroundColor(.white.opacity(0.95))
                    .opacity(studioOpacity)
                Text("暖 橙 王 国")
                    .font(.system(size: 64, weight: .black))
                    .foregroundColor(.white)
                    .shadow(color: .orange, radius: 18)
                    .scaleEffect(titleScale)
                Text("ORANGE KINGDOM · 开放世界部落战争")
                    .font(.subheadline.bold()).foregroundColor(.yellow)
                Spacer()
                Text(tips[min(Int(progress * Double(tips.count)), tips.count - 1)])
                    .font(.footnote).foregroundColor(.white.opacity(0.9))
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.25)).frame(width: 520, height: 14)
                    Capsule().fill(LinearGradient(colors: [.yellow, .orange],
                                                  startPoint: .leading, endPoint: .trailing))
                        .frame(width: 520 * progress, height: 14)
                }
                Text("加载中 \(Int(progress * 100))% · 作者：赵鹏飞（暖橙色的飞）")
                    .font(.caption).foregroundColor(.white.opacity(0.85))
                    .padding(.bottom, 26)
            }
        }
        .onAppear {
            withAnimation(.easeIn(duration: 0.8)) { studioOpacity = 1 }
            withAnimation(.spring(response: 0.7, dampingFraction: 0.55)) { titleScale = 1.0 }
            Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
                progress += Double.random(in: 0.012...0.03)
                if progress >= 1 {
                    progress = 1
                    timer.invalidate()
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { onDone() }
                }
            }
        }
    }
}

struct LoginView: View {
    @ObservedObject var store: GameStore
    @State var name = ""; @State var password = ""; @State var error = ""
    var body: some View {
        HStack(spacing: 40) {
            VStack(spacing: 10) {
                Text("🍊👑").font(.system(size: 72))
                Text("暖橙王国").font(.system(size: 44, weight: .bold)).foregroundColor(.white)
                Text("开放世界 · 部落战争 · 建造你的王国")
                    .foregroundColor(.white.opacity(0.9))
                Text("作者：赵鹏飞（暖橙色的飞）")
                    .font(.footnote).foregroundColor(.white.opacity(0.85))
            }
            VStack(spacing: 12) {
                TextField("账号", text: $name).padding()
                    .background(Color.white.opacity(0.92)).cornerRadius(14).autocapitalization(.none)
                SecureField("密码", text: $password).padding()
                    .background(Color.white.opacity(0.92)).cornerRadius(14)
                if !error.isEmpty { Text(error).foregroundColor(.yellow).font(.footnote) }
                Button("登录") { check(false) }
                    .frame(maxWidth: .infinity).padding().background(Color.white)
                    .foregroundColor(.orange).font(.headline).cornerRadius(14)
                Button("注册新账号") { check(true) }
                    .frame(maxWidth: .infinity).padding().background(Color.white.opacity(0.25))
                    .foregroundColor(.white).font(.headline).cornerRadius(14)
                Button("游客一键进入") {
                    error = store.login(name: "游客", password: "guest", register: false)
                    if !error.isEmpty { error = store.login(name: "游客", password: "guest", register: true) }
                }.foregroundColor(.white.opacity(0.9))
            }.frame(width: 320)
        }.padding()
    }
    func check(_ register: Bool) {
        guard !name.isEmpty, password.count >= 4 else { error = "账号不能为空，密码至少4位"; return }
        error = store.login(name: name, password: password, register: register)
    }
}

struct GameScreen: View {
    @ObservedObject var store: GameStore
    @State var scene: GameScene? = nil
    @State var panel = ""
    @State var joyOffset = CGSize.zero

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let scene = scene {
                    SpriteView(scene: scene).ignoresSafeArea()
                }
                // 顶部状态栏
                VStack {
                    HStack(spacing: 8) {
                        pill("Lv.\(store.level) \(store.user)")
                        pill("❤️ \(store.hp)/\(store.maxHp)")
                        pill("🪙 \(store.data.coins)")
                        pill("💎 \(store.data.gems)")
                        pill("🪵 \(store.data.wood) 🪨 \(store.data.stone) 🍖 \(store.data.food)")
                        pill("\(store.kingdomTitle) 战力 \(store.power) · \(store.rankTitle)")
                        pill("🗡️ \(store.data.weapon) 🧬 \(store.data.cells)")
                        Spacer()
                        if store.mode == "dungeon" {
                            Button("离开地牢") { scene?.exitDungeon() }
                                .font(.caption.bold()).padding(.horizontal, 10).padding(.vertical, 6)
                                .background(Color.red.opacity(0.85)).foregroundColor(.white).cornerRadius(12)
                        }
                    }
                    if !store.toast.isEmpty {
                        Text(store.toast).font(.footnote.bold()).foregroundColor(.yellow)
                            .padding(.horizontal, 12).padding(.vertical, 5)
                            .background(Color.black.opacity(0.45)).cornerRadius(12)
                    }
                    if store.data.quest < questDefs.count {
                        Text("📜 \(questDefs[store.data.quest].title)：\(questDefs[store.data.quest].desc)")
                            .font(.caption.bold()).foregroundColor(.white)
                            .padding(.horizontal, 12).padding(.vertical, 5)
                            .background(Color.black.opacity(0.45)).cornerRadius(12)
                    }
                    Spacer()
                }.padding(.horizontal, 14).padding(.top, 8)

                // 左侧菜单
                VStack(spacing: 10) {
                    Spacer()
                    menuButton("🏗️", "建造") { panel = "build" }
                    menuButton("🛡️", "军队") { panel = "army" }
                    menuButton("🔬", "科技") { panel = "tech" }
                    menuButton("📜", "任务") { panel = "quest" }
                    menuButton("🦸", "角色") { panel = "chars" }
                    menuButton("📘", "手册") { panel = "season" }
                    menuButton("🛒", "商城") { panel = "shop" }
                    menuButton("👤", "主页") { panel = "profile" }
                    menuButton("❤️", "作者") { panel = "author" }
                    Spacer()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 14)

                // 左下摇杆
                VStack {
                    Spacer()
                    HStack {
                        ZStack {
                            Circle().fill(Color.white.opacity(0.22)).frame(width: 140, height: 140)
                            Circle().fill(Color.white.opacity(0.55)).frame(width: 62, height: 62)
                                .offset(joyOffset)
                        }
                        .gesture(DragGesture(minimumDistance: 0)
                            .onChanged { v in
                                let dx = v.translation.width, dy = v.translation.height
                                let len = max(sqrt(dx*dx + dy*dy), 1)
                                let capped = min(len, 48)
                                joyOffset = CGSize(width: dx / len * capped, height: dy / len * capped)
                                scene?.moveVec = CGVector(dx: dx / len, dy: -dy / len)
                            }
                            .onEnded { _ in
                                joyOffset = .zero
                                scene?.moveVec = .zero
                            })
                        .padding(.leading, 90).padding(.bottom, 26)
                        Spacer()
                        // 右下按键
                        HStack(alignment: .bottom, spacing: 16) {
                            actionButton("💨", "闪避", 66) { scene?.dash() }
                            actionButton("🍊", "技能", 66) { scene?.skill() }
                            actionButton("⚔️", "攻击", 92) { scene?.attack() }
                        }
                        .padding(.trailing, 34).padding(.bottom, 26)
                    }
                }

                if !store.data.tutorialDone {
                    TutorialView(store: store)
                } else if store.data.lastLoginDay != todayString() {
                    DailyRewardView(store: store)
                }
                if !panel.isEmpty {
                    PanelView(store: store, panel: $panel, scene: scene)
                }
            }
            .onAppear {
                if scene == nil {
                    let s = GameScene(size: geo.size)
                    s.scaleMode = .resizeFill
                    s.store = store
                    scene = s
                }
            }
        }
    }
    func pill(_ t: String) -> some View {
        Text(t).font(.caption.bold()).foregroundColor(.white)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(Color.black.opacity(0.45)).cornerRadius(14)
    }
    func menuButton(_ icon: String, _ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(icon).font(.title3)
                Text(title).font(.caption2)
            }
            .foregroundColor(.white).frame(width: 56, height: 52)
            .background(Color.black.opacity(0.45)).cornerRadius(14)
        }
    }
    func actionButton(_ icon: String, _ title: String, _ size: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(icon).font(size > 80 ? .largeTitle : .title2)
                Text(title).font(.caption2.bold())
            }
            .foregroundColor(.white).frame(width: size, height: size)
            .background(Color.orange.opacity(0.75)).clipShape(Circle())
            .overlay(Circle().stroke(Color.white.opacity(0.7), lineWidth: 2))
        }
    }
}

struct PanelView: View {
    @ObservedObject var store: GameStore
    @Binding var panel: String
    var scene: GameScene?
    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
                .onTapGesture { panel = "" }
            VStack(spacing: 12) {
                HStack {
                    Text(title).font(.title3.bold()).foregroundColor(.white)
                    Spacer()
                    Button("✕ 关闭") { panel = "" }.foregroundColor(.yellow).bold()
                }
                ScrollView {
                    VStack(spacing: 10) {
                        if panel == "build" { buildContent }
                        else if panel == "army" { armyContent }
                        else if panel == "tech" { techContent }
                        else if panel == "quest" { questContent }
                        else if panel == "chars" { CharPanel(store: store, scene: scene) }
                        else if panel == "profile" { ProfilePanel(store: store) }
                        else if panel == "shop" { ShopPanel(store: store) }
                        else if panel == "season" { SeasonPanel(store: store) }
                        else { authorContent }
                    }
                }
            }
            .padding(18)
            .frame(width: 560)
            .frame(maxHeight: 330)
            .background(LinearGradient(colors: [Color.orange.opacity(0.96), Color.purple.opacity(0.94)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing))
            .cornerRadius(22)
        }
    }
    var title: String {
        switch panel {
        case "build": return "🏗️ 建造家园 · \(store.kingdomTitle)"
        case "army": return "🛡️ 军队养成"
        case "tech": return "🔬 科技发展"
        case "quest": return "📜 剧情任务《暖橙王国的崛起》"
        case "chars": return "🦸 角色图鉴（碎片解锁 · 氪金角色）"
        case "profile": return "👤 个人主页"
        case "shop": return "🛒 王国商城"
        case "season": return "📘 赛季手册 S1 · 霜雪王座"
        default: return "❤️ 打赏作者 · 联系作者 · Bug反馈"
        }
    }
    func row(_ t: String, _ d: String, _ btn: String, action: @escaping () -> Void) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(t).font(.headline).foregroundColor(.white)
                Text(d).font(.footnote).foregroundColor(.white.opacity(0.88))
            }
            Spacer()
            Button(btn, action: action)
                .padding(.horizontal, 16).padding(.vertical, 8)
                .background(Color.white).foregroundColor(.orange).cornerRadius(12)
        }
        .padding(12).background(Color.white.opacity(0.2)).cornerRadius(16)
    }
    var buildContent: some View {
        VStack(spacing: 10) {
            row("⬆️ 升级家园 Lv.\(store.data.homeLv)",
                "营地→家园→村落→部落→城邦→王国。需 \(store.data.homeLv * 200) 金币 + \(store.data.homeLv * 20) 木材 + \(store.data.homeLv * 12) 石料",
                "升级") {
                let c = store.data.homeLv * 200, w = store.data.homeLv * 20, s = store.data.homeLv * 12
                if store.data.homeLv >= 6 { store.toast = "已是最高级王国 👑" }
                else if store.data.coins >= c && store.data.wood >= w && store.data.stone >= s {
                    store.data.coins -= c; store.data.wood -= w; store.data.stone -= s
                    store.data.homeLv += 1
                    store.toast = "🎉 家园升级为 \(store.kingdomTitle)！"
                    store.save()
                } else { store.toast = "资源不足，去大世界采集" }
            }
            buildingRow("🏠 民居", "人口上限↑ 战力+80", 150, 15, 5)
            buildingRow("🌾 农田", "食物产出↑ 战力+80", 120, 10, 0)
            buildingRow("⚒️ 铁匠铺", "武器强化 战力+80", 250, 10, 20)
            buildingRow("🏹 箭塔", "防御部落进攻 战力+80", 300, 25, 15)
            buildingRow("🏪 集市", "贸易收入↑ 战力+80", 350, 20, 10)
            buildingRow("⛪ 神殿", "全军祝福 战力+80", 500, 20, 30)
            Text("已建造：\(store.data.buildings.isEmpty ? "暂无" : store.data.buildings.joined(separator: "、"))")
                .font(.footnote).foregroundColor(.white.opacity(0.9))
        }
    }
    func buildingRow(_ name: String, _ desc: String, _ coins: Int, _ wood: Int, _ stone: Int) -> some View {
        let built = store.data.buildings.contains(name)
        return row(name, "\(desc) · 需 \(coins)金币 \(wood)木材 \(stone)石料", built ? "已建造" : "建造") {
            if built { return }
            if store.data.coins >= coins && store.data.wood >= wood && store.data.stone >= stone {
                store.data.coins -= coins; store.data.wood -= wood; store.data.stone -= stone
                store.data.buildings.append(name)
                store.toast = "🏗️ \(name) 建成！"
                store.save()
            } else { store.toast = "资源不足" }
        }
    }
    var armyContent: some View {
        VStack(spacing: 10) {
            row("🛡️ 招募士兵（现有 \(store.data.soldiers) 名）",
                "士兵自动跟随并攻击附近敌人。需 100 金币 + 10 食物", "招募") {
                if store.data.coins >= 100 && store.data.food >= 10 {
                    store.data.coins -= 100; store.data.food -= 10
                    store.data.soldiers += 1
                    scene?.refreshSoldiers()
                    store.toast = "🛡️ 新士兵加入！"
                    store.save()
                } else { store.toast = "金币或食物不足" }
            }
            row("⚔️ 军队升级 Lv.\(store.data.armyLv)",
                "全军攻击与战力提升。需 \(store.data.armyLv * 250) 金币 + \(store.data.armyLv * 10) 石料", "升级") {
                let c = store.data.armyLv * 250, s = store.data.armyLv * 10
                if store.data.coins >= c && store.data.stone >= s {
                    store.data.coins -= c; store.data.stone -= s
                    store.data.armyLv += 1
                    store.toast = "⚔️ 军队升到 \(store.data.armyLv) 级！"
                    store.save()
                } else { store.toast = "资源不足" }
            }
            Text("战力构成：等级、士兵数量与等级、家园、科技、建筑、部落战胜场。\n带兵去攻打地图上的黑石/毒雾/血狼部落，攻陷得 800 金币 + 10 钻石！")
                .font(.footnote).foregroundColor(.white.opacity(0.92))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    var techContent: some View {
        VStack(spacing: 10) {
            Text("当前科技等级 \(store.data.techLv) · 每级：攻击+6，受伤-2，战力+200")
                .foregroundColor(.white).font(.footnote)
                .frame(maxWidth: .infinity, alignment: .leading)
            techRow(1, "🔥 火的掌握", "攻击提升")
            techRow(2, "🛡️ 青铜铠甲", "防御提升")
            techRow(3, "🏹 弓箭战术", "军队强化")
            techRow(4, "🧱 石砌城墙", "家园防御")
            techRow(5, "⚙️ 机械工坊", "生产加速")
            techRow(6, "🌟 黄金橙树祝福", "王国象征")
        }
    }
    func techRow(_ lv: Int, _ name: String, _ desc: String) -> some View {
        let done = store.data.techLv >= lv
        return row(name, "\(desc) · 需 \(lv * 200) 金币 + \(lv * 8) 石料", done ? "已研究" : "研究") {
            if done { return }
            if store.data.techLv != lv - 1 { store.toast = "先研究上一项科技"; return }
            let c = lv * 200, s = lv * 8
            if store.data.coins >= c && store.data.stone >= s {
                store.data.coins -= c; store.data.stone -= s
                store.data.techLv = lv
                store.toast = "🔬 \(name) 研究完成！"
                store.save()
            } else { store.toast = "资源不足" }
        }
    }
    func questProgress(_ idx: Int) -> (Int, Int) {
        switch idx {
        case 0: return (store.data.kills, 3)
        case 1: return (store.data.gathered, 10)
        case 2: return (store.data.buildings.count, 2)
        case 3: return (store.data.soldiers, 3)
        case 4: return (store.data.tribeWins, 1)
        case 5: return (store.data.dungeonBest, 3)
        case 6: return (store.data.techLv, 2)
        case 7: return (store.data.homeLv, 4)
        case 8: return (store.data.tribeWins, 3)
        default: return (store.data.homeLv, 6)
        }
    }
    var questContent: some View {
        VStack(spacing: 10) {
            ForEach(0..<questDefs.count, id: \.self) { i in
                let q = questDefs[i]
                let prog = questProgress(i)
                let state = i < store.data.quest ? "✅ 已完成" : i == store.data.quest ? "▶️ 进行中 \(min(prog.0, prog.1))/\(prog.1)" : "🔒 未解锁"
                row("\(q.title)", "\(q.desc) · 奖励 🪙\(q.reward) · \(state)",
                    i == store.data.quest ? "领取" : "—") {
                    if i == store.data.quest && prog.0 >= prog.1 {
                        store.earn(q.reward)
                        store.data.quest += 1
                        store.toast = "📜 任务完成！金币 +\(q.reward)"
                        store.save()
                    } else if i == store.data.quest {
                        store.toast = "任务还没完成：\(q.desc)"
                    }
                }
            }
            Text("故事：你漂流到暖橙大陆，从一座营地开始，采集、建造、招兵、研究科技，\n与三大部落争霸，深入地牢探秘，最终建立属于自己的暖橙王国。")
                .font(.footnote).foregroundColor(.white.opacity(0.92))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    var authorContent: some View {
        VStack(spacing: 12) {
            if let av = AuthorAvatar.image {
                Image(uiImage: av).resizable().scaledToFill()
                    .frame(width: 84, height: 84).clipShape(Circle())
                    .overlay(Circle().stroke(Color.white, lineWidth: 3))
            }
            Text("赵鹏飞（暖橙色的飞）").font(.headline).foregroundColor(.white)
            Text("《暖橙王国》作者 · 独立开发者\n微信 zhaopengfei6969 · QQ 3581865845 · GitHub zpf0523")
                .multilineTextAlignment(.center).font(.footnote).foregroundColor(.white.opacity(0.92))
            if let img = DonateQR.image {
                Image(uiImage: img).resizable().scaledToFit()
                    .frame(height: 190).background(Color.white).cornerRadius(16)
            }
            if store.data.goldenTree {
                Text("🌟 黄金橙树已解锁，感谢支持！").foregroundColor(.yellow).bold()
            } else {
                Button("打赏 ¥30 解锁黄金橙树（金币收益+50%）") {
                    store.data.goldenTree = true
                    store.toast = "🌟 黄金橙树已解锁！"
                    store.save()
                }
                .padding(.horizontal, 18).padding(.vertical, 10)
                .background(Color.yellow).foregroundColor(.orange)
                .font(.headline).cornerRadius(14)
                Text("长按保存二维码微信扫码打赏后点上方按钮（诚信解锁）")
                    .font(.caption).foregroundColor(.white.opacity(0.85))
            }
            FeedbackView(store: store)
            Button("退出登录") { store.logout() }
                .foregroundColor(.white.opacity(0.9))
        }
    }
}


enum DonateQR {
    static var image: UIImage? {
        guard let d = Data(base64Encoded: base64) else { return nil }
        return UIImage(data: d)
    }
    static let base64 = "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rqx1n4ZXOq22nQ2jOQAAq5GHA6gV4/Xq/iPxNoeo/D65t9O8q0kcjbacKww4zwOPeuK8FWug3d9KniKeWCNU3owfarY6g8Zz6YrOquaSszzM1jHFYmnGE1rFa7K/6Efg3xBd+H9XSa1Rpo5cJLAP+Wg9vf0r0+98A6Vrl/b6qons45v3k9ts2lif/QT61iP4x8M+HkaPw1payzdPOK7c/wDAj8xrktR8b69e36XX214ChykcPCD6jv8AjTTjBcr1NqWIwmCpewrS9rreyWi9Gb/xM16eIDQLG0ksdOhAU5TZ5oHYf7P8687r0rTviRDdwC18T6ZFdRHgyIoP4lT/AENZ/i5fBkmktdaGZFvXYBYUYgL6kq3b6VM0p+8mc2Pp08Y5YmnWT8no15JGP8PP+R10j/rqf/QTV74s/wDI63P/AFzj/lWX4HuYbPxZplxdSLFDHJl3Y4AG01d+JV7bah4suLiymSeFo0AdDkcCldez+Zgpx/sxwvrz7fIteFPGn9kaFe6Zf25vLd1PkoTwM9VPt3rofg8QdI8QEDAO3A9PlauF8JwaRc6t5OvyvBZtGcSK23a3bsfevRLLVfCfhbRtQj0i+e5luATsLbmJwQB0GBzV029G3sd+V1Zvlr1qi5YJpJvXY8hPWiiiuc+ZerCiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiikAUUUUAFFFFMAooopAFFFFMAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigDd8GaA/iPXEs95jhVTJM46qo9PckgV7VZeCfDtpGqJpcEhAxumG8n864P4HKDqmqsR8whQA/Vj/AIV7BXZRiuW599w/gqP1VVXFOTvv6mL/AMIroH/QHsP+/C/4Uf8ACK6B/wBAaw/78L/hW1RW1ke97Cl/KvuRi/8ACKaB/wBAew/78L/hR/wiugf9Aaw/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++1o/wCFtWH/AEDLv/vta8foo9vMP9Ysf/MvuR7B/wALasP+gZd/99rR/wALasP+gZd/99rXj9FHt5h/rFjv5vwR7B/wtqw/6Bl3/wB9rTJfi1a7D5Ol3BbtukUCvIqKXt5g+Icc/t/gjd8V+Jr3xJeLLd7Y4o8iKFOi57+5rCoorNtt3Z5FWrOtN1Kju2FFFFIzCiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAorutR+GOu22TbG3u1/2H2n8j/jXMahoGrafn7Zp11EB/EYyV/McVTpyW6O2tl2KofxKbXyMyig8HB60VJxWsFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFGav2GjalqBAsrC5mB7pGcfn0oSb2NIUp1HaEW/QoUV2unfDXxBdYM8cFoh7yyZP5LmtsfCS4wM6tFnviE/41oqM30PRp5Jjqiuqb+eh63SYyOaWiu8/TDNvtD0u/z9s0+1mJ7tGM/n1rnr74beHrnJigmtm9YpDj8jmuzoqXFPdHNVwdCt/Egn8jyy9+EqHJsdVZfRZos/qDWDefC/Xoc+Q1pcj/AGZNp/UV7jRUOjB9DzqvD+BqbRt6M+crzwf4gtMmXSrkgd4xvH6Vjz2txbki4t5oj6OhX+dfUtNeNJBiRVYHswzUPDrozz6nCtF/BNr8f8j5WyPWivpe78P6Rd/8fGmWbk9zEAfzrIuvh94buM/6B5R9YpGX+tQ8O+jOGpwrWXwTT+9Hz/RXtVz8K9FfPkXF7Cf94MP1FZlx8JF5+zasw9pIc/yNS6Ezjnw5jY7JP5nlFFeiT/CjVVz5N9ZyfXcv9Kz5/hp4ijJ2Q28v+5MOfzxUOlNdDlnk2NhvTZxdFdJP4H8Rw53aVM3+4yt/I1Rm8N63DnzdJvQPXyWNJwkuhzSwOJh8VN/czJoqzJYXkRxLaXCH/aiYf0qBlZfvKw+oqbMwdKcd0xtFGR60UEWYUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRketKAW+6CfoKBqLeyEoqxHZXUpHl2tw+f7sZNXIfD2sz/6rSr1v+2Lf4U1Fvoaxw9WXwwf3GXRXRQ+CfEc33dKnH++Qv8zWhD8N/EcuN1tBF/vzD+mar2cn0OiGWYue1N/ccbRXoUHwp1d8edeWUf0LN/StK3+Eh4+06t9RHD/iapUZvodUMhx0/sW9WjyuivaLb4VaQn/Hxd3kvsCqj+Vatt8PPDcHWyaYj/nrKx/rVLDyOuHDGLl8TS+Z4FmpYYJp22wQySH0RC38q+j7Tw3otpj7PpdmpHfygT+ZrTiijiXbEiIPRRgVSw/dnZT4Uf8Ay8qfcj5zs/CevXePI0m6IPd02D9cVuWfwy8QT4My21uD/wA9Jcn8hmvdKKtYePU76XDOEj8bbPKLL4Sng32qj3EMX9Sf6V0Fj8M9AtyDMlxckf8APSTA/JcV29FaKnFdD0aWUYKl8NNfPX8zKsPDuj2GPsmm2sZHRvLBP5nmtQAAYAwPaloqkrHoRhGCtFWCiiimUFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAmM9RUb28MgxJFG3+8oNS0UCsnuUZNJ06T/WWFo31hX/Cq0nhrRJPv6TYn/tiorXopWRDo05bxX3HPv4N8Ov97SLX8FxUD+A/Dbf8wyMfR2H9a6eilyrsZvB0HvBfcjkm+Hnhpv8AlwYfSZ/8aib4b+G2/wCXWZfpM1dlRRyR7Gby/CvemvuRxJ+Gfh0/8srkfSY00/DDw8egux/22/8ArV3FFLkj2E8twj/5dR+44U/C/QPW8/7+j/Ck/wCFXaB/fvf+/o/wru6KPZx7E/2Xg/8An0vuOFHwv0Ad7z/v6P8AClHww8Pel4f+23/1q7mij2cewf2Zg/8An0vuOJHwy8Oj/lndH6zGpF+G3hsdbac/WZq7KinyR7FLLsIv+XUfuRyK/Dvw0v8Ay4MfrM/+NTL4C8NL/wAwxD9XY/1rqKKOSPYtYHDLamvuRz0fgzw6n3dItvxBNWY/DGhR/c0myH1hBrYop8q7Giw1FbQX3IoR6Ppsf+r0+0X6Qr/hVqO2gj/1cMS/7qAVLRTsaKEVshAMe1LRRQUFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUVzniHxjpGhkpdXHmXA/5YxfM34+n40m0tzKtXp0I89WSSOjoryW++LMpYiw01QvZppOfyFUo/ivqwfMljZMvoNwP55rP20O55EuIcDF25m/kz2eivNtJ+KtjMwTUrOW2z/HGd6j+td7pmpWep2yz2FxHPEf4kOcfX0q4zjLZnoYbMMPiv4M0/wA/uLlFFFUdgUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRWN4w1Q6P4cvrxf9YiYT/ePA/U0m7amdWrGlCVSWyVzh/iV44ktppNJ0aTbKvE86nlT/dX3968mZi7FnJZickk5JpZHaSRnkYs7EszHqSavx6Lfy6MdUhgMlmrlGdDkoR6jqBz1rgnJ1Hc/MsXia+Y1XUetunZGdRRWnouhanrUuzTbSSYZwXxhF+rHioSb0Rx06U6suWmrszK2fCl5q9nqkb6Cs0lwSMxIpZXHow9K7/RPhhbW0f2jxDeBwo3NFEdqD6sefyxS6x450jQIGsfClnCzjgyKuIwfXPVjWyp8vvSdj26WVvB2r4up7Psl8R6Rps1xPYwSXlv9muGQGSHcG2H0yKtV4d4H8V6g/jWCTUbp5kvD5Dhj8oz93A6Dn+de411Qmpq6Psctx8MdS54dHbUK8u+MPiu7ie08K+GXc67qLKGaJsNCmfUdCf0AJr0y7E5tZhaNGtwUPltICVDY4JA7Zrxqz02X4caJrHjDxVLFeeKLtmjgBbcoZjwB9cZOOijFWeidjqniK98K3nhDRLsDUrjUn+zz3cjbW3DblsAc9a5rw1qdxa/E34iTNJJNHZ2/nRwvIdo2jOAO2cVL4q0rxT4tsfBuv6ZaWVpqdoGunhnlO1GbaV7c8DOO1YMHhD4jQarreooui/aNYiMVzmU42kY+UY4oA6rUPGt7qnwXvvEtsv8AZ16UIj8pt2wiQLkEj+lS+Fvif4aXw3pg1jX4jqIt0+0b0bd5mPmzhcda4/xfpt74V+B1l4evzENQurwQhY33AgyF+v4Cpvi94T0XRPC2hRWGmWsN7NewQPKiYZxtO7J9zQB7NpGp2esadDf6ZOtxaTAmORQQGAJB6+4NZfj/AFpfD/g7VdRLbZI4SsXPWRvlX9SK1tNsLTS7KKz0+CO3tYgQkUYwq5OeB9TXhX7RPidLvUbLw1avujgdZrvB/jP3V/AEn8RQB1Pw88YWXh7wXpa+M9dYX94huYhc7nYQk4XkA8fLnn1rV1n4k+FLvSru3sfFENpdSxMsU6xvmNiODyvrWl4p0PwzDof9p63o8N3Dp1qFX93uZY1HCqK8y/4Sz4V/9CrP/wCAY/8AiqAL3wk+KFhbaFNp/i3VNlxbSHybiXc/nIST1AJyDnr2Irux8UPBhIA163yf9h//AImvNv8AhK/hX/0Ks/8A4Bj/AOKrofBZ+Hfi7UZrPS/DKxzQx+cxntggxkDg5PPNAHqGpalZ6Zp0t/f3CQWcahnlfooJAH8xXN/8LK8Hf9B+z/Nv8K6PVNMs9V02XT9QgWezlUK8TEgEAgjp9BXKzfDXwPCoabRbONScAvIwH6tQBLJ8SfB5jcDX7PJBxy3+FeafBDxrpul2utDxJrXlvJOrQ/aZGbK4OcdeOld9J8P/AACI3K6Zp2QDj9+f/iq8z+B3hvw5rdprTeILS2naGdVhM0hXC4OccigD1v8A4WV4O/6D9n+bf4Vf0Xxl4e1u+FnpOrW91dFS4jTOcDqelYi/D3wC7BV0rT2YnAAmJJ/8erY0LwT4c0G/F7pGlQ2t0FKCRGYnB6jk0AdHXlnxy8UX+k2+kaToFxJDq19OGVoj8wUHAH4sR+Rr0+eaO3gkmndY4o1Lu7HAUAZJNfO/hLW08a/HeDUbhS1snmG1Rv4VRTsP1/i+poA+g9Ninh0+2iu5jPcJGqyykAb2A5PHvVmvHbnSvi6bmYwaxp4hLsUBKcLnj+D0qP8Asn4w/wDQZ0780/8AjdAF7RNd1Sb48avpMt/O+mRQFkti3yKdiHIH1J/OvWK+XdMs/GzfFPUILS+tl8ULETPOSuxl2r0+XHTb2r2f4e2Xji21C7bxnfWtzamICFYSuQ+eScKO1AHd0UUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABXE/F5ZG8GylOizIX+mf8AHFdtWf4g01NX0W7sZOBNGVBPY9j+dTJXTRy42i6+HnTju0z5kr0D4QayLTWJdLuCPIvR8oPTzB/iMj8q4W9tZrK7mtrlCk0TFHU9iKS2nktrmKeBiksTB0YdiDkVwQk4SufmmDxEsHiI1Oz1/VHvjeBPDrai161iCxOTFuPl59dv+RUHiPxno/huH7LbBJrhBhbeDAC/U9BXm3iD4havq1usEZWzjxh/JJ3N+PYfSuPPJJJJJ71vKsl8CPfxef0qV44GCV+tv0/zN7xL4r1TxA5F3N5dvn5YIzhR9fX8awKKK5m23dnzFWtOtJzqO7NDw6rPr+mqn3jcx4/76FfTdeG/CTRH1DxAt/Ip+zWXzZ7Fz0H9a9yFdmHVo3PueGaEqeGc5faehHcTR28Ek07rHFGpd3booAySa+YviH4pufGniaxvIInHh22vEtbYsPlkckFmI9SB+Ax619QMAwIYAg8EHvXjfxw06z0vS/C1tp1tFa241QP5cS7Rk8k/nW59IbfxZ0Hw5d3FjqHiTXbzSUCG3iEDYV+S3QA815//AGH8N/8AoetS/wC/h/8AiK6/9oJEmh8LQSKHWTUgpQ/xDgEfrT/i/wCEPD2mfD3VbvTtHsra6jCbJY4gGXLqOD9DQBy3xG8M6tqllpdrovnzeHtI0pry3vZDuNwcA9v4sYx+Jq9r2tp4zv8A4ZW0Lb3ncXdwo7FMBs/ij10vw38cWOrQWmhW1nPLaWWmx/ab4jEKMEG5Gz2689+e3Ned/BR9HT4pXeySQQlZl0vzBgEFun125/WgD6J1L7V/Z9z/AGd5X2zy28nzc7N+OM47Zr5i8Y+Dr7QvDNprHiElte1HUyZctu2LgnGRxknn6Yr6mryD9pH/AJF7Rf8Ar/H/AKCaAPTNaurmy0C5ubCzN9dRQ7o7YHHmtj7tecf8Jt41/wCidS/9/P8A7Gu68balc6P4J1TULFlS6trUyRsyhgCB6V5p4a1L4qeItEttU06+0f7LcAlPMjVW4JByNvqKANL/AITbxr/0TqX/AL+f/Y10XgfxD4g1fUp4db8Kvo0CRb1mZs72yBt6Dtz+Fc99m+L/APz/AGh/98j/AOJpfhl4o8T6h461jQfE9xbStYwEkQRhRv3KOCByMGgD1evO/jn4eutf8EubAF57GQXXlgcuoBDAe+Dn8K9EooA+ffht8OfCXjHw5Ferd6il5H+7uoVmX5H9R8vQ9R/9auqPwM8MKCTeaoAOSTMn/wATWN450a++GviJvFvhcx/2ZcPi8sWbauSegHcE8jHKn2qpr3j/AFf4jzReG/BtpJaR3KZuppXAYL/EMjoo7nqaAMDwT4XstU+LKReGZLh9F0qVZpLmZgxfYe2APvMMD2BNfTdc34C8JWXg7Qo7Cz+eVjvnnIwZX9fYdgO1dJQB5l8cZNeutL07Q9BtHePVZvImnU9O4Q+gPJJ9FNcT4M8Pw+F/jpY6TbsXEFl87n+NzDlj+dfQdeMH/k5r/t0/9o0Aa/xnl8RaMNM8R6HeSmy0+TNzZj7jAn7zY6jnac9Mg13XhXXrTxLoVrqmntmGZeVzyjDqp9wa0bq3iu7aW3uY1kglUo6MMhlIwQa4v4ceBZPBdzqwi1J57C6l3QW23iMDoSe7Y449BQBx3h7/AJOR1z/r3b/0XHXtVeK+Hv8Ak5HXP+vdv/Rcde1UAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAFFFFABRRRQAUUUUAcN8QfBUevIb2x2xaii854WUDsff3rw51KMysMMDgivp3WvtA0i8+xRmS58pvLQHBLY4rzbwt8MM7bjxFIcnn7NE3/oTf0H51z1aXM1ynyWc5RLE4iLw8bN7vp/w55VRXt978LtDnJNu91bH0R9w/UVTj+E2mhv3mo3bL6BVH9Ky9hI8uXDWNTsrP5njldJ4T8H6j4imVo0MFkD89w44x/s+pr1zSfAHh/TnVxaG5kHRrht/6dP0rqURUUKgCqBgADAFaQw9tZHpYLhjlkp4mV/Jf5lLQ9JtdF02KysU2xIOp6se5Puav0UV0n1sYqCUYqyQV5J+0H/x6eGP+wkv8q9bqnqOmWOpCIahZ290Im3xiaMPsb1GehoKPOPFWkat4p+LGjwT2UkGhaOBd+e33ZmyDwfXIAx1wCa9A8SaLaeItFutL1FWNtcLhtjYYEHIIPqCAa06KAPFvHsX9j2Wm/DrwVZvFPqQBnmKnmP+Ilu5OCWPYDHetTxr8OEh8DadH4c3Jq+hjzraVOHlP3n/ABJ5HvxXqTRRtKsjIpkUEKxHIB64P4Cn0Acv8NvEsnivwpa6jcW8kFxzFKGUhWdeCy+oP6cjtXEftJf8i9ov/X+P/QTXrscaRIEjVUQdFUYAqrqWl2GqRpHqVnb3aI29VnjDhT6jPegDn/iaCfhtrgUEk2TcD6CvMfh18UtJ8NeDtP0m9sNTkuLcOGaKEFTlyeMkete8gADGOKMD0H5UAeVf8Lv0D/oG6x/34X/4qsT4RakmtfFvxNqlvDNFb3VuXQSrtYDcnX8q9wwPQflQAB0AoAyfFuuxeGvD93q1xbzXENsAzpCBuwSBnk9Oa8kf4leNPFTmLwb4daCJuPtEi+Zj33HCD9a9vmijniaKaNJI2GGRxkEe4NKiLGgVFCqBgKBgCgDxfTfhJq2u3iX/AI/1ya5fr9nhctj23HgfRR+Navib4NaVcGO58L3Mui38IGwozMjEdCedwPuD+Feq0UAeHf298TfBY2axpq65YJx56Aucf7y8/wDfQrrvAHxQsvF+qHTE028tL5Y2kYMQyADGeeD1I7V6HUCWdsl01ylvCtww2mUIA5HoT1xQBPXi5/5Oa/7dP/aNe0VD9mh8/wA/yY/O6eZsG78+tAE1eS6x8abTS9VvLCbQdQaW2meFiHXBKnGR7V61TTGhOSqk/SgDw74THUPEvxS1fxXLYS2llJCyjeDjJ2qqgkDJwuTivc6KKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooAKKKKACiiigAooooA//Z"
}
enum AuthorAvatar {
    static var image: UIImage? {
        guard let d = Data(base64Encoded: base64) else { return nil }
        return UIImage(data: d)
    }
    static let base64 = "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"
}


struct CharDef: Identifiable {
    var id: String; var name: String; var emoji: String; var tier: String
    var skill: String; var skillDesc: String
    var atkMul: Double; var hpMul: Double; var speedMul: Double
    var fragNeed: Int; var source: String; var price: Int
}
let charDefs: [CharDef] = [
    CharDef(id: "farmer", name: "拓荒者·阿飞", emoji: "🧑‍🌾", tier: "普通",
            skill: "橙光冲击", skillDesc: "点技能键（耗1钻石）：以自身为中心橙光爆发，伤害并击退周围所有敌人。被包围时用。",
            atkMul: 1.0, hpMul: 1.0, speedMul: 1.0, fragNeed: 0, source: "初始角色", price: 0),
    CharDef(id: "archer", name: "苍穹猎手·满月", emoji: "🏹", tier: "稀有",
            skill: "万箭穿云", skillDesc: "点技能键：向四周射出箭雨覆盖大范围，适合清小怪群。移速快，适合放风筝走位。",
            atkMul: 1.15, hpMul: 0.9, speedMul: 1.1, fragNeed: 80, source: "击败野怪掉落碎片", price: 0),
    CharDef(id: "miner", name: "大地裂者·陈山", emoji: "⛏️", tier: "稀有",
            skill: "裂地崩山", skillDesc: "点技能键：巨锤砸地，大范围高伤害。血量厚，适合顶在前面采集和扛部落守卫。",
            atkMul: 1.2, hpMul: 1.25, speedMul: 0.9, fragNeed: 80, source: "采集资源掉落碎片", price: 0),
    CharDef(id: "mage", name: "星尘大法师·奥罗拉", emoji: "🧙", tier: "史诗",
            skill: "陨星天降", skillDesc: "点技能键：召唤陨石雨轰击大范围，伤害极高但血量脆。站在士兵后面输出。",
            atkMul: 1.45, hpMul: 0.85, speedMul: 1.0, fragNeed: 80, source: "地牢闯关掉落碎片", price: 0),
    CharDef(id: "knight", name: "圣盾骑士·铁壁君王", emoji: "🛡️", tier: "史诗",
            skill: "圣光壁垒", skillDesc: "点技能键：圣光爆发击退敌人并回复25血。攻打部落时顶在最前面吸收伤害。",
            atkMul: 1.35, hpMul: 1.6, speedMul: 0.95, fragNeed: 80, source: "部落战获胜掉落碎片", price: 0),
    CharDef(id: "cat", name: "九命灵猫·阿橘", emoji: "🐱", tier: "限定·氪金",
            skill: "九命连环爪", skillDesc: "点技能键：九段连抓大范围伤害并回血。移速全场最快，适合跑图采集和躲毒液弹。",
            atkMul: 1.55, hpMul: 0.95, speedMul: 1.45, fragNeed: 80, source: "打赏 ¥3 或活动体验卡", price: 3),
    CharDef(id: "ninja", name: "影橘忍皇·夜叉", emoji: "🥷", tier: "传说·氪金",
            skill: "影分身·千刃斩", skillDesc: "点技能键：影分身环绕千刃连斩，范围伤害极高。配合闪避键穿梭战场，操作上限高。",
            atkMul: 1.7, hpMul: 1.0, speedMul: 1.3, fragNeed: 80, source: "打赏 ¥6 或活动任务兑换", price: 6),
    CharDef(id: "dragon", name: "炎龙骑士·焚天", emoji: "🐉", tier: "传说·氪金",
            skill: "焚天龙息", skillDesc: "点技能键：炎龙吐息焚烧大范围敌人，持续高额伤害。部落战和地牢清房神技。",
            atkMul: 2.0, hpMul: 1.3, speedMul: 1.05, fragNeed: 80, source: "打赏 ¥12 或活动任务兑换", price: 12),
    CharDef(id: "king", name: "混沌橙皇·天命者", emoji: "👑", tier: "神话·氪金",
            skill: "天命·万橙归宗", skillDesc: "操作型技能：点技能键后只打击你面朝方向的扇形区域，伤害全游戏最高但打空就浪费1钻石。需要走位拉怪、看准朝向再放，放完有短暂僵直，考验时机和站位。",
            atkMul: 2.1, hpMul: 1.35, speedMul: 1.1, fragNeed: 80, source: "打赏 ¥18 或集齐全部角色解锁", price: 18),
    CharDef(id: "fisher", name: "沧海渔翁·江潮", emoji: "🎣", tier: "普通",
            skill: "巨浪渔网", skillDesc: "点技能键：巨网罩住周围敌人造成伤害，适合在资源点附近清怪。",
            atkMul: 1.05, hpMul: 1.1, speedMul: 0.95, fragNeed: 80, source: "采集食物掉落碎片", price: 0),
    CharDef(id: "blacksmith", name: "神匠·欧冶子", emoji: "🔨", tier: "稀有",
            skill: "千锤百炼", skillDesc: "点技能键：重锤连砸大范围，伤害稳定。建造建筑时战力额外提升。",
            atkMul: 1.25, hpMul: 1.2, speedMul: 0.9, fragNeed: 80, source: "建造建筑掉落碎片", price: 0),
    CharDef(id: "healer", name: "圣光祭司·安娜", emoji: "⛪", tier: "稀有",
            skill: "圣光普照", skillDesc: "点技能键：圣光伤害敌人并回复20血。续航最强，适合长时间探索。",
            atkMul: 1.1, hpMul: 1.15, speedMul: 1.0, fragNeed: 80, source: "完成剧情任务掉落碎片", price: 0),
    CharDef(id: "pirate", name: "海盗王·黑帆", emoji: "🏴‍☠️", tier: "史诗",
            skill: "炮火洗地", skillDesc: "点技能键：火炮轰击大范围，击杀额外掉金币。刷钱神器。",
            atkMul: 1.4, hpMul: 1.1, speedMul: 1.05, fragNeed: 80, source: "地牢深层掉落碎片", price: 0),
    CharDef(id: "witch", name: "毒雾女巫·摩根", emoji: "🧹", tier: "史诗",
            skill: "毒雾弥漫", skillDesc: "点技能键：毒雾笼罩大范围持续伤害。注意站位，别被敌人包围。",
            atkMul: 1.5, hpMul: 0.8, speedMul: 1.05, fragNeed: 80, source: "攻打毒雾部落掉落碎片", price: 0),
    CharDef(id: "berserker", name: "狂战士·血狼", emoji: "🪓", tier: "史诗",
            skill: "血怒狂斩", skillDesc: "点技能键：血量越低伤害越高，残血爆发清屏。玩心跳的角色。",
            atkMul: 1.45, hpMul: 1.3, speedMul: 1.0, fragNeed: 80, source: "攻打血狼部落掉落碎片", price: 0),
    CharDef(id: "ranger", name: "风行者·疾风", emoji: "🍃", tier: "限定·氪金",
            skill: "疾风连射", skillDesc: "点技能键：疾风箭雨大范围伤害，移速极快。跑图和风筝流首选。",
            atkMul: 1.6, hpMul: 0.9, speedMul: 1.4, fragNeed: 80, source: "打赏 ¥3 或活动兑换", price: 3),
    CharDef(id: "paladin", name: "黄金圣骑·加百列", emoji: "⚔️", tier: "传说·氪金",
            skill: "审判之剑", skillDesc: "点技能键：巨剑从天而降大范围审判并回血。攻守兼备，部落战主力。",
            atkMul: 1.85, hpMul: 1.5, speedMul: 0.95, fragNeed: 80, source: "打赏 ¥9 或活动兑换", price: 9),
    CharDef(id: "frostqueen", name: "霜雪女王·艾莎琳", emoji: "❄️", tier: "赛季限定",
            skill: "极寒领域", skillDesc: "点技能键：极寒冰封大范围敌人并造成高额伤害。赛季手册付费版专属，赛季结束后绝版。",
            atkMul: 1.95, hpMul: 1.2, speedMul: 1.1, fragNeed: 999, source: "赛季手册付费版专属", price: 0),
    CharDef(id: "phoenix", name: "不死凤凰·涅槃", emoji: "🦅", tier: "传说·氪金",
            skill: "涅槃之火", skillDesc: "点技能键：凤凰火焰焚烧大范围并大回血。地牢容错率最高的角色。",
            atkMul: 1.9, hpMul: 1.25, speedMul: 1.15, fragNeed: 80, source: "打赏 ¥15 或活动兑换", price: 15),
]

struct CharPanel: View {
    @ObservedObject var store: GameStore
    var scene: GameScene?
    @State var entrance: CharDef? = nil
    @State var entranceScale: CGFloat = 0.2
    var body: some View {
        ZStack {
            VStack(spacing: 10) {
                Text("数值阶梯：普通 < 稀有 < 史诗 < 传说 < 神话。氪金角色更炫更强，但操作和养成依然重要，不无脑碾压。")
                    .font(.caption).foregroundColor(.white.opacity(0.92))
                    .frame(maxWidth: .infinity, alignment: .leading)
                ForEach(charDefs) { def in charRow(def) }
                Text("🎉 限时活动：完成任务得氪金角色碎片/体验卡")
                    .font(.headline).foregroundColor(.yellow)
                    .frame(maxWidth: .infinity, alignment: .leading)
                activityRow(1, "击败 30 只敌人", store.data.kills, 30, "灵猫·阿橘 3天体验卡") {
                    store.data.trialUntil["cat"] = Date().timeIntervalSince1970 + 3 * 86400
                }
                activityRow(2, "地牢到达第 5 间房", store.data.dungeonBest, 5, "忍者·影橘碎片 x30") {
                    store.data.fragments["ninja", default: 0] += 30
                }
                activityRow(3, "部落战获胜 2 次", store.data.tribeWins, 2, "龙骑士·炎橙 7天体验卡") {
                    store.data.trialUntil["dragon"] = Date().timeIntervalSince1970 + 7 * 86400
                }
                activityRow(4, "家园升到 5 级", store.data.homeLv, 5, "暖橙国王碎片 x50") {
                    store.data.fragments["king", default: 0] += 50
                }
            }
            if let def = entrance {
                VStack(spacing: 8) {
                    Text(entranceEffect(def.id)).font(.title3).foregroundColor(.yellow)
                    Text("✨ 新角色登场 ✨").font(.headline).foregroundColor(.yellow)
                    Text(def.emoji).font(.system(size: 110))
                        .scaleEffect(entranceScale)
                        .shadow(color: .yellow, radius: 24)
                    Text(def.name).font(.title.bold()).foregroundColor(.white)
                    Text("\(def.tier) · 技能【\(def.skill)】").foregroundColor(.yellow)
                    Text(entranceQuote(def.id)).font(.subheadline).italic().foregroundColor(.white)
                    Text("技能【\(def.skill)】\(def.skillDesc)")
                        .font(.footnote).foregroundColor(.white.opacity(0.92))
                        .multilineTextAlignment(.center).padding(.horizontal, 24)
                    Button("出战！") { entrance = nil }
                        .padding(.horizontal, 30).padding(.vertical, 10)
                        .background(Color.yellow).foregroundColor(.orange)
                        .font(.headline).cornerRadius(14)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black.opacity(0.82))
                .onAppear {
                    entranceScale = 0.2
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.45)) {
                        entranceScale = 1.15
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        withAnimation(.easeOut(duration: 0.3)) { entranceScale = 1.0 }
                    }
                }
            }
        }
    }
    func charRow(_ def: CharDef) -> some View {
        let owned = store.ownsChar(def.id)
        let permanent = store.data.unlockedChars.contains(def.id)
        let frags = store.data.fragments[def.id] ?? 0
        let isCurrent = store.data.currentChar == def.id
        return HStack(spacing: 12) {
            CharModelView(def: def, stage: store.stageOf(def.id))
            VStack(alignment: .leading, spacing: 3) {
                Text("\(def.name) · \(def.tier) · \(stageName(store.stageOf(def.id)))").font(.headline).foregroundColor(.white)
                Text("技能【\(def.skill)】\(def.skillDesc)")
                    .font(.caption).foregroundColor(.white.opacity(0.9))
                Text("攻击 x\(String(format: "%.2f", def.atkMul)) · 血量 x\(String(format: "%.2f", def.hpMul)) · 移速 x\(String(format: "%.2f", def.speedMul))")
                    .font(.caption2).foregroundColor(.yellow.opacity(0.95))
                Text(permanent ? "✅ 已永久解锁" : owned ? "⏳ 体验卡生效中" :
                     "🧩 碎片 \(frags)/\(def.fragNeed) · \(def.source)\(def.price > 0 ? " · 打赏 ¥\(def.price)" : "")")
                    .font(.caption2).foregroundColor(.white.opacity(0.85))
            }
            Spacer()
            VStack(spacing: 6) {
                if owned {
                    Button(isCurrent ? "出战中" : "出战") { equip(def) }
                        .disabled(isCurrent)
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(isCurrent ? Color.yellow : Color.white)
                        .foregroundColor(.orange).cornerRadius(12)
                }
                if !permanent && def.fragNeed > 0 && frags >= def.fragNeed {
                    Button("碎片解锁") {
                        store.data.fragments[def.id] = frags - def.fragNeed
                        unlock(def)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(Color.yellow).foregroundColor(.orange).cornerRadius(12)
                }
                if owned && store.stageOf(def.id) < 5 {
                    let c = stageCost(store.stageOf(def.id))
                    Button("升\(stageName(store.stageOf(def.id) + 1))") {
                        if store.data.wood >= c.wood && store.data.stone >= c.stone &&
                           store.data.food >= c.food && store.data.gems >= c.gems {
                            store.data.wood -= c.wood; store.data.stone -= c.stone
                            store.data.food -= c.food; store.data.gems -= c.gems
                            store.data.charStage[def.id] = store.stageOf(def.id) + 1
                            store.toast = "🌟 \(def.name) 升至 \(stageName(store.stageOf(def.id)))！数值与技能特效提升"
                            if store.data.currentChar == def.id { equip(def) }
                            entrance = def
                            store.save()
                        } else {
                            store.toast = "材料不足：需 🪵\(c.wood) 🪨\(c.stone) 🍖\(c.food) 💎\(c.gems)"
                        }
                    }
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(Color.purple.opacity(0.9)).foregroundColor(.white).cornerRadius(12)
                }
                if !permanent && def.price > 0 {
                    Button("¥\(def.price) 解锁") {
                        store.toast = "先在「作者」页扫码打赏 ¥\(def.price)，再点确认"
                        unlock(def)
                    }
                    .padding(.horizontal, 14).padding(.vertical, 7)
                    .background(Color.pink.opacity(0.9)).foregroundColor(.white).cornerRadius(12)
                }
            }
        }
        .padding(12).background(Color.white.opacity(0.2)).cornerRadius(16)
    }
    func equip(_ def: CharDef) {
        store.data.currentChar = def.id
        store.maxHp = Int(Double(100 + store.level * 10) * def.hpMul * store.stageMul(def.id))
        store.hp = store.maxHp
        if let scene = scene, let player = scene.player {
            player.removeAllChildren()
            let l = SKLabelNode(text: def.emoji)
            l.fontSize = 62
            l.verticalAlignmentMode = .center
            l.horizontalAlignmentMode = .center
            player.addChild(l)
        }
        store.toast = "\(def.emoji) \(def.name) 出战！"
        store.save()
    }
    func unlock(_ def: CharDef) {
        if !store.data.unlockedChars.contains(def.id) {
            store.data.unlockedChars.append(def.id)
        }
        equip(def)
        entrance = def
        store.save()
    }
    func activityRow(_ id: Int, _ title: String, _ cur: Int, _ goal: Int,
                     _ reward: String, action: @escaping () -> Void) -> some View {
        let done = cur >= goal
        let claimed = store.data.activityClaimed.contains(id)
        return HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).foregroundColor(.white).font(.subheadline.bold())
                Text("进度 \(min(cur, goal))/\(goal) · 奖励：\(reward)")
                    .font(.caption).foregroundColor(.white.opacity(0.88))
            }
            Spacer()
            Button(claimed ? "已领取" : "领取") {
                action()
                store.data.activityClaimed.append(id)
                store.toast = "🎉 活动奖励：\(reward)"
                store.save()
            }
            .disabled(!done || claimed)
            .padding(.horizontal, 14).padding(.vertical, 7)
            .background(done && !claimed ? Color.yellow : Color.white.opacity(0.35))
            .foregroundColor(.orange).cornerRadius(12)
        }
        .padding(12).background(Color.white.opacity(0.15)).cornerRadius(16)
    }
}


func entranceEffect(_ id: String) -> String {
    switch id {
    case "archer": return "🏹 🌙 ✨ 🏹 🌙 ✨ 🏹"
    case "miner": return "⛏️ 💥 🪨 💥 ⛏️"
    case "mage": return "☄️ ✨ 🌌 ✨ ☄️"
    case "knight": return "🛡️ ☀️ ✨ ☀️ 🛡️"
    case "cat": return "🐱 🐾 ✨ 🐾 🐱"
    case "ninja": return "🥷 🌀 🌑 🌀 🥷"
    case "dragon": return "🔥 🐉 🔥 🐉 🔥"
    case "king": return "👑 🍊 🌟 🍊 👑 🌟 🍊 👑"
    case "fisher": return "🎣 🌊 🐟 🌊 🎣"
    case "blacksmith": return "🔨 🔥 ⚒️ 🔥 🔨"
    case "healer": return "⛪ ☀️ ✨ ☀️ ⛪"
    case "pirate": return "🏴‍☠️ 💣 🌊 💣 🏴‍☠️"
    case "witch": return "🧹 🟣 🌫️ 🟣 🧹"
    case "berserker": return "🪓 🩸 🔥 🩸 🪓"
    case "ranger": return "🍃 💨 🏹 💨 🍃"
    case "paladin": return "⚔️ ☀️ 👼 ☀️ ⚔️"
    case "frostqueen": return "❄️ 👑 🌨️ 👑 ❄️"
    case "phoenix": return "🔥 🦅 🌟 🦅 🔥"
    default: return "🍊 ✨ 🌿 ✨ 🍊"
    }
}
func entranceQuote(_ id: String) -> String {
    switch id {
    case "archer": return "「箭之所指，无人能逃。」"
    case "miner": return "「山挡在我面前，我就把山劈开。」"
    case "mage": return "「星辰为我引路，陨石为我开道。」"
    case "knight": return "「我的盾之后，是整个王国。」"
    case "cat": return "「喵——别小看猫的九条命。」"
    case "ninja": return "「你看到的我，只是影子。」"
    case "dragon": return "「龙息所至，皆为灰烬。」"
    case "king": return "「天命不在天，在我手中。」"
    case "fisher": return "「大海的馈赠，够养活一个王国。」"
    case "blacksmith": return "「好剑，是一锤一锤敲出来的。」"
    case "healer": return "「愿圣光照亮每一个角落。」"
    case "pirate": return "「宝藏在哪里，我的炮就指向哪里！」"
    case "witch": return "「小心我的毒雾，小可爱。」"
    case "berserker": return "「血越少，我越强！」"
    case "ranger": return "「风过之处，箭已到达。」"
    case "paladin": return "「审判降临，邪恶退散。」"
    case "frostqueen": return "「冰封王座，只属于我。」"
    case "phoenix": return "「浴火重生，永不熄灭。」"
    default: return "「从一颗种子开始，种出一个王国。」"
    }
}


func stageName(_ stage: Int) -> String {
    ["", "一段式", "二段式", "三段式", "四段式", "满段·神式"][min(max(stage, 1), 5)]
}
func stageAura(_ stage: Int) -> String {
    ["", "", "✨", "✨🔥", "🌟🔥✨", "👑🌟🍊🌟👑"][min(max(stage, 1), 5)]
}
func stageCost(_ stage: Int) -> (wood: Int, stone: Int, food: Int, gems: Int) {
    switch stage {
    case 1: return (30, 15, 20, 0)
    case 2: return (60, 35, 40, 3)
    case 3: return (100, 60, 70, 8)
    default: return (160, 100, 120, 20)
    }
}
// 角色建模：本体 + 武器 + 光环分层组合，段位越高光环越华丽
struct CharModelView: View {
    var def: CharDef
    var stage: Int
    var body: some View {
        ZStack {
            if stage >= 5 {
                Circle().fill(RadialGradient(colors: [Color.yellow.opacity(0.85), Color.clear],
                                             center: .center, startRadius: 4, endRadius: 46))
                    .frame(width: 92, height: 92)
            } else if stage >= 3 {
                Circle().fill(RadialGradient(colors: [Color.orange.opacity(0.6), Color.clear],
                                             center: .center, startRadius: 4, endRadius: 40))
                    .frame(width: 80, height: 80)
            }
            Text(def.emoji).font(.system(size: 46))
                .shadow(color: stage >= 5 ? .yellow : .black.opacity(0.3),
                        radius: stage >= 5 ? 10 : 3)
            if !stageAura(stage).isEmpty {
                Text(stageAura(stage)).font(.caption)
                    .offset(y: -34)
            }
            Text(String(repeating: "★", count: stage) +
                 String(repeating: "☆", count: 5 - stage))
                .font(.caption2).foregroundColor(.yellow)
                .offset(y: 36)
        }
        .frame(width: 84, height: 84)
    }
}

struct ProfilePanel: View {
    @ObservedObject var store: GameStore
    @State var editingName = ""
    @State var editingSign = ""
    let avatars = ["🍊", "🧑‍🌾", "🏹", "🧙", "🛡️", "🐱", "🥷", "🐉", "👑", "🦅", "⚔️", "🍃"]
    let titles = ["拓荒者", "部落征服者", "地牢探险家", "王国缔造者", "混沌橙皇", "最强王者"]
    var displayName: String { store.data.nickname.isEmpty ? store.user : store.data.nickname }
    var body: some View {
        VStack(spacing: 14) {
            // 头像 + 名称 + 段位（王者主页风）
            HStack(spacing: 16) {
                ZStack {
                    Circle().fill(LinearGradient(colors: [.yellow, .orange],
                                                 startPoint: .top, endPoint: .bottom))
                        .frame(width: 92, height: 92)
                    Circle().stroke(Color.yellow, lineWidth: 4).frame(width: 92, height: 92)
                    Text(store.data.avatar).font(.system(size: 52))
                    Text(store.rankTitle).font(.caption2.bold()).foregroundColor(.white)
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(Color.purple).cornerRadius(8)
                        .offset(y: 48)
                }
                VStack(alignment: .leading, spacing: 5) {
                    Text(displayName).font(.title2.bold()).foregroundColor(.white)
                    Text("称号：\(store.data.title) · Lv.\(store.level)")
                        .font(.subheadline).foregroundColor(.yellow)
                    Text("战力 \(store.power) · \(store.kingdomTitle) · 家园 Lv.\(store.data.homeLv)")
                        .font(.footnote).foregroundColor(.white.opacity(0.92))
                    Text("「\(store.data.signature)」")
                        .font(.footnote).italic().foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                // 本命角色展示
                VStack(spacing: 2) {
                    CharModelView(def: store.currentCharDef,
                                  stage: store.stageOf(store.data.currentChar))
                    Text("本命：\(store.currentCharDef.name)")
                        .font(.caption2).foregroundColor(.yellow)
                }
            }
            // 战绩
            HStack(spacing: 10) {
                statBox("⚔️ 击杀", "\(store.data.kills)")
                statBox("🏰 部落胜场", "\(store.data.tribeWins)")
                statBox("🌀 地牢最深", "\(store.data.dungeonBest) 房")
                statBox("🦸 角色", "\(store.data.unlockedChars.count)/18")
                statBox("📜 主线", "\(store.data.quest)/10 章")
            }
            // 修改头像
            VStack(alignment: .leading, spacing: 8) {
                Text("更换头像").font(.headline).foregroundColor(.white)
                HStack(spacing: 10) {
                    ForEach(avatars, id: \.self) { a in
                        Button(a) {
                            store.data.avatar = a
                            store.toast = "头像已更换"
                            store.save()
                        }
                        .font(.title2)
                        .padding(6)
                        .background(store.data.avatar == a ? Color.yellow : Color.white.opacity(0.2))
                        .cornerRadius(12)
                    }
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
            // 修改名称/签名/称号
            HStack(spacing: 10) {
                TextField("新名称", text: $editingName)
                    .padding(10).background(Color.white.opacity(0.92)).cornerRadius(12)
                Button("改名") {
                    if !editingName.isEmpty {
                        store.data.nickname = editingName
                        store.toast = "名称已改为 \(editingName)"
                        store.save()
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(Color.yellow).foregroundColor(.orange).cornerRadius(12)
            }
            HStack(spacing: 10) {
                TextField("个性签名", text: $editingSign)
                    .padding(10).background(Color.white.opacity(0.92)).cornerRadius(12)
                Button("保存签名") {
                    if !editingSign.isEmpty {
                        store.data.signature = editingSign
                        store.save()
                    }
                }
                .padding(.horizontal, 16).padding(.vertical, 10)
                .background(Color.yellow).foregroundColor(.orange).cornerRadius(12)
            }
            VStack(alignment: .leading, spacing: 8) {
                Text("佩戴称号").font(.headline).foregroundColor(.white)
                HStack(spacing: 8) {
                    ForEach(titles, id: \.self) { t in
                        Button(t) {
                            store.data.title = t
                            store.save()
                        }
                        .font(.caption.bold())
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(store.data.title == t ? Color.yellow : Color.white.opacity(0.2))
                        .foregroundColor(store.data.title == t ? .orange : .white)
                        .cornerRadius(10)
                    }
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
            // 成就徽章
            HStack(spacing: 8) {
                badge("🏅 首杀", store.data.kills >= 1)
                badge("🏅 部落克星", store.data.tribeWins >= 1)
                badge("🏅 地牢勇士", store.data.dungeonBest >= 3)
                badge("🏅 建国者", store.data.homeLv >= 6)
                badge("🏅 全角色", store.data.unlockedChars.count >= 18)
            }
        }
    }
    func statBox(_ title: String, _ value: String) -> some View {
        VStack(spacing: 3) {
            Text(value).font(.headline).foregroundColor(.yellow)
            Text(title).font(.caption2).foregroundColor(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity).padding(.vertical, 10)
        .background(Color.white.opacity(0.18)).cornerRadius(14)
    }
    func badge(_ t: String, _ got: Bool) -> some View {
        Text(t).font(.caption.bold())
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(got ? Color.yellow : Color.white.opacity(0.15))
            .foregroundColor(got ? .orange : .white.opacity(0.6))
            .cornerRadius(10)
    }
}

struct TutorialView: View {
    @ObservedObject var store: GameStore
    @State var step = 0
    let steps: [(String, String, String)] = [
        ("🍊", "欢迎来到暖橙王国！", "你漂流到暖橙大陆，要从一座营地开始，建造属于自己的王国。跟着教程走一遍，奖励 200 金币。"),
        ("🕹️", "左手摇杆移动", "左下角是虚拟摇杆，拖动它控制角色走动。镜头会跟随你，整个大世界都能自由探索。"),
        ("⚔️", "右手按键战斗", "右下角三个键：⚔️攻击（打敌人/砍树挖矿都用它）、💨闪避（翻滚带无敌帧，躲毒液弹）、🍊技能（耗1钻石放角色大招）。"),
        ("🌲", "采集资源", "走到🌲树/🪨石头/🍊橙子旁边按攻击，获得木材、石料、食物。建造和升段都要材料。"),
        ("🏗️", "建造家园", "点左侧🏗️建造，升级家园：营地→家园→村落→部落→城邦→👑王国。还能建民居、农田、箭塔等建筑。"),
        ("🛡️", "招募军队", "点左侧🛡️军队招募士兵，他们会自动跟随并帮你打敌人。军队越强，战力越高。"),
        ("⚔️🏰", "攻打部落", "地图上有黑石、毒雾、血狼三大部落。带兵去攻打，攻陷得800金币+10钻石。注意通缉星级，追兵会来抓你！"),
        ("🌀", "地牢闯关", "走到地图左下🌀地牢入口自动进入，一间房一间房清空敌人，掉细胞🧬和法师碎片。"),
        ("🦸", "角色系统", "点左侧🦸角色：18个角色，碎片/打赏解锁，各有技能。刷材料升段，一段式→满段神式，特效越来越华丽。"),
        ("👤", "个人主页", "点左侧👤主页换头像、改名字、佩戴称号，看段位和战绩。"),
        ("📜", "跟着主线走", "顶部黄色任务条是当前主线，点左侧📜任务领取奖励。祝你建国成功！"),
    ]
    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            VStack(spacing: 16) {
                Text(steps[step].0).font(.system(size: 72))
                Text(steps[step].1).font(.title.bold()).foregroundColor(.white)
                Text(steps[step].2)
                    .foregroundColor(.white.opacity(0.92))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 30)
                HStack(spacing: 6) {
                    ForEach(0..<steps.count, id: \.self) { i in
                        Circle().fill(i == step ? Color.yellow : Color.white.opacity(0.35))
                            .frame(width: 8, height: 8)
                    }
                }
                HStack(spacing: 16) {
                    Button("跳过教程") { finish() }
                        .foregroundColor(.white.opacity(0.85))
                    Button(step == steps.count - 1 ? "开始游戏 🎉" : "下一步 →") {
                        if step == steps.count - 1 { finish() } else { step += 1 }
                    }
                    .padding(.horizontal, 30).padding(.vertical, 12)
                    .background(Color.yellow).foregroundColor(.orange)
                    .font(.headline).cornerRadius(14)
                }
            }
            .padding(28)
            .frame(width: 560)
            .background(LinearGradient(colors: [Color.orange.opacity(0.97), Color.purple.opacity(0.95)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing))
            .cornerRadius(24)
        }
    }
    func finish() {
        store.data.tutorialDone = true
        store.earn(200)
        store.toast = "🎉 教程完成，金币 +200，开始建国！"
        store.save()
    }
}

struct ShopPanel: View {
    @ObservedObject var store: GameStore
    var body: some View {
        VStack(spacing: 10) {
            Text("🪙 \(store.data.coins) · 💎 \(store.data.gems) · 🧬 \(store.data.cells) · 🪵 \(store.data.wood) 🪨 \(store.data.stone) 🍖 \(store.data.food)")
                .font(.footnote.bold()).foregroundColor(.yellow)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("📦 资源补给").font(.headline).foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            item("🪵 木材 x50", "建造/升段材料", "🪙200") { buy(coins: 200) { store.data.wood += 50 } }
            item("🪨 石料 x50", "建造/科技材料", "🪙250") { buy(coins: 250) { store.data.stone += 50 } }
            item("🍖 食物 x50", "招募士兵/升段", "🪙200") { buy(coins: 200) { store.data.food += 50 } }
            item("💎 钻石 x10", "放技能/升段", "🪙800") { buy(coins: 800) { store.data.gems += 10 } }
            item("🧬 细胞 x20", "地牢稀有材料", "💎15") { buy(gems: 15) { store.data.cells += 20 } }
            item("❤️ 生命药水", "立即回满血量", "🪙100") {
                buy(coins: 100) { store.hp = store.maxHp }
            }
            Text("🧩 角色碎片").font(.headline).foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            item("🧩 随机免费角色碎片 x10", "猎手/矿工/法师/骑士随机", "🪙600") {
                buy(coins: 600) {
                    let ids = ["archer", "miner", "mage", "knight"]
                    for _ in 0..<10 { store.data.fragments[ids.randomElement() ?? "archer", default: 0] += 1 }
                }
            }
            item("🧩 氪金角色碎片 x5", "灵猫/忍者/龙骑士/橙皇随机", "💎30") {
                buy(gems: 30) {
                    let ids = ["cat", "ninja", "dragon", "king"]
                    for _ in 0..<5 { store.data.fragments[ids.randomElement() ?? "cat", default: 0] += 1 }
                }
            }
            Text("🎫 体验卡 / 特权").font(.headline).foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            item("🐱 九命灵猫 1天体验卡", "先体验再决定", "🪙500") {
                buy(coins: 500) {
                    store.data.trialUntil["cat"] = Date().timeIntervalSince1970 + 86400
                }
            }
            item("🥷 影橘忍皇 1天体验卡", "影分身千刃斩", "💎20") {
                buy(gems: 20) {
                    store.data.trialUntil["ninja"] = Date().timeIntervalSince1970 + 86400
                }
            }
            item("🌟 黄金橙树", "金币收益+50%（打赏¥30）", "¥30") {
                store.data.goldenTree = true
                store.toast = "🌟 黄金橙树已解锁（请在作者页扫码打赏）"
                store.save()
            }
            item("👑 王国月卡", "立即💎+30（打赏¥18）", "¥18") {
                store.data.gems += 30
                store.toast = "👑 月卡生效 💎+30（请在作者页扫码打赏）"
                store.save()
            }
            Text("氪金角色在🦸角色页购买（¥3~¥18）；商城打赏项为诚信解锁，扫码在❤️作者页。")
                .font(.caption).foregroundColor(.white.opacity(0.85))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    func item(_ name: String, _ desc: String, _ price: String, action: @escaping () -> Void) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(name).font(.headline).foregroundColor(.white)
                Text(desc).font(.footnote).foregroundColor(.white.opacity(0.88))
            }
            Spacer()
            Button(price, action: action)
                .padding(.horizontal, 16).padding(.vertical, 8)
                .background(Color.yellow).foregroundColor(.orange)
                .font(.headline).cornerRadius(12)
        }
        .padding(12).background(Color.white.opacity(0.2)).cornerRadius(16)
    }
    func buy(coins: Int = 0, gems: Int = 0, grant: () -> Void) {
        if store.data.coins >= coins && store.data.gems >= gems {
            store.data.coins -= coins
            store.data.gems -= gems
            grant()
            store.toast = "🛒 购买成功！"
            store.save()
        } else {
            store.toast = "货币不足，去打怪/做任务赚"
        }
    }
}

func todayString() -> String {
    let f = DateFormatter()
    f.dateFormat = "yyyy-MM-dd"
    return f.string(from: Date())
}
func yesterdayString() -> String {
    let f = DateFormatter()
    f.dateFormat = "yyyy-MM-dd"
    return f.string(from: Date().addingTimeInterval(-86400))
}

struct DailyRewardView: View {
    @ObservedObject var store: GameStore
    @State var claimedText = ""
    let weekRewards = ["🪙300", "💎5", "🪵🪨各30", "🪙600", "💎10", "🧩碎片x3", "🎁大礼包"]
    var nextStreak: Int {
        store.data.lastLoginDay == yesterdayString() ? store.data.loginStreak + 1 : 1
    }
    var body: some View {
        ZStack {
            Color.black.opacity(0.72).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("🎁").font(.system(size: 64))
                Text("每日登录奖励").font(.title.bold()).foregroundColor(.white)
                Text("连续登录第 \(nextStreak) 天 · 每天随机获得 1 片免费角色碎片")
                    .foregroundColor(.yellow).font(.subheadline)
                HStack(spacing: 8) {
                    ForEach(0..<7, id: \.self) { i in
                        VStack(spacing: 4) {
                            Text("第\(i + 1)天").font(.caption2).foregroundColor(.white.opacity(0.85))
                            Text(weekRewards[i]).font(.caption.bold())
                                .foregroundColor(i + 1 == (nextStreak - 1) % 7 + 1 ? .orange : .white)
                        }
                        .padding(.vertical, 10).padding(.horizontal, 6)
                        .background(i + 1 == (nextStreak - 1) % 7 + 1 ? Color.yellow : Color.white.opacity(0.2))
                        .cornerRadius(12)
                    }
                }
                if claimedText.isEmpty {
                    Button("领取今日奖励 🎉") { claim() }
                        .padding(.horizontal, 34).padding(.vertical, 13)
                        .background(Color.yellow).foregroundColor(.orange)
                        .font(.headline).cornerRadius(14)
                } else {
                    Text(claimedText)
                        .foregroundColor(.white).multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                    Button("开始游戏") {
                        store.data.lastLoginDay = todayString()
                        store.save()
                    }
                    .padding(.horizontal, 34).padding(.vertical, 13)
                    .background(Color.yellow).foregroundColor(.orange)
                    .font(.headline).cornerRadius(14)
                }
            }
            .padding(28)
            .frame(width: 600)
            .background(LinearGradient(colors: [Color.orange.opacity(0.97), Color.purple.opacity(0.95)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing))
            .cornerRadius(24)
        }
    }
    func claim() {
        store.data.loginStreak = nextStreak
        // 每天随机 1 片免费角色碎片
        let freeChars = charDefs.filter { $0.price == 0 && $0.fragNeed > 0 }
        let pick = freeChars.randomElement() ?? charDefs[1]
        store.data.fragments[pick.id, default: 0] += 1
        var extra = ""
        switch (nextStreak - 1) % 7 + 1 {
        case 1: store.earn(300); extra = "🪙 金币 +300"
        case 2: store.data.gems += 5; extra = "💎 钻石 +5"
        case 3: store.data.wood += 30; store.data.stone += 30; extra = "🪵 木材 +30，🪨 石料 +30"
        case 4: store.earn(600); extra = "🪙 金币 +600"
        case 5: store.data.gems += 10; extra = "💎 钻石 +10"
        case 6:
            for _ in 0..<3 {
                let c = freeChars.randomElement() ?? charDefs[1]
                store.data.fragments[c.id, default: 0] += 1
            }
            extra = "🧩 额外随机碎片 x3"
        default:
            store.earn(1000); store.data.gems += 15
            extra = "🎁 大礼包：🪙 金币 +1000，💎 钻石 +15"
        }
        claimedText = "🧩 获得【\(pick.name)】碎片 1 片（\(store.data.fragments[pick.id] ?? 0)/\(pick.fragNeed)）\n\(extra)"
        store.save()
    }
}

struct SeasonPanel: View {
    @ObservedObject var store: GameStore
    @State var choosingTier: Int? = nil
    var seasonLevel: Int { min(store.data.seasonPoints / 100 + 1, 20) }
    var body: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("S1 · 霜雪王座").font(.headline).foregroundColor(.white)
                    Text("赛季等级 \(seasonLevel)/20 · 赛季积分 \(store.data.seasonPoints)（击杀+10，地牢清房+30）")
                        .font(.footnote).foregroundColor(.white.opacity(0.9))
                    ProgressView(value: Double(min(store.data.seasonPoints % 100, 100)), total: 100)
                        .tint(.yellow)
                }
                Spacer()
                if store.data.seasonPremium {
                    Text("👑 付费版已开通").foregroundColor(.yellow).bold()
                } else {
                    Button("开通付费版 ¥18") {
                        store.data.seasonPremium = true
                        store.toast = "👑 赛季手册付费版开通！（请在作者页扫码打赏¥18）"
                        store.save()
                    }
                    .padding(.horizontal, 16).padding(.vertical, 10)
                    .background(Color.yellow).foregroundColor(.orange)
                    .font(.headline).cornerRadius(14)
                }
            }
            Text("免费版每级得自选角色碎片；付费版额外得钻石/碎片，满级解锁赛季专属角色 ❄️霜雪女王·艾莎琳（绝版）")
                .font(.caption).foregroundColor(.white.opacity(0.9))
                .frame(maxWidth: .infinity, alignment: .leading)
            if let tier = choosingTier {
                Text("选择要获得碎片的角色（第\(tier)级免费奖励）：")
                    .font(.subheadline.bold()).foregroundColor(.yellow)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(charDefs.filter { $0.fragNeed < 900 && $0.fragNeed > 0 }) { def in
                            Button("\(def.emoji) \(def.name)") {
                                store.data.fragments[def.id, default: 0] += 2
                                store.data.seasonClaimedFree.append(tier)
                                choosingTier = nil
                                store.toast = "🧩 【\(def.name)】碎片 +2"
                                store.save()
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 10).padding(.vertical, 8)
                            .background(Color.white).foregroundColor(.orange).cornerRadius(12)
                        }
                    }
                }
            }
            ForEach(1...20, id: \.self) { tier in
                tierRow(tier)
            }
        }
    }
    func tierRow(_ tier: Int) -> some View {
        let unlocked = seasonLevel >= tier
        let freeClaimed = store.data.seasonClaimedFree.contains(tier)
        let premClaimed = store.data.seasonClaimedPremium.contains(tier)
        return HStack(spacing: 10) {
            Text("\(tier)").font(.headline).foregroundColor(.white)
                .frame(width: 34, height: 34)
                .background(unlocked ? Color.orange : Color.white.opacity(0.25))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("免费：自选角色碎片 x2").font(.footnote).foregroundColor(.white)
                Text(tier == 20 ? "付费：❄️ 赛季专属角色【霜雪女王·艾莎琳】"
                     : "付费：💎 钻石 x\(tier) + 🪙 金币 x\(tier * 100)")
                    .font(.footnote).foregroundColor(.yellow)
            }
            Spacer()
            Button(freeClaimed ? "已领" : "领免费") { choosingTier = tier }
                .disabled(!unlocked || freeClaimed)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(unlocked && !freeClaimed ? Color.white : Color.white.opacity(0.3))
                .foregroundColor(.orange).cornerRadius(12)
            Button(premClaimed ? "已领" : "领付费") { claimPremium(tier) }
                .disabled(!unlocked || premClaimed || !store.data.seasonPremium)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(unlocked && !premClaimed && store.data.seasonPremium ? Color.yellow : Color.white.opacity(0.3))
                .foregroundColor(.orange).cornerRadius(12)
        }
        .padding(10).background(Color.white.opacity(0.15)).cornerRadius(14)
    }
    func claimPremium(_ tier: Int) {
        if tier == 20 {
            if !store.data.unlockedChars.contains("frostqueen") {
                store.data.unlockedChars.append("frostqueen")
            }
            store.toast = "❄️👑 赛季专属角色【霜雪女王·艾莎琳】解锁！去角色页出战"
        } else {
            store.data.gems += tier
            store.earn(tier * 100)
            store.toast = "💎 +\(tier)，🪙 +\(tier * 100)"
        }
        store.data.seasonClaimedPremium.append(tier)
        store.save()
    }
}

struct FeedbackView: View {
    @ObservedObject var store: GameStore
    @State var type = "Bug反馈"
    @State var content = ""
    @State var submitted = ""
    let types = ["Bug反馈", "改进建议", "角色建议", "充值问题", "其他"]
    var body: some View {
        VStack(spacing: 12) {
            Text("📞 联系作者").font(.headline).foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 10) {
                contactButton("💬 微信 zhaopengfei6969", "zhaopengfei6969")
                contactButton("🐧 QQ 3581865845", "3581865845")
                contactButton("🐙 GitHub zpf0523", "zpf0523")
            }
            Text("🐛 Bug反馈 / 改进建议").font(.headline).foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                ForEach(types, id: \.self) { t in
                    Button(t) { type = t }
                        .font(.caption.bold())
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(type == t ? Color.yellow : Color.white.opacity(0.2))
                        .foregroundColor(type == t ? .orange : .white)
                        .cornerRadius(10)
                }
            }
            TextEditor(text: $content)
                .frame(height: 80)
                .padding(8)
                .background(Color.white.opacity(0.92))
                .cornerRadius(12)
            if !submitted.isEmpty {
                Text(submitted).font(.footnote).foregroundColor(.yellow)
                    .multilineTextAlignment(.center)
            }
            Button("提交反馈（自动复制，去微信发给作者）") {
                guard !content.isEmpty else {
                    submitted = "先写一下遇到的问题或建议"
                    return
                }
                let text = "【暖橙王国\(type)】玩家：\(store.user) Lv.\(store.level) \(store.rankTitle)\n\(content)"
                UIPasteboard.general.string = text
                var saved = UserDefaults.standard.stringArray(forKey: "ok_feedbacks") ?? []
                saved.append(text)
                UserDefaults.standard.set(saved, forKey: "ok_feedbacks")
                submitted = "✅ 已提交并复制到剪贴板！打开微信添加 zhaopengfei6969，粘贴发送即可，作者会认真看每一条。"
                content = ""
            }
            .padding(.horizontal, 20).padding(.vertical, 11)
            .background(Color.yellow).foregroundColor(.orange)
            .font(.headline).cornerRadius(14)
            Text("反馈会附带你的等级和段位，方便作者定位问题。打赏后记得微信告诉作者开通了什么。")
                .font(.caption).foregroundColor(.white.opacity(0.85))
        }
        .padding(14)
        .background(Color.white.opacity(0.15))
        .cornerRadius(16)
    }
    func contactButton(_ label: String, _ copy: String) -> some View {
        Button(label) {
            UIPasteboard.general.string = copy
            store.toast = "已复制：\(copy)"
        }
        .font(.caption.bold())
        .padding(.horizontal, 12).padding(.vertical, 9)
        .background(Color.white).foregroundColor(.orange).cornerRadius(12)
    }
}
