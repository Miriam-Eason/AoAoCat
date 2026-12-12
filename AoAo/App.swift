import AppKit

@main
@MainActor
final class App: NSObject, NSApplicationDelegate, NSMenuDelegate {
    static func main() {
        let application = NSApplication.shared
        let delegate = App()
        application.delegate = delegate
        withExtendedLifetime(delegate) { application.run() }
    }

    private let panel = NSPanel(contentRect:.zero,styleMask:[.borderless,.nonactivatingPanel],
                                backing:.buffered,defer:false)
    private let pet = PetView(frame:.zero)
    private let defaults = UserDefaults.standard
    private let sizes = [64,96,128,160,200,256]
    private var item: NSStatusItem!
    private var timer: Timer?

    private let bed = NSPanel(contentRect:.zero,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
    private let cushion = BedView(frame:.zero)
    private let voice = Voice()
    private var carrying = false
    private var wasReturning = false
    private var nextLook = 8.0
    private var lastLook = Activity.hug
    private var previous = 0.0
    private var delay = 16.0
    private var still = 0.0
    private var pointer = CGPoint.zero
    private var bedEnabled:Bool { !defaults.bool(forKey:"noBed") }
    private var mode:Int { defaults.integer(forKey:"mode") }
    private var resting:Bool { pet.activity == .sleeping || pet.activity == .settling }
    private var area:CGRect { (panel.screen ?? NSScreen.main!).visibleFrame }

    private func prepareBed() {
        bed.backgroundColor = .clear
        bed.isOpaque = false
        bed.hidesOnDeactivate = false
        bed.hasShadow = false
        bed.level = .floating
        bed.collectionBehavior = panel.collectionBehavior
        bed.contentView = cushion
        cushion.image = Artwork.image("bed")
        cushion.imageScaling = .scaleAxesIndependently
        cushion.willDrag = { [weak self] in
            guard let self else { return }
            let p = self.panel.frame.origin
            self.carrying = hypot(p.x-self.home.x,p.y-self.home.y) < self.panel.frame.width*0.22
            self.wasReturning = self.pet.returningHome
            if self.wasReturning { self.pet.change(.idle) }
            if self.carrying && self.pet.activity == .walking { self.pet.change(.idle) }
        }
        cushion.didDrag = { [weak self] in
            guard let self, self.carrying else { return }
            self.panel.setFrameOrigin(self.home)
        }
        cushion.moved = { [weak self] in
            guard let self else { return }
            self.placeBed(at:self.bed.frame.origin)
            if self.carrying { self.panel.setFrameOrigin(self.home); self.place() }
            if self.wasReturning { self.goSleep(self.pet.sleepStyle) }
            self.carrying = false
            self.wasReturning = false
            self.panel.orderFrontRegardless()
        }
        cushion.menuAction = { [weak self] e in
            guard let self else { return }
            NSMenu.popUpContextMenu(self.makeMenu(),with:e,for:self.cushion)
        }
        placeBed()
    }

    private func placeBed(at dropped:CGPoint? = nil) {
        let side = panel.frame.width
        let saved = defaults.string(forKey:"bedOrigin").map(NSPointFromString)
        let p = dropped ?? saved ?? CGPoint(x:panel.frame.midX-side*0.70,y:panel.frame.minY-side*0.14)
        let size = CGSize(width:side*1.4,height:side*1.4/3)
        let region = NSScreen.screens.first(where:{$0.frame.contains(p)})?.visibleFrame ?? area
        let origin = CGPoint(x:max(region.minX,min(region.maxX-size.width,p.x)),
                             y:max(region.minY,min(region.maxY-side*1.14,p.y)))
        bed.setFrame(CGRect(origin:origin,size:size),display:true)
        defaults.set(NSStringFromPoint(origin),forKey:"bedOrigin")
    }

    private var home:CGPoint {
        CGPoint(x:bed.frame.midX-panel.frame.width/2,y:bed.frame.minY+panel.frame.height*0.14)
    }
    private func goSleep(_ style: SleepStyle? = nil) {
        pet.sleepStyle = style ?? SleepStyle.allCases.randomElement()!
        delay = Double.random(in:60...160)
        if bedEnabled && bed.screen == panel.screen { pet.walk(to:home,home:true) }
        else { pet.change(.settling) }
    }
    private func stroll(toward target:CGPoint? = nil) {
        let side = panel.frame.width
        let here = panel.frame.origin
        let sign:CGFloat = (target?.x ?? area.midX) > panel.frame.midX ? 1 : -1
        let goal = target.map { $0.x-side*0.5-sign*side*0.95 } ?? (here.x+sign*side*1.7)
        let dx = min(side*3,max(-side*3,goal-here.x))
        let x = min(area.maxX-side,max(area.minX,here.x+dx))
        if abs(x-here.x) > side*0.3 { pet.walk(to:CGPoint(x:x,y:here.y)) }
        else { pet.change(.wash) }
    }

    private func decide() {
        delay = mode == 2 ? Double.random(in:10...24) : Double.random(in:24...52)
        let hour = Calendar.current.component(.hour,from:Date())
        if pet.activity == .sleeping {
            if mode != 3 { pet.change(.rising) }
            return
        }
        let chance = Int.random(in:0..<100)
        let sleepy = [0..<6,12..<14,22..<24].contains(where:{$0.contains(hour)})
        if mode == 3 || chance < (sleepy ? 60 : 12) {
            goSleep()
        } else if mode == 1 || chance < ((6..<9).contains(hour) ? 70 : 38) {
            pet.change(.wash)
        } else if still > 1.5 && area.contains(pointer) && (mode == 2 || chance < 82) {
            stroll(toward:pointer)
        } else { stroll() }
    }

    @objc private func act(_ sender:NSMenuItem) {
        if !panel.isVisible { show() }
        delay = 35
        switch sender.tag {
        case 0: stroll()
        case 1: pet.change(.wash)
        case 2: goSleep(.curled)
        case 3: pet.change(.rising)
        case 5: pet.change(.lounge)
        case 6: pet.change(.hug)
        case 7: goSleep(.paws)
        case 8: goSleep(.belly)
        default: pet.change(.pet)
        }
    }

    @objc private func chooseMode(_ sender:NSMenuItem) {
        defaults.set(sender.tag,forKey:"mode")
        delay = 25
        if mode == 3 { goSleep() }
        else if resting { pet.change(.rising) }
        else { pet.change(.idle) }
    }
    @objc private func toggleBed() {
        defaults.set(bedEnabled,forKey:"noBed")
        if bedEnabled && panel.isVisible {
            bed.order(.below,relativeTo:panel.windowNumber)
        } else { bed.orderOut(nil) }
    }
    @objc private func toggleSound() {
        defaults.set(!defaults.bool(forKey:"mute"),forKey:"mute")
        voice.stop()
    }

    private func choices(_ title:String,_ names:[String],_ selector:Selector,selected:Int = -1) -> NSMenuItem {
        let root = NSMenuItem(title:title,action:nil,keyEquivalent:"")
        let options = NSMenu()
        for (tag,name) in names.enumerated() {
            let option = options.addItem(withTitle:name,action:selector,keyEquivalent:"")
            option.target = self
            option.tag = tag
            if tag == selected { option.state = .on }
        }
        root.submenu = options
        return root
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenNone,.ignoresCycle]
        panel.acceptsMouseMovedEvents = true
        panel.isReleasedWhenClosed = false
        let stored = defaults.integer(forKey:"size")
        let side = CGFloat(sizes.contains(stored) ? stored : 128)
        let screen = NSScreen.main!.visibleFrame
        let origin = defaults.string(forKey:"origin").map(NSPointFromString)
            ?? CGPoint(x:screen.maxX-side-48,y:screen.minY+24)
        panel.setFrame(CGRect(origin:origin,size:CGSize(width:side,height:side)),display:false)
        panel.contentView = pet
        pet.prepare()
        pet.sound = { [weak self] name in
            guard let self, self.mode != 3 else { return }
            self.voice.play(name)
        }
        pet.interacted = { [weak self] in self?.delay = 32 }
        pet.moved = { [weak self] in self?.place() }
        pet.showMenu = { [weak self] event in
            guard let self else { return }
            NSMenu.popUpContextMenu(self.makeMenu(),with:event,for:self.pet)
        }
        place()
        prepareBed()
        if mode == 3 { delay = 2 }
        item = NSStatusBar.system.statusItem(withLength:NSStatusItem.squareLength)
        let icon = Artwork.image("face")
        icon.size = NSSize(width:20,height:20)
        item.button?.image = icon
        item.button?.toolTip = "AoAo"
        item.button?.setAccessibilityLabel("AoAo")
        item.menu = makeMenu()
        show()
        let center = NSWorkspace.shared.notificationCenter
        center.addObserver(self,selector:#selector(sleep),name:NSWorkspace.screensDidSleepNotification,object:nil)
        center.addObserver(self,selector:#selector(wake),name:NSWorkspace.screensDidWakeNotification,object:nil)
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) { pet.change(.idle); place(); placeBed() }

    private func place() {
        let f = panel.frame
        let center = CGPoint(x:f.midX,y:f.midY)
        guard let screen = NSScreen.screens.first(where:{$0.frame.contains(center)}) ?? NSScreen.main else { return }
        let area = screen.visibleFrame
        let point = CGPoint(x:max(area.minX,min(area.maxX-f.width,f.minX)),
                            y:max(area.minY,min(area.maxY-f.height,f.minY)))
        panel.setFrameOrigin(point)
        defaults.set(NSStringFromPoint(point),forKey:"origin")
    }

    private func show() {
        if bedEnabled { bed.orderFrontRegardless() }
        panel.orderFrontRegardless()
        wake()
    }
    @objc private func sleep() {
        timer?.invalidate()
        timer = nil
        voice.stop()
        pet.isPaused = true
    }
    @objc private func wake() {
        guard panel.isVisible, timer == nil else { return }
        pet.isPaused = false
        previous = ProcessInfo.processInfo.systemUptime
        scheduleTicks()
    }
    private var tickRate = 0
    private func scheduleTicks() {
        let rate = pet.activity == .walking ? 60 : (pet.activity == .sleeping || pet.activity == .idle ? 15 : 30)
        guard rate != tickRate || timer == nil else { return }
        tickRate = rate
        timer?.invalidate()
        let t = Timer(timeInterval:1.0/Double(rate),target:self,selector:#selector(track),userInfo:nil,repeats:true)
        RunLoop.main.add(t,forMode:.common)
        timer = t
    }
    @objc private func track() {
        scheduleTicks()
        let now = ProcessInfo.processInfo.systemUptime
        let dt = min(0.10,now-previous)
        previous = now
        let p = NSEvent.mouseLocation
        if hypot(pointer.x-p.x,pointer.y-p.y) > 4 { pointer = p; still = 0 } else { still += dt }
        pet.quiet = mode == 3
        if !cushion.held { pet.advance(dt) }
        pet.track(panel.convertPoint(fromScreen:p))
        if bed.isVisible && !cushion.held {
            let local = bed.convertPoint(fromScreen:p)
            let inside = cushion.bounds.contains(local) && cushion.image!.hitTest(
                CGRect(origin:local,size:CGSize(width:1,height:1)),withDestinationRect:cushion.bounds,
                context:nil,hints:nil,flipped:false)
            if bed.ignoresMouseEvents == inside { bed.ignoresMouseEvents = !inside }
        }
        guard pet.available || pet.activity == .sleeping else { return }
        if pet.available && mode != 3 && !cushion.held {
            nextLook -= dt
            if nextLook <= 0 && delay > 2 && NSEvent.pressedMouseButtons == 0 {
                lastLook = lastLook == .hug ? .lounge : .hug
                pet.change(lastLook)
                nextLook = Double.random(in:15...29)
                return
            }
        }
        delay -= dt
        if delay <= 0 && !cushion.held && NSEvent.pressedMouseButtons == 0 { decide() }
    }
    @objc private func toggle() {
        if panel.isVisible { sleep(); bed.orderOut(nil); panel.orderOut(nil) } else { show() }
    }
    @objc private func resize(_ sender: NSMenuItem) {
        let size = CGFloat(sender.tag)
        let frame = panel.frame
        panel.setFrame(CGRect(x:frame.midX-size/2,y:frame.minY,width:size,height:size),display:true)
        defaults.set(sender.tag,forKey:"size")
        if pet.activity == .walking { pet.change(.idle) }
        placeBed()
        if resting && bedEnabled { panel.setFrameOrigin(home) }
        place()
    }
    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        menu.delegate = self
        menuNeedsUpdate(menu)
        return menu
    }
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        menu.addItem(withTitle:panel.isVisible ? "隐藏奥奥" : "显示奥奥",action:#selector(toggle),keyEquivalent:"").target = self
        menu.addItem(choices("动作",["散步","洗脸","睡觉","伸懒腰","撒娇","侧卧回头","抱太阳","枕爪睡","翻肚皮睡"],#selector(act)))
        menu.addItem(choices("陪伴模式",["自然","安静","黏人","专注"],#selector(chooseMode),selected:mode))
        menu.addItem(.separator())
        menu.addItem(withTitle:bedEnabled ? "隐藏猫窝" : "显示猫窝",action:#selector(toggleBed),keyEquivalent:"").target = self
        let audio = menu.addItem(withTitle:"音效",action:#selector(toggleSound),keyEquivalent:"")
        audio.target = self
        audio.state = defaults.bool(forKey:"mute") ? .off : .on
        let submenu = NSMenu()
        for size in sizes {
            let option = submenu.addItem(withTitle:"\(size) pt",action:#selector(resize(_:)),keyEquivalent:"")
            option.tag = size
            option.target = self
            option.state = Int(panel.frame.width) == size ? .on : .off
        }
        menu.addItem(withTitle:"大小",action:nil,keyEquivalent:"").submenu = submenu
        menu.addItem(.separator())
        menu.addItem(withTitle:"退出 AoAo",action:#selector(NSApplication.terminate(_:)),keyEquivalent:"q")
    }
}
