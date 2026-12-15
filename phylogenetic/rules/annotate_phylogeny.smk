"""
This part of the workflow creates additonal annotations for the phylogenetic tree.

REQUIRED INPUTS:

    metadata   = results/{build}/subsampled.tsv
    alignment  = results/{build}/aligned.fasta
    tree       = results/{build}/tree.nwk

OUTPUTS:

    node_data = results/*.json

    There are no required outputs for this part of the workflow as it depends
    on which annotations are created. All outputs are expected to be node data
    JSON files that can be fed into `augur export`.

    See Nextstrain's data format docs for more details on node data JSONs:
    https://docs.nextstrain.org/page/reference/data-formats.html

This part of the workflow usually includes the following steps:

    - augur traits
    - augur ancestral
    - augur translate
    - augur clades

See Augur's usage docs for these commands for more details.

Custom node data files can also be produced by build-specific scripts in addition
to the ones produced by Augur commands.
"""


rule ancestral:
    """Reconstructing ancestral sequences and mutations"""
    input:
        tree = "results/{build}/tree.nwk",
        alignment = "results/{build}/aligned.fasta",
        config = "results/{build}/ancestral_config.yaml",
        referenced_files = lambda w: get_referenced_files(f"results/{w.build}/ancestral_config.yaml"),
    output:
        node_data = "results/{build}/nt_muts.json",
    log:
        "logs/{build}/ancestral.txt",
    benchmark:
        "benchmarks/{build}/ancestral.txt",
    shell:
        r"""
        exec &> >(tee {log:q})

        augur ancestral \
            --config {input.config:q} \
            --tree {input.tree:q} \
            --alignment {input.alignment:q} \
            --output-node-data {output.node_data:q}
        """

rule translate:
    """Translating amino acid sequences"""
    input:
        tree = "results/{build}/tree.nwk",
        node_data = "results/{build}/nt_muts.json",
        config = "results/{build}/translate_config.yaml",
        referenced_files = lambda w: get_referenced_files(f"results/{w.build}/translate_config.yaml"),
    output:
        node_data = "results/{build}/aa_muts.json",
    log:
        "logs/{build}/translate.txt",
    benchmark:
        "benchmarks/{build}/translate.txt",
    shell:
        r"""
        exec &> >(tee {log:q})

        augur translate \
            --config {input.config:q} \
            --tree {input.tree:q} \
            --ancestral-sequences {input.node_data:q} \
            --output {output.node_data:q}
        """

rule traits:
    """
    Inferring ancestral traits
    """
    input:
        tree = "results/{build}/tree.nwk",
        metadata = "results/{build}/subsampled.tsv",
        config = "results/{build}/traits_config.yaml",
        referenced_files = lambda w: get_referenced_files(f"results/{w.build}/traits_config.yaml"),
    output:
        node_data = "results/{build}/traits.json",
    log:
        "logs/{build}/traits.txt",
    benchmark:
        "benchmarks/{build}/traits.txt",
    shell:
        r"""
        exec &> >(tee {log:q})

        augur traits \
            --config {input.config:q} \
            --tree {input.tree:q} \
            --metadata {input.metadata:q} \
            --output {output.node_data:q}
        """
