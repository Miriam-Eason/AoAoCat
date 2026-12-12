import SpriteKit
import AVFoundation

@MainActor
enum Artwork {
    static func url(_ name: String) -> URL {
        Bundle.main.resourceURL!.appending(path:"Characters/AoAo/PixelDetailed/\(name)")
    }
    static func image(_ name: String) -> NSImage {
        guard let image = NSImage(contentsOf:url(name+".png")) else { fatalError(name) }
        return image
    }
}

enum Activity { case idle, pet, wash, walking, settling, sleeping, rising, lounge, hug, notice }
enum SleepStyle: String, CaseIterable { case curled = "sleep", paws = "nap", belly }

// All durations are in seconds of visible, awake screen time.
@MainActor
final class PetView: SKView {
    private let cat = SKSpriteNode()
    private var images: [String:NSImage] = [:]
    private var textures: [String:SKTexture] = [:]
    private(set) var current = ""
    var sleepStyle = SleepStyle.curled
    var quiet = false
    private var touching = false
    private var hoverCooldown = 0.0
    private var reaction = 0
    private var recentFrames: [String] = []
    private var strideCount = 1.0
    var returningHome: Bool { activity == .walking && goingHome }
    private var start: (mouse: CGPoint, origin: CGPoint)?
    private var dragging = false
    private var lastTouch: CGPoint?
    private var distance: CGFloat = 0
    var moved: (() -> Void)?
    var showMenu: ((NSEvent) -> Void)?
    var interacted: (() -> Void)?
    var sound: ((String) -> Void)?
    private(set) var activity = Activity.idle
    var responding: Bool { activity == .pet }
    var available: Bool { activity == .idle && start == nil }
    private var elapsed = 0.0
    private var travel = 0.0
    private var from = CGPoint.zero
    private var to = CGPoint.zero
    private var goingHome = false
    private var facingLeft = false
    private var holdUntil = 0.0

    func prepare() {
        allowsTransparency = true
        let stage = SKScene(size:CGSize(width:512,height:512))
        stage.backgroundColor = .clear
        stage.scaleMode = .aspectFit
        cat.size = stage.size
        cat.anchorPoint = CGPoint(x:0.5,y:0)
        cat.position.x = 256
        stage.addChild(cat)
        presentScene(stage)
        let inhale = SKAction.scaleY(to:1.012,duration:1.65)
        let exhale = SKAction.scaleY(to:1,duration:1.95)
        for action in [inhale,exhale] { action.timingMode = .easeInEaseOut }
        cat.run(.repeatForever(.sequence([inhale,exhale])),withKey:"breath")
        change(.idle)
    }

    private func frame(_ name:String, mirror:Bool = false) {
        guard current != name || facingLeft != mirror else { return }
        current = name
        facingLeft = mirror
        if textures[name] == nil {
            let image = Artwork.image(name)
            images[name] = image
            textures[name] = SKTexture(image:image)
        }
        // Bound decoded image and GPU memory over long sessions.
        recentFrames.removeAll { $0 == name }
        recentFrames.append(name)
        if recentFrames.count > 32 {
            let old = recentFrames.removeFirst()
            images[old] = nil
            textures[old] = nil
        }
        cat.texture = textures[name]
        if !dragging && cat.action(forKey:"lift") == nil { cat.xScale = mirror ? -1 : 1 }
    }

    func change(_ next: Activity) {
        activity = next
        elapsed = 0
        preferredFramesPerSecond = next == .sleeping ? 8 : (next == .idle ? 8 : 30)
        switch next {
        case .idle: frame("idle")
        case .pet: frame("pet0"); holdUntil = 1.45; sound?("mew")
        case .settling: frame("sleep0")
        case .sleeping: frame(sleepStyle.rawValue+(sleepStyle == .curled ? "7":"0"))
        case .rising: frame("rise0"); sound?("trill")
        case .wash: frame("wash0")
        case .walking: frame("stand0",mirror:to.x < from.x)
        case .lounge: frame("sleep0")
        case .hug: frame("sun0")
        case .notice:
            reaction = (reaction + Int.random(in:1...3)) % 4
            frame(["blink","tail","stand1","pet1"][reaction])
            if reaction == 3 { sound?("touch") }
        }
    }

