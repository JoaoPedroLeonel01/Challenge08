//
//  ContentView.swift
//  Testepacket
//
//  Created by Joao pedro Leonel on 25/09/25.
//

import SwiftUI
import SpeechToText
import NLModel

struct ContentView: View {
    
    ///Não tirar esse cometário, será usado mais pra frente para que ele reconehça somente falas em ingles para funcionar com o ml ML do grupo 6
    
    @StateObject var viewModel = SpeechToTextViewModel(service: SpeechToTextService(locale: Locale(identifier: "EN")))
    
//    @StateObject var viewModel = SpeechToTextViewModel()
    var NLModel = PredictText()
    
    @State var resultados: String = ""
    
    var body: some View {
        VStack {
            Button("Start Recording") {
                Task {
                   await viewModel.startRecording()
                }
                 
            }
            .padding()
            Button("Stop Recording"){
                Task {
                    print("Texto enviado: \(viewModel.transcript)")
                    if let output = NLModel.predictModel(input: viewModel.transcript) {
                        self.resultados = output
                    }
                    await viewModel.stopRecording()
                }
                
            }
            Text(viewModel.transcript)
            
            Spacer()
            
            Text(resultados)
        }
        .padding()
        VStack{
            
        }
        .padding()
    }
}
