import CZstd

public struct ZstdCompressionContext: ~Copyable {

  @usableFromInline
  internal let context: OpaquePointer

  @inlinable
  @_alwaysEmitIntoClient
  public init() throws(ZstdError) {
    context = try ZSTD_createCCtx().zstdUnwrap()
  }

  @inlinable
  @_alwaysEmitIntoClient
  deinit {
    ZSTD_freeCCtx(context)
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func compress(src: any ContiguousBytes, dst: UnsafeMutableRawBufferPointer, compressionLevel: Zstd.CompressionLevel) throws(ZstdError) -> Int {
    try valueOrZstdError {
      src.withUnsafeBytes { src in
        ZSTD_compressCCtx(context, dst.baseAddress, dst.count, src.baseAddress, src.count, compressionLevel.rawValue)
      }
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func compress2(src: any ContiguousBytes, dst: UnsafeMutableRawBufferPointer) throws(ZstdError) -> Int {
    try valueOrZstdError {
      src.withUnsafeBytes { src in
        ZSTD_compress2(context, dst.baseAddress, dst.count, src.baseAddress, src.count)
      }
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func compress(src: any ContiguousBytes, dst: UnsafeMutableRawBufferPointer, dictionary: any ContiguousBytes, compressionLevel: Zstd.CompressionLevel) throws(ZstdError) -> Int {
    try valueOrZstdError {
      src.withUnsafeBytes { src in
        dictionary.withUnsafeBytes { dictionary in
          ZSTD_compress_usingDict(context, dst.baseAddress, dst.count, src.baseAddress, src.count, dictionary.baseAddress, dictionary.count, compressionLevel.rawValue)
        }
      }
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func compress(src: any ContiguousBytes, dst: UnsafeMutableRawBufferPointer, dict: ZstdCompressionDictionary) throws(ZstdError) -> Int {
    try valueOrZstdError {
      src.withUnsafeBytes { src in
        ZSTD_compress_usingCDict(context, dst.baseAddress, dst.count, src.baseAddress, src.count, dict.op)
      }
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func compressStream(inBuffer: inout Zstd.InBuffer, outBuffer: inout Zstd.OutBuffer) throws(ZstdError) -> Int {
    try valueOrZstdError {
      ZSTD_compressStream(context, &outBuffer, &inBuffer)
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func flushStream(outBuffer: inout Zstd.OutBuffer) throws(ZstdError) -> Int {
    try valueOrZstdError {
      ZSTD_flushStream(context, &outBuffer)
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func endStream(outBuffer: inout Zstd.OutBuffer) throws(ZstdError) -> Int {
    try valueOrZstdError{
      ZSTD_endStream(context, &outBuffer)
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func compressStream2(inBuffer: inout Zstd.InBuffer, outBuffer: inout Zstd.OutBuffer, endOp: Zstd.EndDirective) throws(ZstdError) -> Int {
    try valueOrZstdError {
      ZSTD_compressStream2(context, &outBuffer, &inBuffer, endOp)
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func set<T: FixedWidthInteger>(_ value: T, for param: Zstd.CompressionParameter) throws(ZstdError) {
    try nothingOrZstdError {
      ZSTD_CCtx_setParameter(context, param, Int32(value))
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func set<T: RawRepresentable>(_ value: T,  for param: Zstd.CompressionParameter) throws(ZstdError) where T.RawValue: FixedWidthInteger {
    try set(value.rawValue, for: param)
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func set(_ value: Bool, for param: Zstd.CompressionParameter) throws(ZstdError) {
    try set(value ? 1 as Int32 : 0, for: param)
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func set(pledgedSrcSize: UInt64) throws(ZstdError) {
    try nothingOrZstdError {
      ZSTD_CCtx_setPledgedSrcSize(context, pledgedSrcSize)
    }.get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public func reset(directive: Zstd.ResetDirective) throws(ZstdError) {
    try nothingOrZstdError {
      ZSTD_CCtx_reset(context, directive)
    }.get()
  }

  @usableFromInline
  internal var referencedDictionary: ZstdCompressionDictionary?

  @inlinable
  @_alwaysEmitIntoClient
  public mutating func load(dictionary: any ContiguousBytes) throws(ZstdError) {
    try nothingOrZstdError {
      dictionary.withUnsafeBytes { buffer in
        ZSTD_CCtx_loadDictionary(context, buffer.baseAddress, buffer.count)
      }
    }
    .map {
      referencedDictionary = nil
    }
    .get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public mutating func ref(dictionary: ZstdCompressionDictionary) throws(ZstdError) {
    try nothingOrZstdError {
      ZSTD_CCtx_refCDict(context, dictionary.op)
    }
    .map {
      referencedDictionary = dictionary
    }
    .get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public mutating func ref(prefix: UnsafeRawBufferPointer) throws(ZstdError) {
    try nothingOrZstdError {
      ZSTD_CCtx_refPrefix(context, prefix.baseAddress, prefix.count)
    }
    .map {
      referencedDictionary = nil
    }
    .get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public mutating func unloadDictionary() throws(ZstdError) {
    try nothingOrZstdError {
      ZSTD_CCtx_refCDict(context, nil)
    }
    .map {
      referencedDictionary = nil
    }
    .get()
  }

  @inlinable
  @_alwaysEmitIntoClient
  public var size: Int {
    ZSTD_sizeof_CCtx(context)
  }
}

// MARK: Helper
public extension ZstdCompressionContext {
  func compressStreamAll(inBuffer: inout Zstd.InBuffer, outBuffer: inout Zstd.OutBuffer, endOp: Zstd.EndDirective, body: (UnsafeRawBufferPointer) throws -> Void) throws {
    repeat {
      outBuffer.pos = 0
      let remaining = try compressStream2(inBuffer: &inBuffer, outBuffer: &outBuffer, endOp: endOp)
      try body(.init(start: outBuffer.dst, count: outBuffer.pos))
      if endOp == .end ? remaining == 0 : inBuffer.isCompleted {
        return
      }
    } while true
  }
}

// MARK: Experimental APIs
#if ZSTD_EXPERIMENTAL
public extension ZstdCompressionContext {
  @inlinable
  @_alwaysEmitIntoClient
  func value(for param: Zstd.CompressionParameter) throws(ZstdError) -> Int32 {
    var r: Int32 = 0
    return try nothingOrZstdError {
      ZSTD_CCtx_getParameter(context, param, &r)
    }
    .map { r }.get()
  }
}

extension ZstdCompressionContext {
  public struct Parameters: ~Copyable {

    @usableFromInline
    internal let params: OpaquePointer

    @inlinable
    @_alwaysEmitIntoClient
    public init() throws(ZstdError) {
      params = try ZSTD_createCCtxParams().zstdUnwrap()
    }

    @inlinable
    @_alwaysEmitIntoClient
    deinit {
      ZSTD_freeCCtxParams(params)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public func set<T: FixedWidthInteger>(_ value: T, for param: Zstd.CompressionParameter) throws(ZstdError) {
      try nothingOrZstdError {
        ZSTD_CCtxParams_setParameter(params, param, Int32(value))
      }.get()
    }

    @inlinable
    @_alwaysEmitIntoClient
    public func set<T: RawRepresentable>(_ value: T,  for param: Zstd.CompressionParameter) throws(ZstdError) where T.RawValue: FixedWidthInteger {
      try set(value.rawValue, for: param)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public func set(_ value: Bool, for param: Zstd.CompressionParameter) throws(ZstdError) {
      try set(value ? 1 as Int32 : 0, for: param)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public func value(for param: Zstd.CompressionParameter) throws(ZstdError) -> Int32 {
      var r: Int32 = 0
      return try nothingOrZstdError {
        ZSTD_CCtxParams_getParameter(params, param, &r)
      }
      .map { r }.get()
    }

    @inlinable
    @_alwaysEmitIntoClient
    public func reset() {
      ZSTD_CCtxParams_reset(params)
    }

    @inlinable
    @_alwaysEmitIntoClient
    public func estimateCompressionContextSize() throws(ZstdError) -> Int {
      assert(try! value(for: .nbWorkers) == 0)
      return try valueOrZstdError {
        ZSTD_estimateCCtxSize_usingCCtxParams(params)
      }.get()
    }

    @inlinable
    @_alwaysEmitIntoClient
    public func estimateCompressionStreamSize() throws(ZstdError) -> Int {
      assert(try! value(for: .nbWorkers) == 0)
      return try valueOrZstdError {
        ZSTD_estimateCStreamSize_usingCCtxParams(params)
      }.get()
    }

  }
}

extension ZstdCompressionContext {
  @inlinable
  @_alwaysEmitIntoClient
  public func set(parameters: borrowing Parameters) throws(ZstdError) {
    try nothingOrZstdError {
      ZSTD_CCtx_setParametersUsingCCtxParams(context, parameters.params)
    }.get()
  }
}

#endif
