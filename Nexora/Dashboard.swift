// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI
import Combine

struct NewtonTopBar: View {
    @ObservedObject var store: Store
    private let formations = ["01 · Orbital","02 · Wave","03 · Galaxy","04 · Lattice","05 · Aurora"]
    private func navButton(_ page: Page) -> some View {
        let active = store.page == page
        return Button { store.page = page } label: {
            Text(page.rawValue.capitalized)
                .font(.system(size:13,weight:active ? .semibold : .medium))
                .foregroundStyle(active ? Color.paper : Color.soft)
                .padding(.horizontal,12).frame(height:34)
                .background(
                    RoundedRectangle(cornerRadius:10,style:.continuous)
                        .fill(active ? AnyShapeStyle(LinearGradient(colors:[Color(rgb:0x123C9A),Color(rgb:0x1763D5),Color(rgb:0x1746A0)],startPoint:.topLeading,endPoint:.bottomTrailing)) : AnyShapeStyle(Color.clear))
                        .overlay(RoundedRectangle(cornerRadius:10,style:.continuous).strokeBorder(active ? Color(rgb:0xAECFFF).opacity(0.55) : Color.clear, lineWidth:1))
                )
        }.buttonStyle(.plain)
    }
    var body: some View {
        TimelineView(.periodic(from:.now, by:1)) { timeline in
            HStack(spacing:16) {
                HStack(spacing:0) {
                    Text(verbatim:"Nexora").font(.system(size:16,weight:.bold)).tracking(-0.5).foregroundStyle(Color.paper)
                    Text(verbatim:".").font(.system(size:16,weight:.bold)).foregroundStyle(Color.signal)
                }
                .padding(.leading, 84)
                Spacer()
                HStack(spacing:4) {
                    ForEach([Page.play, .graphics, .setup], id:\.self) { page in navButton(page) }
                }
                Spacer()
                HStack(spacing:7) {
                    Circle().fill(Color.accentBlue).frame(width:6,height:6)
                    Text(verbatim:formations[Int(timeline.date.timeIntervalSinceReferenceDate / 7.0) % 5]).font(.system(size:11.5,weight:.medium,design:.monospaced)).foregroundStyle(Color.soft)
                }
                .padding(.horizontal,12).frame(height:30)
                .background(Capsule().fill(Color.white.opacity(0.03)).overlay(Capsule().strokeBorder(Color.white.opacity(0.08),lineWidth:1)))
            }
            .padding(.horizontal,24).frame(height:64)
            .background(Color.black.opacity(0.75))
            .overlay(Rectangle().fill(Color.white.opacity(0.08)).frame(height:1),alignment:.bottom)
        }
    }
}

struct Dashboard: View {
    static let size = CGSize(width:1200,height:780)
    static let smallest = CGSize(width:1060,height:720)
    static let version = Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String ?? ""
    static let build = Bundle.main.object(forInfoDictionaryKey:"CFBundleVersion") as? String ?? ""
    @ObservedObject var store: Store
    private let clock = Timer.publish(every:2,on:.main,in:.common).autoconnect()
    private var main: some View {
        ZStack {
            NewtonParticleBackground().frame(maxWidth:.infinity,maxHeight:.infinity).ignoresSafeArea()
            VStack(spacing:0) {
                NewtonTopBar(store:store)
                Group {
                    switch store.page {
                    case .play: HomePage(store:store)
                    case .graphics: GraphicsPanel(store:store)
                    case .controls: ControlsPage(store:store)
                    case .shaders: ShaderDashboard(store:store)
                    case .setup:
                        if store.installing { SetupLiveView(store:store) } else { SetupPage(store:store) }
                    }
                }
                .frame(maxWidth:1180,maxHeight:.infinity)
                .padding(.horizontal,24)
            }
        }
    }
    var body: some View {
        Group { if let step = store.guide { GuideView(store:store,step:step).transition(.opacity) } else { main.transition(.opacity) } }
        .id(store.language)
        .environment(\.layoutDirection,store.language.rightToLeft ? .rightToLeft : .leftToRight)
        .ignoresSafeArea()
        .frame(minWidth:Self.smallest.width,maxWidth:.infinity,minHeight:Self.smallest.height,maxHeight:.infinity)
        .foregroundStyle(Color.paper)
        .background(Color.ground.ignoresSafeArea())
        .environment(\.colorScheme,.dark)
        .tint(Color.signal)
        .onAppear { store.loadScene() }
        .onReceive(clock) { _ in store.refresh() }
        .sheet(isPresented:Binding(get:{!store.openApps.isEmpty},set:{ if !$0 { store.closeApps(.cancel) } })) { OpenAppsPanel(store:store).interactiveDismissDisabled(store.quitting) }
        .sheet(isPresented:Binding(get:{!store.earlier.isEmpty},set:{ if !$0, !store.earlier.isEmpty { store.keepEarlier() } })) { EarlierPanel(store:store).interactiveDismissDisabled() }
        .alert("Nexora",isPresented:Binding(get:{store.problem != nil},set:{if !$0 { store.problem=nil }})) {
            if let log = store.problemLog { Button(tr("Copy Details")) { store.copy(log) } }
            Button(tr("OK"),role:.cancel) {}
        } message: { Text(tr:store.problem ?? "") }
    }
}

/// The player's own last session. Until there is one, the Nexora strip, larger than the window.
struct Backdrop: View {
    @ObservedObject var store:Store
    var body:some View {
        GeometryReader { box in
            if let scene = store.scene {
                Image(nsImage:scene).resizable().interpolation(.high).aspectRatio(contentMode:.fill)
                    .frame(width:box.size.width,height:box.size.height).clipped()
                    .overlay(LinearGradient(stops:[.init(color:.black.opacity(0.18),location:0),.init(color:.black.opacity(0.10),location:0.35),.init(color:Color.ground.opacity(0.92),location:0.84),.init(color:Color.ground,location:1)],startPoint:.top,endPoint:.bottom))
            } else {
                NexoraStrip().frame(width:box.size.height*0.98,height:box.size.height*0.98)
                    .position(x:box.size.width*0.80,y:box.size.height*0.33)
                    .frame(width:box.size.width,height:box.size.height).clipped()
            }
        }.ignoresSafeArea().accessibilityHidden(true)
    }
}
