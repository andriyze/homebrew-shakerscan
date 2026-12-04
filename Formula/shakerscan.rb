# Rendered by client/homebrew/render_formula.py for a published client version and pushed to
# the andriyze/homebrew-shakerscan tap as Formula/shakerscan.rb.
class Shakerscan < Formula
  desc "MCP adapter and Hunt CLI for a ShakerScan instance"
  homepage "https://shakerscan.com"
  url "https://files.pythonhosted.org/packages/4b/c0/ea6dc4b81aacc0f7cb7d8981121c36316f8c043cf2b9433d8558c416a0a7/shakerscan-0.16.1.tar.gz"
  sha256 "516fbd69e09794f6bef5c9c0ef382aca73dfffbc6e78a7a6a10983e01646cdde"
  license "AGPL-3.0-only"

  depends_on "python@3.13"

  # Pure Python: install the package tree and a launcher that runs it with the formula's
  # interpreter. No virtualenv and no build backend at install time. The client's one dependency,
  # python-fido2 (a USB security key's touch), is not installed here; the client says so when a
  # touch is asked for.
  def install
    libexec.install "src/shakerscan"
    python = Formula["python@3.13"].opt_bin/"python3.13"
    (bin/"shakerscan").write <<~SH
      #!/bin/sh
      exec "#{python}" -c 'import sys; sys.path.insert(0, "#{libexec}"); from shakerscan.cli import main; sys.exit(main())' "$@"
    SH
  end

  def caveats
    <<~EOS
      This install cannot use a USB security key (python-fido2 is not in the formula), so it
      cannot answer a touch. Where an Enterprise gateway requires a security key touch for
      decisions from terminals, install the client with pipx or uv instead:
        pipx install shakerscan
        uv tool install shakerscan
      `shakerscan doctor` says whether your gateway requires the touch.
    EOS
  end

  test do
    assert_match "shakerscan client 0.16.1", shell_output("#{bin}/shakerscan version")
    assert_match "usage: shakerscan mcp", shell_output("#{bin}/shakerscan mcp --help")
  end
end
