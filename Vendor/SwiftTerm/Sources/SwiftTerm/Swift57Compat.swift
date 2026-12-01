//
// Back-ports of the SE-0370 buffer-pointer APIs (Swift 5.8+) so the library
// also compiles with Xcode 14 / Swift 5.7 on macOS 12.
//
#if !compiler(>=5.8)
extension UnsafeMutableBufferPointer {
    @inlinable
    func initializeElement(at index: Int, to value: Element) {
        precondition(index >= 0 && index < count)
        (baseAddress.unsafelyUnwrapped + index).initialize(to: value)
    }

    @inlinable
    @discardableResult
    func initialize<C: Collection>(fromContentsOf source: C) -> Int where C.Element == Element {
        let (_, written) = initialize(from: source)
        return written
    }

    @inlinable
    @discardableResult
    func deinitialize() -> UnsafeMutableRawBufferPointer {
        guard let base = baseAddress else { return UnsafeMutableRawBufferPointer(start: nil, count: 0) }
        let raw = base.deinitialize(count: count)
        return UnsafeMutableRawBufferPointer(start: raw, count: count * MemoryLayout<Element>.stride)
    }

    @inlinable
    func update(repeating value: Element) {
        assign(repeating: value)
    }
}
#endif
