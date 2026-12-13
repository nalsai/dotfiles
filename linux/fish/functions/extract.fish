function extract --description "Expand or extract bundled & compressed files"
  for file in $argv
    if test -f $file
      echo -s "Extracting " (set_color --bold blue) $file (set_color normal)
      set -l src (path resolve $file)
      set -l dir (string replace -r '\.(tar\.gz|tgz|tar\.bz2|tbz2|tar\.xz|tar|zip|rar|bz2|bz|gz|Z|pax)$' '' -- (path resolve $file))
      set -l target .
      if not _extract_single_top_dir (_extract_list $src)
        mkdir -p $dir
        set target $dir
      end
      switch $src
        case "*.tar" "*.tar.gz" "*.tgz" "*.tar.bz2" "*.tbz2" "*.tar.xz"
          tar -xvf $src -C $target
        case "*.rar"
          unrar x $src $target/
        case "*.zip"
          unzip -uo $src -d $target
        case "*.gz"
          gunzip -c $src > $target/(basename $src .gz)
        case "*.bz2"
          bunzip2 -c $src > $target/(basename $src .bz2)
        case "*.bz"
          bunzip2 -c $src > $target/(basename $src .bz)
        case "*.Z"
          uncompress -c $src > $target/(basename $src .Z)
        case "*.pax"
          pushd $target; and pax -r -f $src; and popd
        case '*'
          rmdir $dir
          echo -s "Extension not recognized, cannot extract " (set_color --bold blue) $file (set_color normal)
      end
    else
      echo -s (set_color --bold blue) $file (set_color normal) " is not a valid file"
    end
  end
end

function _extract_list --description "List the paths inside a supported archive"
  switch $argv[1]
    case "*.tar" "*.tar.gz" "*.tgz" "*.tar.bz2" "*.tbz2" "*.tar.xz"
      tar -tf $argv[1]
    case "*.rar"
      unrar lb $argv[1]
    case "*.zip"
      zipinfo -1 $argv[1]
    case "*.pax"
      pax -f $argv[1]
  end
end

function _extract_single_top_dir --description "Test whether an archive contains a single top-level folder"
  test (count $argv) -gt 0; or return 1
  # Normalize: strip leading "./" (tars created with "tar -cf x.tar ."),
  # convert Windows-style backslashes (rars created on Windows)
  set -l entries (string replace -r '^\./' '' -- $argv | string replace '\\' '/')
  set -l entries (string match -v '' -- $entries)
  test (count $entries) -gt 0; or return 1
  set -l tops (string replace -r '/.*' '' -- $entries | sort -u)
  test (count $tops) -eq 1; or return 1
  test (count $entries) -gt 1; and return 0
  string match -q '*/' -- $entries[-1]; and return 0
  return 1
end
