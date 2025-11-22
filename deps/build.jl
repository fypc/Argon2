const depsdir = @__DIR__
const srcdir = joinpath(depsdir, "argon2-src")
const builddir = joinpath(depsdir, "usr")
const libdir = joinpath(builddir, "lib")

# Create directories
mkpath(libdir)

# Clone argon2 source if not present
if !isdir(srcdir)
    println("Cloning Argon2 source code...")
    run(`git clone https://github.com/P-H-C/phc-winner-argon2.git $srcdir`)
end

# Build the library
cd(srcdir) do
    # Clean previous builds
    run(`make clean`)

    # Build the library
    if Sys.isapple()
        run(`make`)
        # Copy the versioned dylib and create a symlink
        versioned_lib = "libargon2.1.dylib"
        cp(versioned_lib, joinpath(libdir, versioned_lib), force=true)

        # Create symlink from libargon2.dylib to libargon2.1.dylib
        symlink_path = joinpath(libdir, "libargon2.dylib")
        islink(symlink_path) && rm(symlink_path)
        symlink(versioned_lib, symlink_path)

        # Fix the install name
        libpath = joinpath(libdir, versioned_lib)
        run(`install_name_tool -id @rpath/libargon2.1.dylib $libpath`)
    elseif Sys.islinux()
        run(`make`)
        # Copy all shared library files
        for file in readdir(".")
            if startswith(file, "libargon2.so")
                cp(file, joinpath(libdir, file), force=true)
            end
        end
    elseif Sys.iswindows()
        # Windows build would require different approach
        error("Windows build not yet implemented. Please build manually or use WSL.")
    else
        error("Unsupported platform")
    end
end

# Write deps.jl file
open(joinpath(depsdir, "deps.jl"), "w") do f
    if Sys.isapple()
        libname = "libargon2.dylib"
    elseif Sys.islinux()
        libname = "libargon2.so"
    elseif Sys.iswindows()
        libname = "libargon2.dll"
    end

    write(f, """
    const libargon2 = joinpath(@__DIR__, "usr", "lib", "$libname")

    function check_deps()
        if !isfile(libargon2)
            error("Argon2 library not found. Please run Pkg.build(\\"Argon2\\").")
        end
    end
    """)
end

println("Argon2 library built successfully!")
