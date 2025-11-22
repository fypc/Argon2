const libargon2 = joinpath(@__DIR__, "usr", "lib", "libargon2.dylib")

function check_deps()
    if !isfile(libargon2)
        error("Argon2 library not found. Please run Pkg.build(\"Argon2\").")
    end
end
