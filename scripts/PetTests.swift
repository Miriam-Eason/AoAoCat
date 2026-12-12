import AppKit
@main
@MainActor
struct PetTests {
    static func main() {
        _ = NSApplication.shared
        App().checkBedDrop()
        let panel = NSPanel(contentRect:NSRect(x:200,y:200,width:128,height:128),
                            styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
        let view = PetView(frame:.zero)
        panel.contentView = view
        view.prepare()
        view.track(CGPoint(x:4,y:122))
        precondition(panel.ignoresMouseEvents, "clear corner")
        view.track(CGPoint(x:86,y:93))
        precondition(!panel.ignoresMouseEvents && view.activity == .notice, "head")
        let origin = panel.frame.origin
        var saved = false
        view.moved = { saved = true }
        view.press(at:CGPoint(x:280,y:250))
        view.drag(to:CGPoint(x:310,y:264))
        view.releasePress()
        precondition(panel.frame.minX == origin.x+30 && panel.frame.minY == origin.y+14)
        precondition(saved && !view.responding)
        view.track(CGPoint(x:70,y:96))
        precondition(view.responding,"stroke")
        let clickView = PetView(frame: view.bounds)
        panel.contentView = clickView
        clickView.prepare()
        precondition(!clickView.responding)
        clickView.press(at:CGPoint(x:280,y:250))
        clickView.releasePress()
        precondition(clickView.responding,"click")
        func step(_ seconds:Double) {
            for _ in 0..<Int(seconds*60) { clickView.advance(1/60) }
        }
        step(2.2)
        precondition(clickView.available)
        clickView.change(.wash)
        step(2.5)
        precondition(clickView.available)
        clickView.walk(to:origin)
        step(2)
        precondition(panel.frame.origin == origin && clickView.available)
        let home = CGPoint(x:origin.x+120,y:origin.y+30)
        clickView.walk(to:home,home:true)
        step(4)
        precondition(clickView.activity == .sleeping && panel.frame.origin == home)
        clickView.press(at:home)
        clickView.releasePress()
        precondition(clickView.activity == .rising)
        step(3.5)
        precondition(clickView.available)
        clickView.walk(to:origin)
        step(1)
        clickView.press(at:home)
        clickView.drag(to:origin)
        clickView.releasePress()
        let dropped = panel.frame.origin
        step(3)
        precondition(panel.frame.origin == dropped && clickView.available)
        for act in [Activity.lounge,.hug] {
            clickView.change(act)
            step(13)
            precondition(clickView.available)
        }
        for style in SleepStyle.allCases {
            clickView.sleepStyle = style
            clickView.change(.settling)
            step(3)
            precondition(clickView.current == style.rawValue+"7")
            clickView.change(.rising)
            step(4)
            precondition(clickView.available)
        }
        clickView.walk(to:CGPoint(x:dropped.x+224,y:dropped.y))
        var frames = Set<String>()
        var x = dropped.x
        for _ in 0..<280 {
            clickView.advance(1/60)
            if clickView.current.hasPrefix("stride") { frames.insert(clickView.current) }
            precondition(panel.frame.minX >= x)
            x = panel.frame.minX
        }
        precondition(frames.count == 24 && clickView.available)
        print("Passed: 24 stride phases, monotone travel, hover, 3 sleep styles, 2 idle poses")
        print("Passed: pet, wash, walk left/right, sleep, wake, interrupt")
        print("Passed: hit mask, drag delta, save callback, stroke, click")
    }
}
