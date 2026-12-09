PKG_CODE="SSTlinks"
VERSION="2.30"
URL="https://links.twibright.com/download/links-2.30.tar.gz"
SHA256="7f0d54f4f7d1f094c25c9cbd657f98bc998311122563b1d757c9aeb1d3423b9e"

build_links() {
    banner "Building: links ${VERSION}"
    local dest="${STAGING}/links"
    rm -rf "$dest" "${WORK}/links-${VERSION}"

    ensure_deps links

    download "${URL}" "${SOURCES}/links-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/links-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/links-${VERSION}.tar.gz"

    # Custom build — links uses autoconf 2.13 which does NOT support
    # VAR=value as configure arguments (treats them as host specifications,
    # causing "can only configure for one host and one target at a time").
    # Must set variables in the environment instead.
    local build_dir="${WORK}/links-build"
    rm -rf "${build_dir}"
    mkdir -p "${build_dir}"
    cd "${build_dir}"

    # Load shared SST cross-compile cache (provides ac_cv_header_linux_*
    # presets, so links' configure doesn't detect Linux-only headers on
    # the Debian build host — this retired the post-configure config.h
    # sed in commit 6bdb223).
    source_sst_cache

    log "  Configuring links..."
    CC="${CC}" \
    CXX="${CXX}" \
    AR="${AR}" \
    AS="${AS}" \
    LD="${LD}" \
    RANLIB="${RANLIB}" \
    STRIP="${STRIP}" \
    NM="${NM}" \
    CPPFLAGS="${COMMON_CPPFLAGS}" \
    CFLAGS="${COMMON_CFLAGS}" \
    CXXFLAGS="${COMMON_CFLAGS}" \
    LDFLAGS="${COMMON_LDFLAGS}" \
    LIBS="${COMMON_LIBS}" \
    "${WORK}/links-${VERSION}/configure" \
        --host="${TARGET}" \
        --build="${BUILD}" \
        --prefix="${PREFIX}" \
        --without-x \
        --with-ssl="${SYSROOT}${PREFIX}" \
        > "${LOGS}/links-configure.log" 2>&1 \
    || {
        log "  Configure FAILED. Last 50 lines:"
        tail -50 "${LOGS}/links-configure.log"
        # Preserve autoconf's config.log so the actual conftest compile
        # error behind 'checking for OpenSSL... no' is recoverable from
        # the build-logs tarball on failure.
        if [ -f config.log ]; then
            cp config.log "${LOGS}/links-autoconf-config.log"
        fi
        return 1
    }

    log "  Building links..."
    logged_make "${LOGS}/links-make.log" -j"${NPROC}"

    log "  Installing links to staging..."
    logged_make "${LOGS}/links-install.log" install DESTDIR="${dest}"

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/links"
}
