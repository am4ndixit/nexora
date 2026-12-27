// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

/// The strip of the Nexora mark. It has five strokes, one for every step of the first setup.
private struct FoldedS: Shape {
    static let points:[(CGFloat,CGFloat)] = [(75,28),(38,28),(27,43),(73,57),(62,72),(25,72)]
    func path(in box:CGRect) -> Path {
        // The strip alone, without the empty rim of the icon.
        let u = min(box.width/62,box.height/56)
        var path = Path()
        path.addLines(Self.points.map { CGPoint(x:box.midX+($0.0-50)*u,y:box.midY+($0.1-50)*u) })
        return path
    }
    /// How much of the strip is folded after `strokes`, where 4.5 is half of the last one.
    static func portion(_ strokes:Double) -> Double {
        let lengths = zip(points,points.dropFirst()).map { Double(hypot($1.0-$0.0,$1.1-$0.1)) }
        let whole = max(0,min(5,strokes)), full = Int(whole)
        let part = full < 5 ? lengths[full]*(whole-Double(full)) : 0
        return (lengths.prefix(full).reduce(0,+)+part)/lengths.reduce(0,+)
    }
}

/// A picture in a coloured tile, like the icons in System Settings.
struct Picture: View {
    let symbol:String
    let color:Color
    var size:CGFloat = 54
    var body:some View {
        RoundedRectangle(cornerRadius:size*0.25,style:.continuous).fill(color.gradient)
            .overlay(RoundedRectangle(cornerRadius:size*0.25,style:.continuous).strokeBorder(.white.opacity(0.22)))
            .overlay(Image(systemName:symbol).font(.system(size:size*0.46,weight:.semibold)).foregroundStyle(.white))
            .frame(width:size,height:size).accessibilityHidden(true)
    }
}

/// The chip of this Mac.
private struct ChipPicture: View {
    var body:some View {
        let shape = RoundedRectangle(cornerRadius:13,style:.continuous)
        shape.fill(Color(rgb:0x0B0B0D))
            .overlay(shape.strokeBorder(LinearGradient(colors:[Color(rgb:0xFF9A5A),Color(rgb:0xE2568C),Color(rgb:0x5670FF)],startPoint:.topLeading,endPoint:.bottomTrailing),lineWidth:2))
            .overlay(Text(verbatim:Hardware.chip.replacingOccurrences(of:"Apple ",with:"")).font(.system(size:20,weight:.bold)).minimumScaleFactor(0.4).lineLimit(1).foregroundStyle(.white).padding(7))
            .frame(width:54,height:54).accessibilityHidden(true)
    }
}

/// A folder with the two kinds of files to look for. The files rise under the pointer.
private struct FolderPicture: View {
    let added:Bool
    var open = false
    @Environment(\.accessibilityReduceMotion) private var still
    private func paper(_ name:String) -> some View {
        RoundedRectangle(cornerRadius:10,style:.continuous).fill(LinearGradient(colors:[.white,Color(rgb:0xDCE0EC)],startPoint:.top,endPoint:.bottom))
            .overlay(alignment:.top) {
                VStack(spacing:9) {
                    Text(verbatim:name).font(.system(size:21,weight:.bold,design:.rounded)).foregroundStyle(Color(rgb:0x2A3ED2))
                    ForEach([54.0,40.0],id:\.self) { Capsule().fill(Color(rgb:0xB9C0D6)).frame(width:$0,height:5) }
                }.padding(.top,14)
            }.frame(width:92,height:116).shadow(color:.black.opacity(0.28),radius:6,y:3)
    }
    var body:some View {
        let up:CGFloat = open ? 12:0
        ZStack(alignment:.bottom) {
            ZStack(alignment:.bottomLeading) {
                RoundedRectangle(cornerRadius:16,style:.continuous).frame(width:96,height:150)
                RoundedRectangle(cornerRadius:18,style:.continuous).frame(width:236,height:132)
            }.foregroundStyle(Color(rgb:0x2336B8))
            paper(".rpf").rotationEffect(.degrees(-8)).offset(x:-46,y:-50-up)
            paper(".exe").rotationEffect(.degrees(7)).offset(x:48,y:-54-up)
            let front = RoundedRectangle(cornerRadius:20,style:.continuous)
            front.fill(LinearGradient(colors:[Color(rgb:0x7C93FF),Color(rgb:0x3F5BF5)],startPoint:.top,endPoint:.bottom))
                .overlay(front.strokeBorder(LinearGradient(colors:[.white.opacity(0.6),.white.opacity(0.08)],startPoint:.top,endPoint:.bottom)))
                .overlay(Image(systemName:added ? "checkmark" : "plus").font(.system(size:44,weight:.bold)).foregroundStyle(.white.opacity(0.94)))
                .frame(width:250,height:112)
        }.frame(width:260,height:196,alignment:.bottom).environment(\.layoutDirection,.leftToRight)
            .animation(still ? nil:.snappy(duration:0.25),value:open).accessibilityHidden(true)
    }
}