    func walk(to destination: CGPoint, home: Bool = false) {
        guard let window else { return }
        from = window.frame.origin
        to = destination
        goingHome = home
        let length = hypot(to.x-from.x,to.y-from.y)
        guard length > 4 else { change(home ? .settling : .idle); return }
        // Match a full paw cycle to 140 units of forward travel per 320 px.
        strideCount = max(1,(length / (bounds.width * 140/320)).rounded())
        travel = max(0.48*strideCount,length / (bounds.width * 0.67))
        change(.walking)
    }

    func advance(_ dt:Double) {
        guard start == nil else { return }
        hoverCooldown = max(0,hoverCooldown-dt)
        elapsed += dt
        let t = elapsed
        switch activity {
        case .idle:
            let phase = t.truncatingRemainder(dividingBy:9.7)
            if (2.7..<2.92).contains(phase) || (7.6..<7.8).contains(phase) { frame("blink") }
            else if (4.8..<5.55).contains(phase) { frame("tail") }
            else { frame("idle") }
        case .pet:
            if t >= holdUntil+0.49 { change(.idle) }
            else { frame("pet\(min(7,Int(min(t/0.078,(holdUntil+0.49-t)/0.07))))") }
        case .wash:
            let order = [0,1,2,3,3,4,5,6,7,4,3,3,4,5,6,7,4,2,1,0]
            let i = Int(t/0.115)
            if i < order.count { frame("wash\(order[i])") } else { change(.idle) }
        case .walking:
            let reverse = to.x < from.x
            let leg = t-0.56
            if leg < 0 {
                frame("stand\(min(7,Int(t/0.07)))",mirror:reverse)
            } else if leg < travel {
                // Short acceleration and braking ramps; the same progress drives the legs.
                let ramp = min(0.2,0.10/travel)
                let u = leg/travel
                let progress: Double
                if u < ramp { progress = u*u/(2*ramp*(1-ramp)) }
                else if u > 1-ramp { progress = 1-(1-u)*(1-u)/(2*ramp*(1-ramp)) }
                else { progress = (u-ramp/2)/(1-ramp) }
                window?.setFrameOrigin(CGPoint(x:from.x+(to.x-from.x)*progress,y:from.y+(to.y-from.y)*progress))
                frame("stride\((Int(progress*strideCount*24)+11)%24)",mirror:reverse)
            } else if leg < travel+0.56 {
                window?.setFrameOrigin(to)
                frame("stand\(max(0,7-Int((leg-travel)/0.07)))",mirror:reverse)
            } else {
                window?.setFrameOrigin(to)
                moved?()
                change(goingHome ? .settling : .idle)
            }
        case .settling:
            if t >= 1.12 { change(.sleeping) }
            else { frame("sleep\(min(7,Int(t/0.14)))") }
        case .sleeping:
            let key = sleepStyle.rawValue
            let phase = t.truncatingRemainder(dividingBy:13)
            if sleepStyle == .curled { frame("sleep7") }
            else if t < 1.12 { frame(key+String(min(7,Int(t/0.14)))) }
            else if (8..<9.2).contains(phase) { frame(key+String(7-Int((0.6-abs(phase-8.6))*4))) }
            else { frame(key+"7") }
        case .notice:
            if t > 0.68 { change(.idle) }
            else if reaction == 2 { frame(t < 0.2 || t > 0.5 ? "stand1":"stand2") }
            else if reaction == 3 { frame(t < 0.3 ? "pet2":"pet3") }
            else if reaction == 0 && t > 0.25 { frame("idle") }
        case .lounge, .hug:
            let side = activity == .lounge
            let key = side ? "side":"sun"
            let entry = side ? 0.72 : 0
            if t < entry { frame("sleep"+String(Int(t/0.12))) }
            else if t < entry+11 {
                let p = (t-entry).truncatingRemainder(dividingBy:5.5)
                let i = Int(min(7, max(0, min(p-0.55,4.8-p)*6)))
                frame(key+String(i))
            } else if side && t < entry+11.72 {
                frame("sleep"+String(max(0,5-Int((t-entry-11)/0.12))))
            } else { change(.idle) }
        case .rising:
            let lead = sleepStyle == .curled ? 0.0 : 0.63
            if t < lead { frame(sleepStyle.rawValue + String(max(0,7-Int(t/0.09)))); return }
            let order = [0,0,1,1,2,3,4,5,5,5,5,6,7]
            let i = Int((t-lead)/0.145)
            if i < order.count { frame("rise\(order[i])") }
            else if i < order.count+8 { frame("stand\(7-(i-order.count))") }
            else { change(.idle) }
        }
    }

