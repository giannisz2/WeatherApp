//
//  ContentView.swift
//  WeatherApp_macOS
//
//  Created by Γιάννης Ζερμπίνος on 3/11/25.
//

import SwiftUI


// Helper function
func gradientStops(
    from start: Color,
    to end: Color,
    steps: Int,
    startPercent: Double,   // always 0
    endPercent: Double,     // always 1
    bluePortion: Double    // 70% blue
) -> [Gradient.Stop] {
    guard
        let startComponents = start.cgColor?.components,
        let endComponents = end.cgColor?.components,
        startComponents.count >= 3,
        endComponents.count >= 3
    else {
        return [
            Gradient.Stop(color: .blue, location: 0.0),
            Gradient.Stop(color: .white, location: 1.0)
        ]
    }

    return (0...steps).map { i in
        let t = Double(i) / Double(steps) // 0 → 1

        // Map t into your custom portion: first `bluePortion` is blue fade, last `1-bluePortion` is white
        let location = startPercent + t * (endPercent - startPercent)
        let factor = min(location / bluePortion, 1.0) // 0→1 over blue portion

        let color = Color(
            red: startComponents[0] + factor * (endComponents[0] - startComponents[0]),
            green: startComponents[1] + factor * (endComponents[1] - startComponents[1]),
            blue: startComponents[2] + factor * (endComponents[2] - startComponents[2])
        )

        return Gradient.Stop(color: color, location: CGFloat(location))
    }
}

struct SunRaysBackground: View {
    @State private var shimmer = false

    var body: some View {
        ZStack {
            // Sky gradient base
            Color.clear.ignoresSafeArea()

            // Rays covering the whole screen
            GeometryReader { geo in
                ZStack {
                    ForEach(0..<30) { i in
                        Ray(angle: Double(i) * 3 - 45, screenSize: geo.size)
                            .opacity(shimmer ? Double.random(in: 0.3...0.7) : Double.random(in: 0.2...0.6))
                            .animation(
                                .easeInOut(duration: Double.random(in: 2.5...4))
                                    .repeatForever(autoreverses: true),
                                value: shimmer
                            )
                    }
                }
                .onAppear { shimmer = true }
            }
        }
    }
}

struct Ray: View {
    var angle: Double
    var screenSize: CGSize

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        Color.yellow.opacity(Double.random(in: 0.4...0.6)),
                        .clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: max(screenSize.width, screenSize.height) * 3, // super long to cover
                   height: Double.random(in: 3...6))
            .rotationEffect(.degrees(angle))
            .blur(radius: Double.random(in: 2...5))
            .shadow(color: Color.yellow.opacity(0.3), radius: 8, x: 0, y: 0)
            .offset(x: screenSize.width/2, y: -screenSize.height/2) // origin off-screen upper-right
    }
}

struct StarsBackground: View {
    @State private var twinkle = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<100, id: \.self) { i in
                    Circle()
                        .fill(Color.white)
                        .frame(width: Double.random(in: 1...3), height: Double.random(in: 1...3))
                        .position(x: Double.random(in: 0...geo.size.width),
                                  y: Double.random(in: 0...geo.size.height))
                        .opacity(twinkle ? Double.random(in: 0.2...1.0) : Double.random(in: 0.0...0.6))
                        .animation(
                            .easeInOut(duration: Double.random(in: 1...3))
                                .repeatForever(autoreverses: true),
                            value: twinkle
                        )
                }
            }
            .onAppear { twinkle = true }
        }
        .ignoresSafeArea()
        .background(Color.clear)
    }
}



struct ContentView: View {
    @State private var color1: Color = .blue
    @State private var color2: Color = .white
    @State private var isPressed = false   // for button animation
    @State private var rotationAngle: Double = 0
    @State private var iconColor: Color = .orange
    
    
    var body: some View {
        ZStack{
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: color1, location: 0.0),       // top is black
                    .init(color: color1.opacity(1.0), location: 0.4), // still mostly black
                    .init(color: color2.opacity(1.0), location: 1.0) // bottom subtle purple
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: color1) // animates when colors change
            
            if color1 == .blue {
                SunRaysBackground()
            } else {
                StarsBackground()
            }
            let textColor = (color1 == .blue) ? Color.white : Color.yellow.opacity(0.8)
            let forecastColor = (color1 == .blue) ? Color.white : Color.yellow.opacity(0.9)
            
            HStack {
                    VStack {
                        Text("Athens, ATH").font(.system(size: 32, weight: .medium, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.top, 10)
                        
                        Image(systemName: color1 == .black ? "moon.fill" : "sun.min.fill")
                            .resizable()
                            .frame(width: 100, height: 100)
                            .foregroundColor(iconColor)
                            .rotationEffect(.degrees(color1 == .blue ? rotationAngle : 0)) // only rotate sun
                            .onAppear {
                                if color1 == .blue {
                                    // Animate only if sun
                                    withAnimation(
                                        Animation.linear(duration: 4)
                                            .repeatForever(autoreverses: false)
                                    ) {
                                        rotationAngle = 360
                                    }
                                }
                            }
                        Text("32°C").font(.system(size: 32, weight: .thin, design: .monospaced))
                            .foregroundColor(.white)
                        
                        HStack{
                            VStack{
                                Text("MON").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(textColor)
                                Text("31°C").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(forecastColor)
                            }.padding(.trailing, 10)
                            VStack{
                                Text("TUE").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(textColor)
                                Text("29°C").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(forecastColor)
                            }.padding(.trailing, 10)
                            VStack{
                                Text("WED").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(textColor)
                                Text("30°C").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(forecastColor)
                            }.padding(.trailing, 10)
                            VStack{
                                Text("THU").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(textColor)
                                Text("30°C").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(forecastColor)
                            }.padding(.trailing, 10)
                            VStack{
                                Text("FRI").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(textColor)
                                Text("31°C").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(forecastColor)
                            }.padding(.trailing, 10)
                            VStack{
                                Text("SAT").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(textColor)
                                Text("31°C").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(forecastColor)
                            }.padding(.trailing, 10)
                            VStack{
                                Text("SUN").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(textColor)
                                Text("31°C").font(.system(size: 32, weight: .light, design: .default)).foregroundColor(forecastColor)
                            }.padding(.trailing, 10)
                        }.padding(.top, 20)
                        Spacer()
                        Button {
                            // theme toggle
                            withAnimation(.easeInOut(duration: 0.5)) {
                                color1 = (color1 == .blue) ? .black : .blue
                                color2 = (color2 == .white) ? .purple : .white
                            }

                            // press animation
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.4)) {
                                isPressed = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                withAnimation(.spring()) { isPressed = false }
                            }

                            // sun icon color toggle
                            iconColor = (iconColor == .orange) ? .white : .orange

                            // sun rotation
                            if color1 == .black { rotationAngle = 0 }
                            else {
                                withAnimation(Animation.linear(duration: 4).repeatForever(autoreverses: false)) {
                                    rotationAngle = 360
                                }
                            }

                        } label: {
                            Text(color1 == .blue ? "Change to Night" : "Change to Day")
                                .font(.headline)
                                .frame(width: 200, height: 60)
                                .background(color1 == .blue ? Color.orange : Color.blue.opacity(0.7))
                                .foregroundColor(.white)
                                .cornerRadius(12)
                                .shadow(radius: 5)
                                .scaleEffect(isPressed ? 0.9 : 1.0)
                        }

                    }.padding()
                }
        }
    }
}

#Preview {
    ContentView()
}