private struct FolderButton: View {
    let added:Bool
    let action:() -> Void
    @LocalState private var hover = false
    var body:some View {
        Button(action:action) { FolderPicture(added:added,open:hover).contentShape(Rectangle()) }.buttonStyle(.plain).onHover { hover = $0 }
            .accessibilityLabel(tr("Choose Your Game"))
    }
}

private struct Fitting: ViewModifier {
    func body(content:Content) -> some View {
        ViewThatFits(in:.vertical) { content; ScrollView { content.padding(.trailing,16) } }
    }
}

/// The first setup, in the whole window: language, welcome, game, graphics, engine. Then the main screen.
struct GuideView: View {
    @ObservedObject var store: Store
    let step: Int
    static let last = 4
    @Environment(\.accessibilityReduceMotion) private var still
    private let clock = Timer.publish(every:4,on:.main,in:.common).autoconnect()
    private var ready:Bool { !store.needsEngine && !store.installing }

    // MARK: The mark, folded one stroke further with every step

    private var strokes:Double {
        if step < Self.last { return Double(step+1) }
        return ready ? 5 : 4 + (store.installing ? store.setupProgress.fraction ?? 0 : 0)
    }
    private func strip(_ width:CGFloat) -> some View {
        NexoraMark()
            .frame(width:width,height:width)
            .accessibilityElement(children:.ignore).accessibilityLabel(tr("Step \(step+1) of \(Self.last+1)"))
    }

    // MARK: Parts

