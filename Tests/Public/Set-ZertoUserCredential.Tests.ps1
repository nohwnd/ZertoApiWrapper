#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {
    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
    }

    InModuleScope -ModuleName ZertoApiWrapper -Parameters @{ function = $function } {
        BeforeAll {
            $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
        }


        Context "$function::Parameter Unit Tests" {

            BeforeAll {
                $script:ScriptBlock = (Get-Command $function).ScriptBlock
            }

            It "$function should have exactly 14 parameters defined" {
                (Get-Command $function).Parameters.Count | Should -Be 14
            }

            $ParameterTestCases = @(
                @{ParameterName = 'UserCredential'; Type = 'pscredential'; Mandatory = $true }
            )

            It "<ParameterName> parameter is of <Type> type" -TestCases $ParameterTestCases {
                param($ParameterName, $Type, $Mandatory, $Validation)
                Get-Command $function | Should -HaveParameter $ParameterName -Mandatory:$Mandatory -Type $Type
            }

            It "Supports 'SupportsShouldProcess'" {
                Get-Command $function | Should -HaveParameter WhatIf
                Get-Command $function | Should -HaveParameter Confirm
                $script:ScriptBlock | Should -match 'SupportsShouldProcess'
                $script:ScriptBlock | Should -match '\$PSCmdlet\.ShouldProcess\(.+\)'
            }
        }

        Context "$function::Parameter Functional Tests" {

        }
    }
}

