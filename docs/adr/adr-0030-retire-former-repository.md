# ADR-0030: Retire the former repository at release

## Status

Accepted on 2026-11-28. This decision implements R59 and refines the release
closeout described in ADR-0029.

## Context

The rebuilt project lives in `litzy-foundation/new-litzy`, while the former
public repository `litzy-foundation/litzy` still exists. The maintainer asked
whether the old repository can be removed and clarified that the target is the
old repository, not a local working copy. The answer given was "Elimina alla
release". The old repository has no forks and one star, so a clean handover is
possible, but deleting it before the new repository has proven artifacts would
break links and lose the only published history.

## Decision

The former repository is deleted only after `new-litzy` has green continuous
acceptance on all five targets, a tagged release that produced artifacts for
all five targets and documentation that names the new repository as the home
of the project. The deletion is a deliberate release closeout action, not a
side effect of code work. Local checkouts and bare mirrors are left untouched
unless the maintainer explicitly names them.

## Consequences

The transition has a clear gate and cannot be triggered accidentally by an
ordinary slice. The old repository remains readable until the release is
proven, so existing links continue to resolve during the handover. After
deletion, the documentation and repository metadata are the only canonical
entry points. S20 tracks the closeout and P29 remains in the problem register
until there is evidence that the old repository was removed.
