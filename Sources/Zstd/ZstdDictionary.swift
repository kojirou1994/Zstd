import CZstd

public final class ZstdCompressionDictionary {
  @usableFromInline
  internal let op: OpaquePointer

  @inlinable
  @_alwaysEmitIntoClient
  public init(buffer: any ContiguousBytes, compressionLevel: Zstd.CompressionLevel) throws(ZstdError) {
    op = try buffer.withUnsafeBytes { buffer in
      ZSTD_createCDict(buffer.baseAddress, buffer.count, compressionLevel.rawValue)
    }
    .zstdUnwrap()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public init(compressionLevel: Zstd.CompressionLevel) throws(ZstdError) {
    op = try ZSTD_createCDict(nil, 0, compressionLevel.rawValue).zstdUnwrap()
  }

  @inlinable
  @_alwaysEmitIntoClient
  deinit {
    ZSTD_freeCDict(op)
  }

  @inlinable
  @_alwaysEmitIntoClient
  public var size: Int {
    ZSTD_sizeof_CDict(op)
  }
}

public final class ZstdDecompressionDictionary {
  @usableFromInline
  internal let op: OpaquePointer

  @inlinable
  @_alwaysEmitIntoClient
  public init(buffer: any ContiguousBytes) throws(ZstdError) {
    op = try buffer.withUnsafeBytes { buffer in
      ZSTD_createDDict(buffer.baseAddress, buffer.count)
    }
    .zstdUnwrap()
  }

  @inlinable
  @_alwaysEmitIntoClient
  deinit {
    ZSTD_freeDDict(op)
  }

  @inlinable
  @_alwaysEmitIntoClient
  public var id: UInt32 {
    ZSTD_getDictID_fromDDict(op)
  }

  @inlinable
  @_alwaysEmitIntoClient
  public var size: Int {
    ZSTD_sizeof_DDict(op)
  }
}
