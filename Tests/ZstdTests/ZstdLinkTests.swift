import XCTest
import Zstd

final class ZstdLinkTests: XCTestCase {
  func testConstants() throws {
    print(Zstd.version.string)
    print(Zstd.versionNumber)

    print(Zstd.CompressionLevel.min)
    print(Zstd.CompressionLevel.max)
    print(Zstd.CompressionLevel.default)

    print("compressionInputBufferSize", Zstd.compressionInputBufferSize)
    print("compressionOutputBufferSize", Zstd.compressionOutputBufferSize)
    print("decompressionInputBufferSize", Zstd.decompressionInputBufferSize)
    print("decompressionOutputBufferSize", Zstd.decompressionOutputBufferSize)

    print(try Zstd.CompressionParameter.compressionLevel.bounds.get())
    print(try Zstd.CompressionParameter.nbWorkers.bounds.get())

  }
}
