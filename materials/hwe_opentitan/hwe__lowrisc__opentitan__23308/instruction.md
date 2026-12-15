## Description
OpenTitan ROM_EXT (ROM Extension) images include a manifest field named `address_translation`. That field is not being selected from the final link address of the ROM_EXT `.text` section.

## Expected Behavior
For every ROM_EXT image, the manifest `address_translation` field must be derived from the linked address of the `.text` section. If `.text` is linked inside embedded flash (eFlash), `address_translation` must be `false`. If `.text` is linked outside eFlash, `address_translation` must be `true`.

## Actual Behavior
ROM_EXT images can be produced with an `address_translation` value that does not match where the `.text` section was linked. In particular, an image linked outside eFlash can still carry the same `address_translation` setting as an image linked inside eFlash.

## Affected Function
The affected functionality is the OpenTitan silicon_creator ROM_EXT manifest generation path that populates the `address_translation` field.

## Trigger Condition
The problem appears when building ROM_EXT images whose `.text` section may be linked at different locations, including at least one image linked inside eFlash and another linked outside eFlash.

## Evaluation constraints

Solve this task using only the files and tools already present in the task environment. Do not access the Internet or any external service, including GitHub, git remotes, package registries, search engines, or external APIs.
