"""
This part of the workflow deals with configuration.

OUTPUTS:

    results/run_config.yaml
    results/{build}/{rule}_config.yaml
"""
from pathlib import Path

# Import to be used in downstream rules
from augur.config import get_referenced_files


def main():
    schema_path = Path(workflow.basedir) / "config.schema.yaml"
    dump_and_validate(
        "results/run_config.yaml",
        schema_path
    )
    validate_config_values()
    write_rule_configs(schema_path)


def conditional(option, argument):
    """Used for config-defined arguments whose presence necessitates a command-line option
    (e.g. --foo) prepended and whose absence should result in no option/arguments in the CLI command.
    *argument* can be None, in which case an empty string is returned (i.e. "don't pass anything
    to the CLI"), or a *list* or *string* or *number* in which case a flat list of options/args is returned,
    or *True* in which case a list of a single element (the option) is returned.
    Any other argument type is a WorkflowError
    """
    if argument is None:
        return ""
    if argument is True: # must come before `isinstance(argument, int)` as bool is a subclass of int
        return [option]
    if isinstance(argument, list):
        return [option, *argument]
    if isinstance(argument, int) or isinstance(argument, float) or isinstance(argument, str):
        return [option, argument]
    raise WorkflowError(f"Workflow function conditional() received an argument value of unexpected type: {type(argument).__name__}")


def validate_config_values():
    """
    Perform custom value checks that can't be handled by schema validation.
    """
    global config

    # Config keys whose value must be a dict keyed by build name, with one entry
    # for each build listed in config.builds. (Extra values are allowed so that
    # you can specify a custom subset of builds via --config or similar.)
    for key in ["subsample", "refine", "ancestral", "traits", "tip_frequencies"]:
        # Validate custom_subsample if it's present since it takes precedence in write_rule_configs.
        if "custom_subsample" in config and key == "subsample":
            key = "custom_subsample"

        if missing_builds := set(config["builds"]) - set(config[key]):
            raise InvalidConfigError(
                f"The keys of 'config.{key}' must contain all requested builds; "
                f"you are currently missing ({', '.join(sorted(missing_builds))})"
            )


def write_rule_configs(schema_path):
    schema = load_json_schema_locally(schema_path).schema

    for build in config["builds"]:
        subsample_key = "custom_subsample" if "custom_subsample" in config else "subsample"
        config[subsample_key][build] = {
            "$schema": get_external_ref(schema["properties"][subsample_key]),
            **config[subsample_key][build],
        }
        write_config(f"results/{build}/subsample_config.yaml", section=[subsample_key, build])

    for rule in ["align", "tree", "refine", "ancestral", "translate", "traits", "tip_frequencies"]:
        for build in config["builds"]:
            config[rule][build] = {
                # Add $schema for augur.config.get_referenced_files().
                # This isn't entirely accurate because the workflow config
                # takes a subset of the Augur command's config schema, but
                # the nuance doesn't matter for get_referenced_files().
                "$schema": get_external_ref(schema["properties"][rule]),

                **config[rule][build],
            }

            write_config(f"results/{build}/{rule}_config.yaml", section=[rule, build])


def get_external_ref(rule_schema):
    """Return the Augur config schema URL that a per-build rule section refers to."""
    build_schema = rule_schema["patternProperties"]["^.*$"]
    # Sections that can be disabled (e.g. traits) wrap the $ref in oneOf.
    for spec in [build_schema, *build_schema.get("oneOf", [])]:
        if "$ref" in spec:
            return spec["$ref"]


try:
    main()
except InvalidConfigError as e:
    print(f"ERROR: {e}", file=sys.stderr)
    exit(1)
