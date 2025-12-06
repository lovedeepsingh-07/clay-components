BUILD_DIR := "build"
BINARY := "clay-components"
PUBLIC_DIR := "public"
TOOLCHAIN_FILE := env_var('PWD') + "/.build/mingw-w64-toolchain.cmake"
BUILD_TYPE := "Release"
export EM_CACHE := env_var('HOME') + '/.cache/emscripten'

default:
	@just -l

setup:
	nix run .#setup

build-raylib:
	@mkdir -p {{BUILD_DIR}}/windows/raylib/install
	@cmake -G Ninja -S deps/raylib -B {{BUILD_DIR}}/windows/raylib \
		-DCMAKE_INSTALL_PREFIX={{BUILD_DIR}}/windows/raylib/install \
		-DCMAKE_INSTALL_LIBDIR=lib \
		-DBUILD_EXAMPLES=OFF \
		-DCMAKE_TOOLCHAIN_FILE={{TOOLCHAIN_FILE}} \
		-DCMAKE_BUILD_TYPE={{BUILD_TYPE}}
	@cmake --build ./{{BUILD_DIR}}/windows/raylib
	@cmake --install ./{{BUILD_DIR}}/windows/raylib

build: build-raylib
	ninja -f .build/windows.ninja

build-raylib-web:
	@mkdir -p {{BUILD_DIR}}/web/raylib/install
	@emcmake cmake -G Ninja -S deps/raylib -B {{BUILD_DIR}}/web/raylib \
		-DCMAKE_INSTALL_PREFIX={{BUILD_DIR}}/web/raylib/install \
		-DCMAKE_INSTALL_LIBDIR=lib \
		-DBUILD_EXAMPLES=OFF \
		-DCMAKE_BUILD_TYPE={{BUILD_TYPE}}
	@cmake --build ./{{BUILD_DIR}}/web/raylib
	@cmake --install ./{{BUILD_DIR}}/web/raylib

build-web: build-raylib-web
	ninja -f .build/web.ninja
	mkdir -p {{BUILD_DIR}}/public
	cp {{BUILD_DIR}}/web/{{BINARY}}.* {{BUILD_DIR}}/public/
	cp -r {{PUBLIC_DIR}}/* {{BUILD_DIR}}/public/

serve: build-web
	live-server {{BUILD_DIR}}/public --port=3000

clean:
	rm -rf .ninja_log
	rm- rf build
