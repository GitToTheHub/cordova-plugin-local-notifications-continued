# Repository Guidelines

## Project Status

This is an independent Cordova plugin, not an official Apache Software Foundation project. The project nevertheless follows the [ASF Generative Tooling Guidance](https://www.apache.org/legal/generative-tooling.html) for transparent use of generative tools. These repository rules make the attribution described below mandatory for AI-assisted contributions. They do not imply ASF affiliation or introduce ASF contributor agreements.

## Cordova Plugin Development

Follow the [Cordova plugin development guide](https://cordova.apache.org/docs/en/latest/guide/hybrid/plugins/index.html), the [Android plugin guide](https://cordova.apache.org/docs/en/latest/guide/platforms/android/plugin.html), and the [iOS plugin guide](https://cordova.apache.org/docs/en/latest/guide/platforms/ios/plugin.html). Use these guides as the source for Cordova requirements and conventions.

This plugin uses `org.apache.cordova.plugin.localnotifications` as its Android Java package. On iOS, the Objective-C entry class is `CDVLocalNotifications`, with `CDVLocalNotification` as the prefix for its supporting classes.

## Commit Messages

Use English commit messages following the modern Conventional Commit style seen in Cordova's [iOS release notes](https://github.com/apache/cordova-ios/blob/master/RELEASENOTES.md), [Common release notes](https://github.com/apache/cordova-common/blob/master/RELEASENOTES.md), and [InAppBrowser release notes](https://github.com/apache/cordova-plugin-inappbrowser/blob/master/RELEASENOTES.md). The [Conventional Commits specification](https://www.conventionalcommits.org/en/v1.0.0/) defines the syntax. The rules below define the commit convention for this repository.

### Subject Format

```text
type(scope)!: description
```

- The type and description are required; the `(scope)` and `!` are optional. Put no spaces before the scope or colon, and put one space after the colon.
- Use lowercase types. Use a scope when it adds useful context, for example `android`, `ios`, `channels`, `permissions`, `deps`, or `deps-dev`. Keep scope names consistent; an issue number is not a scope.
- Describe what changes with a concise imperative phrase, such as `preserve`, `add`, `remove`, or `reject`. Start the description with a lowercase word unless an API name or proper noun requires capitalization. Do not add a final period.
- Aim for about 50 characters in the subject, as Cordova recommends, but retain enough detail to identify the change. Move explanations into the body rather than using vague subjects such as `fix issues` or `update files`.
- When a commit only renames a file, name both the old and new filenames in the subject, for example `docs: rename CHANGELOG.md to RELEASENOTES.md`. If the commit also contains substantive changes, describe the overall change in the subject and mention the rename in the body when relevant.
- Choose the type by the purpose of the change, not just the files touched. A production bug fix with regression tests is `fix`, not `test`; use `test` when the change itself is limited to tests or test infrastructure.

| Type | Use For |
| :--- | :------ |
| `feat` | New functionality or a new supported capability. |
| `fix` | Correcting faulty behavior. |
| `docs` | Documentation changes only. |
| `test` | Adding, correcting, reorganizing, or removing tests. |
| `refactor` | Code restructuring without a feature, bug fix, or intended behavior change. |
| `perf` | Performance improvements. |
| `style` | Formatting or whitespace changes without changing behavior. |
| `build` | Build tooling or packaging changes. |
| `ci` | CI workflows and automation. |
| `chore` | Maintenance, dependency updates, and development-version preparation. Use `chore(deps)` or `chore(deps-dev)` for dependency updates. |
| `release` | Preparing an actual release, including its version and release notes; for example `release(1.2.7): update release notes and version`. |
| `revert` | Reverting an earlier change; explain the reason and identify the reverted commit in the body. |

Cordova history also contains `doc`, `dep`, and `breaking` prefixes. For new commits here, use `docs`, `chore(deps)` / `chore(deps-dev)`, and the breaking-change marker below instead of introducing aliases.

### Breaking Changes

- Add `!` immediately before the colon when a change breaks compatibility: `fix!: ...` or `fix(ios)!: ...`. It is not a severity marker for an important bug fix.
- Any type can be breaking, including `feat`, `fix`, `refactor`, or `chore`. Removing a public API, changing an existing contract, or raising a supported platform/runtime requirement may require this marker.
- For this repository, also include a `BREAKING CHANGE: ...` footer explaining the incompatibility and the required migration. Conventional Commits permits the marker alone; the additional explanation is our project rule.
- Without a breaking change, `fix` normally corresponds to a patch and `feat` to a minor release; a breaking change normally requires a major release. These labels do not authorize a version bump or publication by themselves.

### Body, References, and Examples

Explain the resulting behavior and the reason in the body when the subject alone is insufficient. Separate the body and footer block from the subject with blank lines. Reference existing issues or PRs when relevant; do not fabricate numbers or manually add a future PR number. Use `Refs: #123` for a related issue and `Closes: #123` only if the change actually resolves it. GitHub may append the real PR number to the squash subject.

```text
fix(ios): complete notification callbacks once
feat(android): support channel groups
test(ios): cover immediate notification delivery
docs: clarify custom sound packaging
chore(deps-dev): update test dependencies
chore: prepare version 1.2.8-dev
```

Example of a breaking subject and its explanation (with AI attribution added according to the rules below when applicable):

```text
feat(api)!: remove callback support

BREAKING CHANGE: Operation methods now require Promises. Replace success
and error callback arguments with await and try/catch.
```

### AI Attribution

- Every commit containing AI-assisted work, including documentation, tests, and images, must end with the appropriate trailer below, separated from the message body by a blank line:

  ```text
  Generated-by: <Name of Tool> <Version>
  ```

  or:

  ```text
  Co-authored-by: <Name of Tool> <Version>
  ```

- Choose the trailer according to how the content of the change was created:
  - Use `Generated-by:` when the change was created entirely by AI. Human prompting, review, testing, or approval alone does not change this classification.
  - Use `Co-authored-by:` when both a human and AI contributed content to the change, including when a human substantively edits AI-generated content or adds their own implementation, documentation, or tests.
  - Apply this distinction to the content introduced by the commit, not to the existing code it modifies. When preparing a squash commit, assess the combined change.
  - This distinction is a project convention; the ASF guidance lists both trailers without prescribing this decision rule.
- Name the actual tool and model together in the selected trailer, for example `Generated-by: Codex (GPT-6.1 Sol)` when that model was used. Include the tool version when known, for example `Generated-by: Codex CLI 0.166.0 (GPT-6.1 Sol)`. These are examples, not fixed model labels: use the identifiers for the current contribution, omit unknown tool versions, and never invent version information. A separate model trailer is not required.
- Use the known tool and model name without uncertainty placeholders or explanatory qualifiers such as `not provided` or `exact model variant not provided`. Omit unknown version details rather than inventing them or adding these qualifiers.
- Keep existing human attribution and other applicable trailers. Attribution does not replace review or responsibility for the contribution, including checking third-party material and license compatibility.
- When a merge is requested, use squash and merge. Ensure the final squash commit still describes the change and retains the required AI attribution.

## Pull Requests

- Write the title and description in English. Apply the commit subject format above to PR titles, since squash and merge commonly uses the PR title as the final commit subject. Describe the concrete problem, the resulting behavior, and relevant validation or remaining limitations.
- Every AI-assisted PR description must explicitly disclose the tool and the model that created or assisted with the PR. Include their versions when available. A commit trailer alone does not satisfy this PR-description requirement.
- Use the known tool and model identifiers for the current contribution and omit unavailable version details without uncertainty placeholders. If several tools or models contributed, identify each and its role.
- Preserve this disclosure when updating the PR description. Ensure it also survives squash and merge in the final commit's attribution.

## Changelog

Maintain `RELEASENOTES.md` in the Cordova release-note style illustrated by [cordova-plugin-inappbrowser/RELEASENOTES.md](https://github.com/apache/cordova-plugin-inappbrowser/blob/master/RELEASENOTES.md).

- Put versions in reverse chronological order using level-two headings, for example `## 1.2.7-dev` during development and `## 1.2.7` for the release. Add unreleased changes under the current development version rather than creating an `Unreleased` section.
- Within a version, group entries under `**Breaking Changes:**`, `**Features:**`, `**Fixes:**`, and `**Others:**`, in that order. Write these labels in bold Markdown, matching the source of the Cordova example. Include only groups that contain entries.
- Use a flat bullet list of concise English change descriptions, following Conventional Commit subjects with platform scopes where useful: `feat(android): ...`, `fix(ios): ...`, `docs: ...`, or `chore: ...`. Mark breaking changes with `!` where applicable.
- State what changed in terms a plugin user or maintainer can understand. Keep the final entries aligned with the actual commits and merged PRs.
- Link real PR numbers and commit hashes when available, following the Cordova example. Do not invent references or hashes for changes that have not been committed.
- Separate groups with blank lines, but do not insert blank lines between individual bullet entries or add per-entry platform subsections.
- Preserve published release history unless the user specifically requests a correction. Version preparation must not imply that a release has already been published.
