## stdio
[stdio buffers both input and output](https://circuitlabs.net/buffered-i-o-stdio-library-vs-unbuffered-i-o-sys-calls/)

### stdio buffering (glibc defaults):
stdout:
- if connected to terminal (isatty) -> line buffered
- else (file, pipe, socket) -> fully buffered

stderr:
- unbuffered

stdin:
- line buffered by the terminal itself (cannonical mode), not stdio

### workarounds
- change buffering mode
- fflush()
- direct read() and write() syscalls


## Behavior of fgets

Involves 2 buffers
1. User allocated buffer
2. Internal buffer (fixed size) to hold characters from `read()` since they are consumed from the `FILE`

### Why 2 buffers
read() returns as many or fewer bytes than requested\
it may consume the data (removing it) from the source

file -> advances offset\
pipe / terminal -> removes data\
socket -> consumes data

We dont know where is the next \n and we cant ask kernel to return only upto it\
so additional bytes (remaining after copying to user buffer) must be stored somewhere (internal buffer)

### Gaurantees any one of the following
- User buffer filled with text
- text upto first \n found within user buffer
- EOF reached

may invoke read() syscall multiple times until one of the gaurantees are met

### Circular Buffers
[Circular Buffer](https://en.wikipedia.org/wiki/Circular_buffer) is a great data structure for implementing a fixed size queue with constant time operations\
Suitable for the internal buffer holding additional bytes when needed

