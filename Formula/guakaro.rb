class Guakaro < Formula
  include Language::Python::Virtualenv

  desc "Drop-down terminal, ported from Guake"
  homepage "https://alvar01o.github.io/guakaro/"
  url "https://github.com/Alvar01o/guakaro/archive/refs/tags/v0.1.1.tar.gz"
  sha256 "551fd8011b9b6450e076df368b51ee3eb7e376e534620aabb0a47ae06c5a536a"
  license "GPL-2.0-or-later"

  depends_on "adwaita-icon-theme"
  depends_on "gettext"
  depends_on "glib"
  depends_on "gtk+3"
  depends_on "libyaml"
  depends_on :macos
  depends_on "py3cairo"
  depends_on "pygobject3"
  depends_on "python@3.15"
  depends_on "vte3"

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  def install
    venv = virtualenv_create(libexec, "python3.15", system_site_packages: true)
    venv.pip_install resources

    system "make", "generate-paths"
    (buildpath/"guake/_version.py").write "version = \"#{version}\"\n"
    system libexec/"bin/python", "-m", "guake.macos.settings"
    Pathname.glob("po/*.po") do |po|
      messages = buildpath/"guake/po"/po.basename(".po")/"LC_MESSAGES"
      messages.mkpath
      system "msgfmt", po, "-o", messages/"guake.mo"
    end

    ENV["GUAKARO_PYTHON"] = opt_libexec/"bin/python"
    ENV["GUAKARO_APP"] = prefix/"Guakaro.app"
    ENV["GUAKARO_VERSION"] = version.to_s
    ENV["GUAKARO_BIN_DIR"] = HOMEBREW_PREFIX/"bin"
    system "scripts/macos/make-app.sh"

    rm_r "guake/tests"
    (libexec/"app").install "guake"
    # A path file, unlike PYTHONPATH, does not affect the programs running in the terminal
    (venv.site_packages/"guakaro.pth").write "#{opt_libexec}/app\n"

    # The opt path does not change when the formula is upgraded
    (bin/"guakaro").write <<~SH
      #!/bin/sh
      export PATH="#{HOMEBREW_PREFIX}/bin:$PATH"
      exec "#{opt_libexec}/bin/python" -m guake.main "$@"
    SH
  end

  def caveats
    <<~EOS
      Open Guakaro with:
        open #{opt_prefix}/Guakaro.app

      Then press F12, or fn+F12 on most Mac keyboards, to show or hide it.
      Turn on "Start Guake at login" in the preferences to always have it ready.
    EOS
  end

  test do
    # GTK can not start in the sandbox, which has no access to the display
    script = <<~PYTHON
      import yaml
      from guake._version import version
      from guake.macos.settings import settings_backend, settings_file
      settings_backend()
      assert settings_file().parent.is_dir()
      print(version)
    PYTHON
    assert_equal version.to_s, shell_output("#{libexec}/bin/python -c '#{script}'").strip
    assert_path_exists prefix/"Guakaro.app/Contents/MacOS/guakaro"
  end
end