    private func respond() {
        interacted?()
        if responding { holdUntil = elapsed+1.45 }
        else if activity == .sleeping || activity == .settling { change(.rising) }
        else if activity != .rising { change(.pet) }
    }

    func track(_ point: CGPoint) {
        guard let window, start == nil, let silhouette = images[current] else { return }
        let test = CGPoint(x:facingLeft ? bounds.width-point.x : point.x,y:point.y)
        let inside = bounds.contains(test) && silhouette.hitTest(
            NSRect(origin:test,size:NSSize(width:1,height:1)),withDestinationRect:bounds,
            context:nil,hints:nil,flipped:false)
        if window.ignoresMouseEvents == inside { window.ignoresMouseEvents = !inside }
        let entered = inside && !touching
        touching = inside
        if entered && hoverCooldown <= 0 && !quiet && (available || activity == .lounge || activity == .hug) {
            hoverCooldown = 4
            if activity == .idle { change(.notice) }
            else { change(.pet) }
            interacted?()
        }
        guard inside, (available || responding || activity == .notice), point.y > bounds.height*0.58 else {
            lastTouch = nil
            distance = 0
            return
        }
        if let lastTouch {
            distance += hypot(point.x-lastTouch.x,point.y-lastTouch.y)
            if distance > bounds.width*0.075 { respond(); distance = 0 }
        }
        lastTouch = point
    }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseMoved(with event: NSEvent) {
        track(convert(event.locationInWindow,from:nil))
    }
    override func mouseDown(with event: NSEvent) {
        press(at: NSEvent.mouseLocation)
    }
    func press(at point: CGPoint) {
        guard let window else { return }
        start = (point,window.frame.origin)
        dragging = false
    }
    override func mouseDragged(with event: NSEvent) {
        drag(to: NSEvent.mouseLocation)
    }
    func drag(to p: CGPoint) {
        guard let start else { return }
        let dx = p.x-start.mouse.x, dy = p.y-start.mouse.y
        guard dragging || hypot(dx,dy) > 3 else { return }
        if !dragging {
            dragging = true
            change(.idle)
            interacted?()
            cat.run(.scaleX(to:0.94,duration:0.12),withKey:"lift")
        }
        window?.setFrameOrigin(CGPoint(x:start.origin.x+dx,y:start.origin.y+dy))
    }
    override func mouseUp(with event: NSEvent) {
        releasePress()
    }
    func releasePress() {
        guard start != nil else { return }
        start = nil
        if dragging {
            cat.run(.sequence([.scaleX(to:1.04,duration:0.12),.scaleX(to:1,duration:0.16)]),withKey:"lift")
            moved?()
        } else { respond() }
        dragging = false
    }
    override func rightMouseDown(with event: NSEvent) { showMenu?(event) }
}

@MainActor
final class BedView: NSImageView {
    var moved: (() -> Void)?
    var menuAction: ((NSEvent) -> Void)?
    var willDrag: (() -> Void)?
    var didDrag: (() -> Void)?
    private var offset = CGPoint.zero
    var held = false
    override func acceptsFirstMouse(for event:NSEvent?) -> Bool { true }
    override func mouseDown(with event:NSEvent) {
        held = true
        willDrag?()
        offset = event.locationInWindow
    }
    override func mouseDragged(with event:NSEvent) {
        let p = NSEvent.mouseLocation
        window?.setFrameOrigin(CGPoint(x:p.x-offset.x,y:p.y-offset.y))
        didDrag?()
    }
    override func mouseUp(with event:NSEvent) { held = false; moved?() }
    override func rightMouseDown(with event:NSEvent) { menuAction?(event) }
}

@MainActor
final class Voice {
    private var player: AVAudioPlayer?
    private var last = -100.0
    func play(_ name:String) {
        let now = ProcessInfo.processInfo.systemUptime
        guard !UserDefaults.standard.bool(forKey:"mute"), now-last > (name == "touch" ? 24 : 7) else { return }
        let clip = name == "touch" ? "chirp" : (name == "trill" ? "hello" : "answer")
        guard let next = try? AVAudioPlayer(contentsOf:Artwork.url(clip+".wav")) else { return }
        last = now
        player = next
        player?.volume = 0.30
        player?.play()
    }
    func stop() { player?.stop() }
}
