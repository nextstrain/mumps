# CHANGELOG

We use this CHANGELOG to document breaking changes, new features, bug fixes,
and config value changes that may affect both the usage of the workflows and
the outputs of the workflows.

## 2026

* 9 December 2026: phylogenetic workflow configuration is now validated against a strict schema.
  The workflow will error if your configuration has extraneous entries that were previously ignored.
* 3 December 2026: phylogenetic and nextclade - Support per input id fields. **This is a breaking change**.
  * The config param `strain_id_field` has been replaced by input-specific `id_field` params.
* 14 October 2026: phylogenetic - support use of cached remote inputs
    * See https://github.com/nextstrain/shared/pull/87 for more details.
* 20 July 2026: `filter` is replaced with `subsample`. See updated default config for the expected schema. **This is a breaking change**.
* 20 July 2026: Command-line parameters for `filter`, `refine`, `ancestral`, `traits`, and `tip_frequencies` are now defined as a single argument string under `<rule>.<build>` in config. This reverts the change from 14 July 2026 and provides a consistent and flexible pattern for passing **non-file** arguments to Augur **This is a breaking change**.
* 14 July 2026: The refine option for clock filtering has moved from `refine.<build>: "--clock-filter-iqd <N>"` to `refine.<build>.clock_filter_iqd: <N>`. **This is a breaking change**.
* 14 July 2026: The following refine options can be configured using `refine.<build>.<option>`: `coalescent`, `date_inference`, `timetree`, `date_confidence`, `clock_filter_iqd`, `divergence_units`.

## 2025

* 13 October 2025: phylogenetic and nextclade - Update to color handling ([#48][])
  * phylogenetic colors - generate one colors.tsv to be used with all builds for consistency
  * nextclade colors - generate separate colors.tsv files per dataset since clade_membership may be different

* 13 October 2025: phylogenetic and nextclade - Major update to the definition of inputs. ([#48][])

The configuration has been updated from top level keys:

```yaml
sequences_url: "https://data.nextstrain.org/files/workflows/mumps/sequences.fasta.zst"
metadata_url: "https://data.nextstrain.org/files/workflows/mumps/metadata.tsv.zst"
```

to named dictionary key of multiple inputs:

```yaml
inputs:
  - name: ncbi
    sequences: "https://data.nextstrain.org/files/workflows/mumps/sequences.fasta.zst"
    metadata: "https://data.nextstrain.org/files/workflows/mumps/metadata.tsv.zst"
```

[#48]: https://github.com/nextstrain/mumps/pull/48
