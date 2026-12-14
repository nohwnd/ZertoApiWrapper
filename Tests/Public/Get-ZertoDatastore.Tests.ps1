#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {
    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
    }


    Context "$function::Parameter Unit Tests" {

        It "has a non-mandatory string parameter for the datacenterIdentifier" {
            Get-Command $function | Should -HaveParameter datastoreIdentifier
            Get-Command $function | Should -HaveParameter datastoreIdentifier -Type String[]
        }

        It "datastoreIdentifier parameter does not take null or empty values" {
            (Get-Command $function).Parameters['datastoreIdentifier'].Attributes.Where{ $_ -is [ValidateNotNullOrEmpty] }.count | Should -Be 1
        }
    }

    Context "$function::Parameter Functional Tests" {

    }
}