    private func page<Content:View>(_ title:String,_ lead:String,@ViewBuilder content:() -> Content) -> some View {
        VStack(spacing:0) {
            Text(tr:title).font(.system(size:38,weight:.semibold)).accessibilityAddTraits(.isHeader)
            Text(tr:lead).font(.system(size:16)).foregroundStyle(Color.soft).padding(.top,10).padding(.bottom,44)
            content()
        }.multilineTextAlignment(.center).fixedSize(horizontal:false,vertical:true).frame(maxWidth:.infinity)
    }
    private func line<Icon:View,Extra:View>(_ title:String,_ detail:String,@ViewBuilder icon:() -> Icon,@ViewBuilder extra:() -> Extra) -> some View {
        HStack(spacing:16) {
            icon()
            VStack(alignment:.leading,spacing:3) {
                Text(tr:title).font(.system(size:15,weight:.semibold)).foregroundStyle(Color(rgb:0xFAFAFA))
                Text(tr:detail).font(.system(size:13)).foregroundStyle(Color(rgb:0xA3A3A3)).fixedSize(horizontal:false,vertical:true)
            }.multilineTextAlignment(.leading).accessibilityElement(children:.combine)
            Spacer(minLength:0)
            extra()
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius:14,style:.continuous)
                .fill(Color(rgb:0x111111))
                .overlay(RoundedRectangle(cornerRadius:14,style:.continuous).strokeBorder(Color.white.opacity(0.10),lineWidth:1))
        )
        .padding(.bottom,10)
    }
    private func line<Icon:View>(_ title:String,_ detail:String,@ViewBuilder icon:() -> Icon) -> some View {
        line(title,detail,icon:icon) { EmptyView() }
    }
    private func tile<Content:View>(_ on:Bool,height:CGFloat,_ choose:@escaping () -> Void,@ViewBuilder content:() -> Content) -> some View {
        let shape = RoundedRectangle(cornerRadius:14,style:.continuous)
        let inside = content()
        return Button(action:choose) {
            inside.padding(16).frame(maxWidth:.infinity,minHeight:height)
                .background(shape.fill(on ? Color(rgb:0x1746A0).opacity(0.28) : Color(rgb:0x111111)))
                .overlay(shape.strokeBorder(on ? Color(rgb:0xAECFFF).opacity(0.75) : Color.white.opacity(0.10),lineWidth:1))
                .overlay(alignment:.topTrailing) { if on { Image(systemName:"checkmark.circle.fill").font(.system(size:18)).foregroundStyle(Color(rgb:0xFAFAFA),Color(rgb:0x3B82F6)).padding(10) } }
                .contentShape(shape)
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
    private let three = Array(repeating:GridItem(.flexible(),spacing:14),count:3)

    // MARK: The five steps

    private var language:some View {
        page("Choose your language","You can change it later in Setup.") {
            LazyVGrid(columns:three,spacing:14) {
                ForEach(Language.allCases,id:\.self) { item in
                    tile(store.language == item,height:128,{ store.language = item }) {
                        VStack(spacing:9) {
                            Text(verbatim:["Hello","你好","Привет","مرحبًا","Bonjour","नमस्ते"][item.index]).font(.system(size:30,weight:.semibold))
                            Text(verbatim:item.name).font(.system(size:15)).foregroundStyle(Color.soft)
                        }
                    }.accessibilityLabel(item.name)
                }
            }.environment(\.layoutDirection,.leftToRight).frame(maxWidth:680)
        }
    }
    private var welcome:some View {
        page("Nexora.","Native Windows gaming on Apple Silicon.") {
            VStack(spacing:0) {
                line("Apple Silicon Native","Tuned for this Mac automatically.") { Image(systemName:"cpu.fill").font(.system(size:18,weight:.semibold)).foregroundStyle(Color(rgb:0x60A5FA)).frame(width:38,height:38).background(RoundedRectangle(cornerRadius:10,style:.continuous).fill(Color.white.opacity(0.05))) }
                line("Local Dump","Bring your own game folder. Files stay untouched.") { Image(systemName:"folder.fill").font(.system(size:18,weight:.semibold)).foregroundStyle(Color(rgb:0x60A5FA)).frame(width:38,height:38).background(RoundedRectangle(cornerRadius:10,style:.continuous).fill(Color.white.opacity(0.05))) }
                line("One-Time Setup","Engine and shaders configured once.") { Image(systemName:"bolt.fill").font(.system(size:18,weight:.semibold)).foregroundStyle(Color(rgb:0x60A5FA)).frame(width:38,height:38).background(RoundedRectangle(cornerRadius:10,style:.continuous).fill(Color.white.opacity(0.05))) }
            }.frame(maxWidth:520)
        }
    }
    private var game:some View {
        page(store.game == nil ? "Add your game" : "Game ready", store.game == nil ? "Point Nexora to your local game folder or main .exe." : "Nexora runs directly from your local files.") {
            HStack(spacing:16) {
                Image(systemName: store.game == nil ? "folder.badge.plus" : "checkmark.circle.fill")
                    .font(.system(size:24,weight:.semibold))
                    .foregroundStyle(store.game == nil ? Color(rgb:0x60A5FA) : Color(rgb:0x22C55E))
                    .frame(width:48,height:48)
                    .background(RoundedRectangle(cornerRadius:12,style:.continuous).fill(Color.white.opacity(0.05)))
                VStack(alignment:.leading,spacing:4) {
                    Text(verbatim: store.game?.shownTitle ?? "No folder selected")
                        .font(.system(size:16,weight:.semibold))
                        .foregroundStyle(Color(rgb:0xFAFAFA))
                        .lineLimit(1)
                    Text(verbatim: store.game?.path ?? "Nothing is copied or modified.")
                        .font(.system(size:12,design:.monospaced))
                        .foregroundStyle(Color(rgb:0xA3A3A3))
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer(minLength:12)
                Button(tr(store.game == nil ? "Select…" : "Change…")) { store.changeGuideGame() }
                    .glassButton(blue: store.game == nil)
            }
            .padding(20)
            .frame(maxWidth:640)
            .background(RoundedRectangle(cornerRadius:16,style:.continuous).fill(Color(rgb:0x111111))
                .overlay(RoundedRectangle(cornerRadius:16,style:.continuous).strokeBorder(Color.white.opacity(0.10),lineWidth:1)))
        }.disabled(store.locked)
    }
    private var selected:Int? {
        store.library.automatic ? 0 : Preset.visible.first { store.library.graphics == store.profile($0) }?.id
    }
    private static let plain:[(id:Int,text:String)] = [
        (0,"Best for most people"),(7,"Smoothest, stays cool"),(8,"Sharper, runs warmer"),
        (10,"If the game closes by itself"),(9,"Sharpest, for Max and Ultra chips")]
    private var graphics:some View {
        page("How should it look?","Not sure? Keep Automatic. You can change it at any time.") {
            LazyVGrid(columns:three,spacing:14) {
                ForEach(Self.plain,id:\.id) { item in
                    tile(selected == item.id,height:124,{ if item.id == 0 { store.library.automatic = true } else { store.chooseProfile(.find(item.id)) } }) {
                        VStack(alignment:.leading,spacing:6) {
                            Text(tr:item.id == 0 ? "Automatic" : Preset.find(item.id).name)
                                .font(.system(size:16,weight:.semibold))
                                .foregroundStyle(Color(rgb:0xFAFAFA))
                            Text(tr:item.text)
                                .font(.system(size:12.5))
                                .foregroundStyle(Color(rgb:0xA3A3A3))
                                .lineLimit(2,reservesSpace:true)
                        }
                        .frame(maxWidth:.infinity,alignment:.leading)
                    }
                }
            }.frame(maxWidth:720)
        }.disabled(store.locked || store.game?.supportsTuning == false)
    }
    private var needs:some View {
        page("Requirements","Everything needed to run on Apple Silicon.") {
            VStack(spacing:10) {
                ForEach(Installer.steps(packed:store.packed),id:\.self) { item in
                    let done = store.absent.map { !$0.contains(item) } ?? false
                    line(item.name,store.absent == nil ? "Checking…" : done ? "Ready" : item.help) {
                        Image(systemName:item == .toolkit ? "opticaldiscdrive.fill" : item == .rosetta ? "arrow.triangle.2.circlepath" : "hammer.fill")
                            .font(.system(size:16,weight:.semibold))
                            .foregroundStyle(done ? Color(rgb:0x22C55E) : Color(rgb:0x60A5FA))
                            .frame(width:38,height:38)
                            .background(RoundedRectangle(cornerRadius:10,style:.continuous).fill(Color.white.opacity(0.05)))
                    } extra: {
                        if done { Image(systemName:"checkmark.circle.fill").font(.system(size:20)).foregroundStyle(Color(rgb:0x22C55E)).accessibilityHidden(true) }
                        else if store.absent != nil {
                            Button(tr(item == .tools || item == .rosetta ? "Install" : "Open Page")) { store.openRequirement(item) }.glassButton(blue:true)
                            if item == .toolkit { Button(tr("Choose .dmg")) { store.chooseToolkit() }.glassButton() }
                        }
                    }
                }
                line("Engine",store.packed ? "Bundled with Nexora. Unpacks in ~1 minute." : "Builds from source (~15 GB).") {
                    NexoraMark().frame(width:38,height:38)
                }
            }.frame(maxWidth:660)
        }.disabled(store.locked)
    }
    private var working:some View {
        let s = store.setupProgress
        return page("Installing the engine","You can keep using your Mac. Your game files stay where they are.") {
            strip(210).padding(.vertical,22)
            Text(tr:s.percent ?? "").font(.system(size:34,weight:.semibold)).monospacedDigit().padding(.top,18)
            Text(tr:s.title).font(.system(size:15)).foregroundStyle(Color.soft).padding(.top,6)
            Text(tr:s.advice).font(.system(size:15)).foregroundStyle(Color.soft).padding(.top,4)
        }
    }
    private var finished:some View {
        page("Ready to play",store.game == nil ? "Add a game on the main screen to start." : "Configured for Apple Silicon.") {
            VStack(spacing:10) {
                line("Shader Cache","First launch compiles shaders once; future runs are fast.") {
                    Image(systemName:"sparkles").font(.system(size:16,weight:.semibold)).foregroundStyle(Color(rgb:0x60A5FA)).frame(width:38,height:38).background(RoundedRectangle(cornerRadius:10,style:.continuous).fill(Color.white.opacity(0.05)))
                }
                line("Local Saves","Your saves stay untouched across updates.") {
                    Image(systemName:"externaldrive.fill").font(.system(size:16,weight:.semibold)).foregroundStyle(Color(rgb:0x22C55E)).frame(width:38,height:38).background(RoundedRectangle(cornerRadius:10,style:.continuous).fill(Color.white.opacity(0.05)))
                }
                line("Free Memory","Close heavy apps like browsers before launching.") {
                    Image(systemName:"memorychip").font(.system(size:16,weight:.semibold)).foregroundStyle(Color(rgb:0x60A5FA)).frame(width:38,height:38).background(RoundedRectangle(cornerRadius:10,style:.continuous).fill(Color.white.opacity(0.05)))
                }
            }.frame(maxWidth:560)
        }
    }

    // MARK: Moving on

    /// The old page is gone before the new one shows, so that two texts never lie on each other.
    private var turn:AnyTransition {
        still ? .identity : .asymmetric(insertion:.opacity.animation(.easeOut(duration:0.28).delay(0.12)),removal:.opacity.animation(.easeOut(duration:0.1)))
    }
    private func quiet(_ title:String,_ action:@escaping () -> Void) -> some View {
        Button(action:action) { Text(tr:title).padding(.vertical,12).contentShape(Rectangle()) }
            .buttonStyle(.plain).font(.system(size:15,weight:.medium)).foregroundStyle(Color.soft)
    }
    private func newtonPrimaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(tr: title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color(rgb: 0xFAFAFA))
                .padding(.horizontal, 28)
                .frame(height: 44)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(LinearGradient(colors: [Color(rgb: 0x123C9A), Color(rgb: 0x1763D5), Color(rgb: 0x1746A0)], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color(rgb: 0xAECFFF).opacity(0.60), lineWidth: 1))
                )
        }
        .buttonStyle(.plain)
        .keyboardShortcut(.defaultAction)
    }
    @ViewBuilder private var main:some View {
        if step == 2 && store.game == nil {
            newtonPrimaryButton("Choose Your Game") { store.changeGuideGame() }.disabled(store.locked)
        } else if step < Self.last {
            newtonPrimaryButton("Continue") { store.showGuide(step+1) }.disabled(store.locked)
        } else if store.installing {
            Color.clear.frame(height:56)
        } else if ready {
            newtonPrimaryButton(store.game == nil ? "Open Nexora" : "Play") { store.closeGuide(play:store.game != nil) }
        } else {
            // The page above says what this does and how long it takes, so it is not asked twice.
            newtonPrimaryButton("Install Engine") { store.install(play:false,asked:store.packed) }
                .disabled(store.locked || store.engineStepsLeft)
        }
    }
    private var footer:some View {
        main.frame(maxWidth:.infinity).overlay {
            HStack {
                if step > 0 { quiet("Back") { store.showGuide(step-1) }.disabled(store.locked) }
                Spacer()
                if step == Self.last && ready { if store.game != nil { quiet("Open Nexora") { store.closeGuide() } } }
                else if step > 0 { quiet(step < Self.last ? "Skip Setup" : store.installing ? "Hide This" : "Finish Later") { store.closeGuide() } }
            }
        }
    }
    var body: some View {
        VStack(spacing:0) {
            // While the engine installs, the large mark below shows the progress.
            strip(58).opacity(store.installing ? 0:1).padding(.top,64).padding(.bottom,28)
            Group {
                switch step {
                case 0: language
                case 1: welcome
                case 2: game
                case 3: graphics
                default: if store.installing { working } else if ready { finished } else { needs }
                }
            }.modifier(Fitting()).id(step).transition(turn).frame(maxHeight:.infinity,alignment:.top)
            footer.padding(.top,14)
        }.padding(.horizontal,64).padding(.bottom,36).frame(maxWidth:.infinity,maxHeight:.infinity)
            .background(NewtonParticleBackground().ignoresSafeArea())
            .onAppear { store.checkSteps() }.onReceive(clock) { _ in store.checkSteps() }
    }
}
