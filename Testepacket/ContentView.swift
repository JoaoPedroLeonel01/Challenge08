import SwiftUI
import SpeechToText
import NLModel

struct ContentView: View {
    
    ///Não tirar esse cometário, será usado mais pra frente para que ele reconehça somente falas em ingles para funcionar com o ml ML do grupo 6
    
    @StateObject var viewModel = SpeechToTextViewModel(service: SpeechToTextService(locale: Locale(identifier: "EN")))
    
    //  @StateObject var viewModel = SpeechToTextViewModel()
    
    var nlModel = PredictText()
    
    @State var resultados: String = ""
    @State private var isRecording = false
    
    var body: some View {
        // Usamos um ZStack para colocar uma cor de fundo que preenche toda a tela
        ZStack {
            // Cor de fundo escura para um visual mais moderno
            Color(red: 0.1, green: 0.1, blue: 0.15).ignoresSafeArea()
            
            VStack(spacing: 20) {
                // MARK: - Título
                Text("Gravador Inteligente")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                // MARK: - Caixa de Texto para Transcrição
                Text(viewModel.transcript.isEmpty ? "Sua fala aparecerá aqui..." : viewModel.transcript)
                    .font(.body)
                    .foregroundColor(viewModel.transcript.isEmpty ? .gray : .white)
                    .padding()
                    .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray, lineWidth: 1)
                    )
                
                // MARK: - Caixa de Texto para Resultados
                Text(resultados.isEmpty ? "Resultado da análise..." : resultados)
                    .font(.body)
                    .foregroundColor(resultados.isEmpty ? .gray : .green)
                    .padding()
                    .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
                    .background(Color.black.opacity(0.3))
                    .cornerRadius(12)
                
                // O Spacer empurra o botão para a parte inferior da tela
                Spacer()
                
                // MARK: - Botão Principal (Microfone)
                Button(action: {
                    toggleRecording()
                }) {
                    ZStack {
                        // Círculo de fundo
                        Circle()
                            .fill(isRecording ? Color.red : Color.blue)
                            .frame(width: 80, height: 80)
                            .shadow(color: .black.opacity(0.4), radius: 10, x: 0, y: 5)
                        
                        // Ícone que muda entre microfone e quadrado (stop)
                        Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                }
                
                // MARK: - Texto de Instrução
                Text(isRecording ? "Toque para parar a gravação" : "Toque no microfone para iniciar")
                    .foregroundColor(.gray)
                    .padding(.bottom, 20)
                
            }
            .padding()
        }
    }
    
    // MARK: - Funções de Controle
    private func toggleRecording() {
        isRecording.toggle()
        
        if isRecording {
            // Inicia a gravação
            resultados = "" // Limpa o resultado anterior
            Task {
                await viewModel.startRecording()
            }
        } else {
            // Para a gravação e processa o texto
            Task {
                print("Texto enviado: \(viewModel.transcript)")
                if let output = nlModel.predictModel(input: viewModel.transcript) {
                    self.resultados = output
                }
                await viewModel.stopRecording()
            }
        }
    }
}
