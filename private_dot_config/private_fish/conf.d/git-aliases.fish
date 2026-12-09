# Base
abbr -a g git

# Custom / Personal
abbr -a gFC 'git restore --staged --worktree . && git clean -fd'
abbr -a ggg 'git switch -'
abbr -a ggswm 'git switch (git_main_branch) && git pull && git fetch --all --tags --prune --jobs=10 && gh poi'
abbr -a ggswd 'git switch (git_develop_branch) && git pull && git fetch --all --tags --prune --jobs=10 && gh poi'
abbr -a ggsw 'tv git-switch --inline'
abbr -a pb --command git '(git_parent_branch)'
abbr -a gswm 'git switch (git_main_branch)'
abbr -a gswd 'git switch (git_develop_branch)'
abbr -a ggc 'tv git-log --inline'
abbr -a dz --command git -- --color-moved=dimmed-zebra
abbr -a ggl 'git log -1 --format=%s\n\n%b'
# Add
abbr -a ga 'git add'
abbr -a gaa 'git add --all'
abbr -a gan 'git add --intent-to-add'
abbr -a gana 'git add --intent-to-add --all'

# Branch
abbr -a gb 'git branch'
abbr -a gba 'git branch --all'
abbr -a gbd 'git branch --delete'

# Switch
abbr -a gsw 'git switch'
abbr -a gswc 'git switch --create'
abbr -a gswC 'git switch --force-create'
abbr -a gswr 'git switch --recurse-submodules'

# Cherry-pick
abbr -a gcp 'git cherry-pick'
abbr -a gcpn 'git cherry-pick --no-commit'
abbr -a gcpa 'git cherry-pick --abort'
abbr -a gcpc 'git cherry-pick --continue'

# Commit
abbr -a gc 'git commit --verbose'
abbr -a gca 'git commit --verbose --all'
abbr -a gcmsg 'git commit --message'
abbr -a gcre 'git commit --reuse-message=ORIG_HEAD'
abbr -a gcn 'git commit --verbose --no-edit'
abbr -a gcan 'git commit --verbose --all --no-edit'

# Commit (amend)
abbr -a 'gc!' 'git commit --verbose --amend'
abbr -a 'gca!' 'git commit --verbose --all --amend'
abbr -a 'gcn!' 'git commit --verbose --no-edit --amend'
abbr -a 'gcan!' 'git commit --verbose --all --no-edit --amend'

# Diff
abbr -a gd 'git diff'
abbr -a gds 'git diff --staged'
abbr -a gdsw 'git diff --staged --word-diff'
abbr -a gdw 'git diff --word-diff'
abbr -a gdup 'git diff @{upstream}'
abbr -a gdt 'git diff-tree --no-commit-id --name-only -r'
abbr -a gdp 'git diff (gBP)'

abbr -a gdz 'git diff --color-moved=dimmed-zebra'
abbr -a gdsz 'git diff --staged --color-moved=dimmed-zebra'
abbr -a gdswz 'git diff --staged --word-diff --color-moved=dimmed-zebra'
abbr -a gdwz 'git diff --word-diff --color-moved=dimmed-zebra'
abbr -a gdupz 'git diff @{upstream} --color-moved=dimmed-zebra'
abbr -a gdpz 'git diff (gBP) --color-moved=dimmed-zebra'

abbr -a dn --position anywhere --set-cursor "% | diffnav"

# Fetch
abbr -a gf 'git fetch'
abbr -a gfa 'git fetch --all --tags --prune --jobs=10'
abbr -a gfo 'git fetch origin'

# Log
abbr -a glog 'git log --oneline --decorate --graph'
abbr -a gloga 'git log --oneline --decorate --graph --all'
abbr -a glg 'git log --stat'
abbr -a glgp 'git log --stat --patch'
abbr -a glgpz 'git log --stat --patch --color-moved=dimmed-zebra'

# Merge
abbr -a gm 'git merge'
abbr -a gma 'git merge --abort'
abbr -a gmc 'git merge --continue'
abbr -a gms 'git merge --squash'
abbr -a gmff 'git merge --ff-only'
abbr -a gmtl 'git mergetool --no-prompt'

# Pull
abbr -a gl 'git pull'

# Push
abbr -a gp 'git push'
abbr -a gpd 'git push --dry-run'
abbr -a gpv 'git push --verbose'

# Rebase
abbr -a grb 'git rebase'
abbr -a grba 'git rebase --abort'
abbr -a grbc 'git rebase --continue'
abbr -a grbi 'git rebase --interactive'
abbr -a grbo 'git rebase --onto'
abbr -a grbs 'git rebase --skip'

# Reset
abbr -a gr 'git reset'
abbr -a grh 'git reset HEAD~1'

# Reflog
abbr -a grf 'git reflog'

# Restore
abbr -a grs 'git restore'
abbr -a grss 'git restore --source'
abbr -a grst 'git restore --staged'
abbr -a ggrs 'git restore . && git clean -fd'
abbr -a ggrst 'git restore --staged .'
abbr -a ggso 'git restore . && git clean -fd && git restore --staged .'

# Revert
abbr -a grev 'git revert'
abbr -a greva 'git revert --abort'
abbr -a grevc 'git revert --continue'

# Remove
abbr -a grm 'git rm'
abbr -a grmc 'git rm --cached'

# Show
abbr -a gsh 'git show'
abbr -a gshz 'git show --color-moved=dimmed-zebra'
abbr -a gsps 'git show --pretty=short --show-signature'

# Stash
abbr -a gsta 'git stash push'
abbr -a gstall 'git stash push --all'
abbr -a gstaa 'git stash apply'
abbr -a gstc 'git stash clear'
abbr -a gstd 'git stash drop'
abbr -a gstl 'git stash list'
abbr -a gstp 'git stash pop'
abbr -a gsts 'git stash show --patch'
abbr -a gstu 'git stash push --include-untracked'

# Status
abbr -a gst 'git status'
abbr -a gss 'git status --short'
abbr -a gsb 'git status --short --branch'

# Submodule
abbr -a gsi 'git submodule init'
abbr -a gsu 'git submodule update'

# Tag
abbr -a gta 'git tag --annotate'
abbr -a gts 'git tag --sign'
abbr -a gtv 'git tag | sort -V'
abbr -a gdct 'git describe --tags (git rev-list --tags --max-count=1)'

# Worktree
abbr -a gwt 'git worktree'
abbr -a gwta 'git worktree add'
abbr -a gwtls 'git worktree list'
abbr -a gwtmv 'git worktree move'
abbr -a gwtrm 'git worktree remove'
