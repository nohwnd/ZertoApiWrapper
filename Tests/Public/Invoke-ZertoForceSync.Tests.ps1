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

        It "has a mandatory string parameter for the vpgName" {
            Get-Command $function | Should -HaveParameter vpgName
            Get-Command $function | Should -HaveParameter vpgName -Type string[]
            Get-Command $function | Should -HaveParameter vpgName -Mandatory
        }
    }

    Context "$function::Parameter Functional Tests" {

    }
}

