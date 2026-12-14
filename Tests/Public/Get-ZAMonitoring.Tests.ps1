#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {
    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
    }


    Context "$function::Parameter Unit Tests" {
        It "$function should have exactly 12 parameters defined" {
            (Get-Command $function).Parameters.Count | Should -Be 12
        }

        It "$function has a non-mandatory string parameter for the zOrgIdentifier" {
            Get-Command $function | Should -HaveParameter zOrgIdentifier -Type String
            Get-Command $function | Should -HaveParameter zOrgIdentifier -not -Mandatory
        }
    }

    Context "$function::Parameter Functional Tests" {

    }
}

