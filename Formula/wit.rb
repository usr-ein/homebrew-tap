class Wit < Formula
  desc "Command-line tools to manipulate Wii and GameCube ISO images"
  homepage "https://wit.wiimm.de/"
  url "https://wit.wiimm.de/download/wit-v3.05a-r8638-mac.tar.gz"
  sha256 "670fd1920eb0390ecdc2553942df71f0ced43c63c8e83588a23705b569d25213"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://wit.wiimm.de/download.html"
    regex(/href=.*?wit[._-]v?(\d+(?:\.\d+)+[a-z]?)[._-]r\d+[._-]mac\.t/i)
  end

  # Upstream ships prebuilt universal (x86_64 + arm64) binaries for macOS.
  depends_on :macos

  def install
    libexec.install "bin/wit", "bin/wwt"
    bin.install "bin/wdf"
    # wdf-cat and wdf-dump are wdf invoked under another name
    # (upstream's install.sh hard-links them to wdf).
    bin.install_symlink "wdf" => "wdf-cat"
    bin.install_symlink "wdf" => "wdf-dump"

    # The arm64 slices ship with an invalid ad-hoc signature, so macOS
    # SIGKILLs them on launch. Re-sign them ad-hoc.
    [libexec/"wit", libexec/"wwt", bin/"wdf"].each do |f|
      system "codesign", "--force", "--sign", "-", f
    end

    pkgshare.install Dir["share/*.txt"]
    doc.install Dir["doc/*"]

    # On macOS the binaries only auto-search /usr/local/share/wit and ./ for
    # the title database, so point them at ours through WIT_OPT / WWT_OPT.
    # The user's own options come after ours, so e.g. `-T/` still overrides.
    { "wit" => "WIT_OPT", "wwt" => "WWT_OPT" }.each do |prog, var|
      (bin/prog).write <<~SH
        #!/bin/sh
        #{var}="--titles=#{opt_pkgshare}/titles.txt ${#{var}}" exec "#{opt_libexec}/#{prog}" "$@"
      SH
      chmod 0755, bin/prog
    end
  end

  test do
    assert_match "v#{version}", shell_output("#{bin}/wit version")
    assert_match "v#{version}", shell_output("#{bin}/wwt version")
    assert_match "wdf-cat v#{version}", shell_output("#{bin}/wdf-cat --version")
    assert_match "RMCC01 = Mario Kart Wii", shell_output("#{bin}/wit TITLES")
    assert_match "RMCC01 = Mario Kart Wii", shell_output("#{bin}/wwt TITLES")
  end
end
