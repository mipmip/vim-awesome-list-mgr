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

## Use this template

Copy registry.yaml to the root of your registry repository. Replace mipmip
with your owner and keep the registry itself in exclude so discovery
skips it. Match provider names to hip short codes. Set discovery to []
to use only explicit repositories. Commit and push, then configure the
plugin with your registry ID and run :Awesome refresh.
