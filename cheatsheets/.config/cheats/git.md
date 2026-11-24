# git

---

### “Transplant” a series of commits

    $ git rebase --onto <dst> <base> <tip>

*NOTE*: This takes commts `<base>..<tip>` (without `<base>`) and “transplants” them onto commit `<dst>`.
*MORE*: `man -P "less +/'TRANSPLANTING A TOPIC BRANCH WITH --ONTO'" git-rebase`

---

### Add changes to a commit in the past

First create a fixup commit with the changes:

    $ git commit --fixup <commit-in-the-past>

Then rebase:

    $ git rebase -i --autosquash <commit-in-the-past>~1

Save and quit. Done.

---

### Search commits

By regex:

    $ git log --grep="<regex>" -E -i

Look for differences whose patch text contains added or removed lines that match `<regex>`:

    $ git log -G"<regex>"

Look for differences that change the number of occurrences of the specified `<string>`:

    $ git log -S"<string>" --pickaxe-regex

*NOTE*: `-E` is for extended regex.
*NOTE*: `-i` is for insensitive regex.
*NOTE*: can also add other parameters like `--oneline`.
*NOTE*: `--pickaxe-regex` makes the string treated as an extended POSIX regular expression to match
*MORE*: `--all-match`, `--all`, `--invert-grep`

---

