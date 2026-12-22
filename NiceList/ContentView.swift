import SwiftUI
import Playgrounds

struct ContentView: View {
    var body: some View {
        Text("Hello, world!")
            .padding()
    }
}

extension ForEach {
    public init<Aux: RandomAccessCollection>(
        indicesOf data: Aux,
        @ContentBuilder content: @escaping (Data.Element) -> Content
    ) where Data == Aux.Indices, ID == Data.Element {
        self.init(data.indices, id: \.self, content: content)
    }

//    public init<A: RandomAccessCollection>(
//        indexId data: A,
//        @ContentBuilder content: @escaping (Data.Element) -> Content
//    ) where Data == EnumeratedSequence<Data>, ID == Data.Index {
////        self.init(data.enumerated(), id: \.offset, content: { _, val in content(val) })
//    }
}
