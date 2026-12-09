# Links 2.30 for Solaris 7 SPARC

The Sunstorm package recipe is in `recipes/links`. It builds from the
[Twibright Links 2.30 archive](https://links.twibright.com/download/links-2.30.tar.gz)
and verifies its SHA-256 before unpacking it. See `COPYING` and the source
headers for the release's license terms.

The GitHub fork parent contains an import of the exact Twibright release
archive. The Sunstorm branch keeps the unpacked upstream files and the
Solaris recipe. The pipeline's DAG and standalone builder select the same
recipe tree through their shared lock.
