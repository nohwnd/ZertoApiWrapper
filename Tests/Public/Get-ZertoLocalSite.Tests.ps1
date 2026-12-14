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

        It "Has a non-mandatory switch parameter for the pairing Statuses" {
            Get-Command $function | Should -HaveParameter pairingstatuses
            Get-Command $function | Should -HaveParameter pairingstatuses -Type switch
        }
    }

    Context "$function::Parameter Functional Tests" {

    }
}

