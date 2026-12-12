
extension App {
    func checkBedDrop() {
        panel.setFrame(CGRect(x:110,y:130,width:128,height:128),display:false)
        defaults.set(NSStringFromPoint(CGPoint(x:120,y:130)),forKey:"bedOrigin")
        prepareBed()
        let initial = bed.frame.origin
        let next = CGPoint(x:initial.x+40,y:initial.y+23)
        bed.setFrameOrigin(next)
        cushion.moved?()
        precondition(abs(bed.frame.minX-next.x)<1 && abs(bed.frame.minY-next.y)<1,"Bed snapped back after drop")
        placeBed()
        precondition(abs(bed.frame.minX-next.x)<1,"Bed position not persisted")
        panel.setFrameOrigin(home)
        cushion.willDrag?()
        bed.setFrameOrigin(initial)
        cushion.didDrag?()
        precondition(hypot(panel.frame.minX-home.x,panel.frame.minY-home.y)<1.5)
        cushion.moved?()
        let away = CGPoint(x:initial.x+300,y:initial.y)
        panel.setFrameOrigin(away)
        cushion.willDrag?()
        bed.setFrameOrigin(next)
        cushion.didDrag?()
        cushion.moved?()
        precondition(abs(panel.frame.minX-away.x)<1)
        print("Passed: shared and independent bed drag")
        print("Passed: drop + reload")
    }
}
