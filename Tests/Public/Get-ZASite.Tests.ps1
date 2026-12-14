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

        It "zOrgIdentifier Parameter should be present and of 'String' Type" {
            Get-Command $function | Should -HaveParameter zOrgIdentifier -Type String -Mandatory:$false
        }

        It "zOrgIdentifier has the NotNullOrEmpty Validator" {
            (Get-Command $function).Parameters['zOrgIdentifier'].Attributes.Where{ $_ -is [ValidateNotNullOrEmpty] }.Count | Should -Be 1
        }

    }

    Context "$function::Parameter Functional Tests" {

    }
}

