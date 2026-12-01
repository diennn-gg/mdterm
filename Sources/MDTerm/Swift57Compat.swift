import Darwin
import Foundation

/*
 * Shims that let MDTerm compile with Xcode 14 / Swift 5.7 (the newest toolchain on
 * macOS 12). Newer compilers ship these APIs themselves, so each shim is compiled
 * only when the toolchain lacks it.
 */
#if !compiler(>=5.9)
extension MainActor {
    /// Runs `operation` synchronously on the main actor; traps when called off the main thread.
    static func assumeIsolated<T>(_ operation: @MainActor () throws -> T) rethrows -> T {
        precondition(Thread.isMainThread, "MainActor.assumeIsolated called off the main thread")
        return try withoutActuallyEscaping(operation) { body in
            try unsafeBitCast(body, to: (() throws -> T).self)()
        }
    }
}
#endif

#if !compiler(>=5.8)
@_silgen_name("proc_pidinfo")
func proc_pidinfo(_ pid: Int32, _ flavor: Int32, _ arg: UInt64,
                  _ buffer: UnsafeMutableRawPointer?, _ bufferSize: Int32) -> Int32

@_silgen_name("proc_listallpids")
func proc_listallpids(_ buffer: UnsafeMutableRawPointer?, _ bufferSize: Int32) -> Int32

@_silgen_name("proc_pidfdinfo")
func proc_pidfdinfo(_ pid: Int32, _ fd: Int32, _ flavor: Int32,
                    _ buffer: UnsafeMutableRawPointer?, _ bufferSize: Int32) -> Int32

@_silgen_name("proc_listchildpids")
func proc_listchildpids(_ ppid: Int32, _ buffer: UnsafeMutableRawPointer?, _ bufferSize: Int32) -> Int32
#endif
