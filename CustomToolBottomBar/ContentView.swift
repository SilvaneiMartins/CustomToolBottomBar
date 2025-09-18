//
//  ContentView.swift
//  CustomToolBottomBar
//
//  Created by Silvanei Martins on 18/09/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var path: NavigationPath = .init()
    @State private var searchText: String = ""
    @FocusState private var isKeyboardActive: Bool
    
    var body: some View {
        NavigationStack(path: $path) {
            List {
                ForEach(1...5, id: \.self) {index in
                    NavigationLink(value: "iCloud + Assinatura") {
                        Text("iCloud + Assinatura \(index)")
                    }
                }
            }
            .scrollIndicators(.hidden)
            .navigationTitle("Caixa de Entrada")
            .navigationSubtitle("Última atualização - agora mesmo")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Opções", systemImage: "ellipsis") {
                        
                    }
                }
            }
            // Como o safeAreaBar está anexado à Pilha de Navegação Inteira, ele não enviará conteúdo para dentro do seu conteúdo e, como o tamanho máximo da barra inferior será 50, adicione um preenchimento inferior safeArea a cada visualização de navegação para resolver esse problema!
            .safeAreaPadding(.bottom, 50)
            .navigationDestination(for: String.self) { value in
                Text("Ver E-mail completo")
                    .navigationTitle(value)
            }
        }
        .safeAreaBar(edge: .bottom, spacing: 0) {
            /// A Visualização vazia não tem efeitos de desfoque suave!
            Text("")
                .blendMode(.destinationOut)
                .frame(height: 50)
        }
        .overlay(alignment: .bottom) {
            CustomBottomBar(path: $path, searchText: $searchText, isKeyboardActive: $isKeyboardActive) { isExpanded in
                Group {
                    ZStack {
                        Image(systemName: "line.3.horizontal.decrease")
                            .blurFade(!isExpanded)
                        
                        Image(systemName: "trash")
                            .blurFade(isExpanded)
                    }
                    
                    Group {
                        Image(systemName: "folder")
                        
                        Image(systemName: "arrowshape.turn.up.forward.fill")
                    }
                    .blurFade(isExpanded)
                }
                .font(.title2)
            } mainAction: {
                Image(systemName: isKeyboardActive ? "xmark" : "square.and.pencil")
                    .font(.title2)
                    .contentTransition(.symbolEffect)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onTapGesture {
                        if isKeyboardActive {
                            isKeyboardActive = false
                        } else {
                            print("White")
                        }
                    }
            }
        }
    }
}

struct CustomBottomBar<LeadingContent: View, MainAction: View>: View {
    @Binding var path: NavigationPath
    @Binding var searchText: String
    var isKeyboardActive: FocusState<Bool>.Binding
    @ViewBuilder var leadingContent: (_ isExpanded: Bool) -> LeadingContent
    @ViewBuilder var mainAction: MainAction
    @State private var bounce: CGFloat = 0
    
    var body: some View {
        GlassEffectContainer(spacing: 10) {
            HStack(spacing: 10) {
                /// Escondendo quando o teclado é expandido!
                Circle()
                    .foregroundStyle(.clear)
                    .frame(width: 50, height: 50)
                    .overlay(alignment: .leading) {
                        let layout = isExpanded ? AnyLayout(HStackLayout(spacing: 10)) : AnyLayout(ZStackLayout())
                        
                        layout {
                            ForEach(subviews: leadingContent(isExpanded)) { subview in
                                subview
                                    .frame(width: 50, height: 50)
                            }
                        }
                        /// Inicio
                        .blurFade(!isKeyboardActive.wrappedValue)
                        /// Fim
                        .modifier(ScaleModifier(bounce: bounce))
                    }
                    .zIndex(1000)
                    .transition(.blurReplace)
                    .blurFade(!isKeyboardActive.wrappedValue)
                
                /// Barra de pesquisa
                GeometryReader {
                    let size = $0.size
                    /// Dimensionando a barra de pesquisa para se esconder atrás do conteúdo principal!
                    /// Já que 50 é a largura mínima!
                    let scale = 50 / size.width
                    
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                        
                        TextField("Pesquisar", text: $searchText)
                            .submitLabel(.search)
                            .focused(isKeyboardActive)
                        
                        Image(systemName: "mic.fill")
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 5)
                    .frame(width: size.width, height: size.height)
                    .geometryGroup()
                    /// Inicio
                    .blurFade(!isExpanded)
                    .scaleEffect(isExpanded ? scale : 1, anchor: .topLeading)
                    /// Fim
                    .glassEffect(.regular.interactive(), in: .capsule)
                    .blurFade(!isExpanded)
                    .scaleEffect(isExpanded ? scale : 1, anchor: .leading)
                    .offset(x: isExpanded ? -50 : 0)
                }
                .frame(height: 50)
                /// 50 de largura, 10 de espaçamento
                .padding(.leading, isKeyboardActive.wrappedValue ? -60 : 0)
                /// Desabilitando a interação quando expandido
                .disabled(isExpanded)
                
                /// Visão da Ação Principal
                /// Com sempre fica em qualquer tela
                mainAction
                    .frame(width: 50, height: 50)
                    .glassEffect(.regular.interactive(), in: .circle)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, isKeyboardActive.wrappedValue ? 15 : 0)
        .animation(.smooth(duration: 0.3, extraBounce: 0), value: isKeyboardActive.wrappedValue)
        .animation(.bouncy, value: isExpanded)
        .onChange(of: isExpanded) { oldValue, newValue in
            withAnimation {
                bounce += 1
            }
        }
    }
    
    var isExpanded: Bool {
        !path.isEmpty
    }
}

extension View {
    /// Desfoque fade in/out
    @ViewBuilder
    func blurFade(_ status: Bool) -> some View {
        self
            .blur(radius: status ? 0 : 5)
            .opacity(status ? 1 : 0)
    }
}

struct ScaleModifier: ViewModifier, Animatable {
    var bounce: CGFloat
    var animatableData: CGFloat {
        get { bounce }
        set { bounce = newValue }
    }
    
    func body(content: Content) -> some View {
        content
            .compositingGroup()
            .blur(radius: loopProgress * 5)
            /// Inicio
            .offset(x: loopProgress * 15, y: loopProgress * 8)
            /// Fim
            .glassEffect(.regular.interactive(), in: .capsule)
            .scaleEffect(1 + (loopProgress * 0.38), anchor: .center)
            
    }
    
    /// Retorna um progresso de 0 a 1 e de 1 a 0 sempre que o salto é aumentado!
    var loopProgress:  CGFloat {
        let moddedBounce = bounce.truncatingRemainder(dividingBy: 1)
        let value = moddedBounce > 0.5 ? 1 - moddedBounce : moddedBounce
        return value * 2
    }
}

#Preview {
    ContentView()
}
