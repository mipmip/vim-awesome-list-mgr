# awesome-registry

Central registry for awesome.nvim. The plugin clones this repo (at the
location hip assigns it), reads `registry.yaml`, and refreshes a local
index from it.

## registry.yaml

```yaml
version: 1                 # required, must be 1
refresh_interval: 24h      # optional, "30m" / "6h" / "1d"

lists:                     # explicit lists
  - repo: gh:mipmip/awesome-nix   # <hip short>:<owner>/<repo>
    name: Awesome Nix             # optional, default: first H1 of the README
    readme: README.md            # optional

discovery:                 # find more lists via forge APIs
  - provider: gh           # hip provider short: gh, cb, gl
    owner: mipmip
    topics: [awesome-list] # match any topic
    name_glob: "awesome-*" # or this name glob

exclude:                   # remove explicit or discovered repos
  - gh:mipmip/awesome-old
```

Explicit entries win over discovered ones for the same repo. Unknown
keys are errors.
