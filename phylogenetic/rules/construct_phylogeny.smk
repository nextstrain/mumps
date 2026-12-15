"""
This part of the workflow constructs the phylogenetic tree.

REQUIRED INPUTS:

    metadata   = results/{build}/subsampled.tsv
    alignment  = results/{build}/aligned.fasta

OUTPUTS:

    tree            = results/{build}/tree_raw.nwk
    branch_lengths  = results/{build}/branch_lengths.json

This part of the workflow usually includes the following steps:

    - augur tree
    - augur refine

See Augur's usage docs for these commands for more details.
"""

rule tree:
    """Building tree"""
    input:
        alignment = "results/{build}/aligned.fasta",
        config = "results/{build}/tree_config.yaml",
        referenced_files = lambda w: get_referenced_files(f"results/{w.build}/tree_config.yaml"),
    output:
        tree = "results/{build}/tree_raw.nwk",
    log:
        "logs/{build}/tree.txt",
    benchmark:
        "benchmarks/{build}/tree.txt",
    shell:
        r"""
        exec &> >(tee {log:q})

        augur tree \
            --config {input.config:q} \
            --alignment {input.alignment:q} \
            --output {output.tree:q}
        """

rule refine:
    """
    Refining tree
    """
    input:
        tree = "results/{build}/tree_raw.nwk",
        alignment = "results/{build}/aligned.fasta",
        metadata = "results/{build}/subsampled.tsv",
        config = "results/{build}/refine_config.yaml",
        referenced_files = lambda w: get_referenced_files(f"results/{w.build}/refine_config.yaml"),
    output:
        tree = "results/{build}/tree.nwk",
        node_data = "results/{build}/branch_lengths.json",
    log:
        "logs/{build}/refine.txt",
    benchmark:
        "benchmarks/{build}/refine.txt",
    shell:
        r"""
        exec &> >(tee {log:q})

        augur refine \
            --config {input.config:q} \
            --tree {input.tree:q} \
            --alignment {input.alignment:q} \
            --metadata {input.metadata:q} \
            --output-tree {output.tree:q} \
            --output-node-data {output.node_data:q}
        """
