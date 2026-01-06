process REPORT {
    publishDir 'REPORT', mode: 'copy'
    tag "report_${sample_id}_run"



    input: 
    tuple val(sample_id), path(file_tsv)

    output: 
    path "${sample_id}_report.html", emit: report

    

    shell:
    '''
    #!/usr/bin/env python3
    import pandas as pd
    import sys

    column_names = ['CHROM', 'POS', 'REF', 'ALT', 'SYMBOL', 'Gene', 'Feature', 
                    'Consequence', 'IMPACT', 'HGVSc', 'HGVSp', 'ClinVar_SIG', 'gnomAD_AF']

    try:
        df = pd.read_csv('!{file_tsv}', 
                         sep=r'\\s+', 
                         names=column_names, 
                         header=None,
                         engine='python',
                         on_bad_lines='warn')

        df = df.replace('.', 'N/A')

        html_table = df.to_html(classes='display', table_id='variantTable', index=False)

        html_template = f"""
        <html>
        <head>
            <link rel="stylesheet" type="text/css" href="https://cdn.datatables.net/1.11.5/css/jquery.dataTables.css">
            <script src="https://code.jquery.com/jquery-3.5.1.js"></script>
            <script src="https://cdn.datatables.net/1.11.5/js/jquery.dataTables.js"></script>
            <style>
                body {{ font-family: sans-serif; margin: 20px; background-color: #f4f7f6; }}
                .container {{ background: white; padding: 20px; border-radius: 10px; box-shadow: 0 4px 8px rgba(0,0,0,0.1); }}
                th {{ background-color: #007bff !important; color: white !important; text-align: left; }}
                table {{ width: 100%; font-size: 12px; }}
            </style>
        </head>
        <body>
            <div class="container">
                <h2>Variant Annotation Report: !{sample_id}</h2>
                <hr>
                {html_table}
            </div>
            <script>
                $(document).ready( function () {{
                    $('#variantTable').DataTable({{ 
                        "scrollX": true, 
                        "pageLength": 25,
                        "dom": 'Bfrtip' 
                    }});
                }} );
            </script>
        </body>
        </html>
        """

        with open('!{sample_id}_report.html', 'w') as f:
            f.write(html_template)

    except Exception as e:
        print(f"Error creating HTML report: {{e}}")
        sys.exit(1)
    '''
}