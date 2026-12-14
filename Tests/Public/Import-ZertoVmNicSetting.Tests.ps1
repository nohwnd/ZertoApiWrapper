#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {
    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
    }


    Context "$function::Parameter Unit Tests" {
        It "$function should have exactly 11 parameters defined" {
            (Get-Command $function).Parameters.Count | Should -Be 14
        }

        It "Has a mandatory string array parameter for the settings file to import" {
            Get-Command $function | Should -HaveParameter InputFile
            Get-Command $function | Should -HaveParameter InputFile -Mandatory
            Get-Command $function | Should -HaveParameter InputFile -Type String
        }

        It "Will not accecpt a Null or Empty string for the settings file" {
            $attrs = (Get-Command $function).Parameters['InputFile'].Attributes
            $attrs.Where{ $_ -is [ValidateNotNullOrEmpty] }.Count | Should -Be 1
        }
    }

    Context "$function::Parameter Functional Tests" {

    }
}

