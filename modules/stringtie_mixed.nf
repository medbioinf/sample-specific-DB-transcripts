// Recommended proteogenomics presets:
//   balanced:      -f 0.1 -c 2.5 // Warning! May produce too many false positives
//   conservative:  -f 0.3 -c 10
//   strict:        -f 0.5 -c 15
def modeParams = [
    balanced: '-f 0.1 -c 2.5',
    conservative: '-f 0.3 -c 10',
    strict: '-f 0.5 -c 15'
]

def discoveryStrategy = [
    deNovo: '',
    referenceGuided: '-G ',
]

// Validate the mode
if (!modeParams.containsKey(params.mode)) {
    error "Invalid mode '${params.mode}'. Valid options are: ${modeParams.keySet().join(', ')}"
}

// Validate the strategy
if (!discoveryStrategy.containsKey(params.strategy)) {
    error "Invalid mode '${params.strategy}'. Valid options are: ${discoveryStrategy.keySet().join(', ')}"
}


def isDeNovo = (params.strategy == "deNovo")

// Get the parameters for the selected mode
def stringtieParams = modeParams[params.mode]

process stringtie_mixed {
    publishDir "${params.outdir}/novel/stringtie_mixed", mode: 'copy'
    container "quay.io/biocontainers/stringtie:3.0.3--h29c0135_0"

    input:
    val sample_name
    path bam
    path genome

    tag "assembling transcripts " + (isDeNovo ? "de novo" : "reference-guided") + " strategy with mode ${params.mode}"

    output:
    path("*.gtf"), emit: gtf
    // path("${meta.sample}_mixed.transcripts.gtf"), emit: gtf
    // path("*.gtf")  // alternative for file name flexibility

    // if (!isDeNovo && !file(genome).exists()) {
    //     error "Reference genome GTF file '${genome}' not found for reference-guided strategy."
    // }

    // def stringtieStrategyParams = isDeNovo ? "" : "-G ${genome}"

    script:

    println "Genome file location: ${genome}" // Log the genome file location

    """
    stringtie ${bam} \
        ${isDeNovo ? "" : "-G ${genome}"} \
        --mix \
        ${stringtieParams} \
        -p ${task.cpus} \
        -o ${sample_name}_mixed.transcripts.gtf
    """
}