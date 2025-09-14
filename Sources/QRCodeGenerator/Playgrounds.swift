import Playgrounds
import Foundation

#Playground {
    let url = URL(string: "https://google.com")!
    let generator = QRCodeGenerator(url: url)
    let style = QRCodeStyle.default
    let result = try generator.image(with: style)
}
