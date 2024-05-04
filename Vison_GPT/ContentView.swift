import SwiftUI
import RealityKit
import RealityKitContent



struct OllamaResponse :  Codable{
    var model:String
    var prompt: String
}

func ollama(userinput:String) -> Task<String,Error> {
    return Task {
        let url = URL(string: "https://aac5-2001-8f8-1669-dfa-ecc7-adf-d88c-54b5.ngrok-free.app/api/generate")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let userres = OllamaResponse(model:"llama3",prompt:userinput)
        let rawData = try JSONEncoder().encode(userres)
        request.httpBody = rawData
        
        guard let (data, _) = try? await URLSession.shared.upload(for: request, from: rawData),
        let value = String(data: data, encoding: .utf8) else {
            return ""
        }
        let resList = data.split(separator: 10)
        var resStr:String = ""
        for k in resList {
            if k.count > 0 {
                if let kDict = try? JSONSerialization.jsonObject(with: k, options: []) as? [String: Any],
                   let response = kDict["response"] as? String {
                    resStr += response
                }
            }
        }
        return resStr
    }
}

struct ContentView: View {
    @State private var prompt: String = ""
    @State private var res: String = ""
    
    var body: some View {
        VStack {
            Model3D(named: "Scene", bundle: realityKitContentBundle)
                .padding(.bottom, 50)

            Text("Ollama Demo")
            TextField("Enter your query", text: $prompt)
                .padding()

            Button("Send") {
                Task {
                    res = try await ollama(userinput:prompt).value
                }
            }
            .padding()

            Text(res)
                .padding()
        
        }
    }
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
#endif
