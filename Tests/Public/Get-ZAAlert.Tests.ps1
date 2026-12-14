#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {
    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
    }


    Context "$function::Parameter Unit Tests" {

        It "$function should have exactly 14 parameters defined" {
            (Get-Command $function).Parameters.Count | Should -Be 14
        }

        $ParameterTestCases = @(
            @{ParameterName = 'zOrgIdentifier'; Type = 'String'; Mandatory = $false; Validation = 'NotNullOrEmpty' }
            @{ParameterName = 'limitTo'; Type = 'int'; Mandatory = $false; Validation = 'Range' }
            @{ParameterName = 'alertIdentifier'; Type = 'String'; Mandatory = $true; Validation = 'NotNullOrEmpty' }
        )

        It "<ParameterName> parameter is of <Type> type" -TestCases $ParameterTestCases {
            param($ParameterName, $Type, $Mandatory, $Validation)
            Get-Command $function | Should -HaveParameter $ParameterName -Mandatory:$Mandatory -Type $Type
        }

        It "<ParameterName> parameter has correct validation setting"  -TestCases $ParameterTestCases {
            param($ParameterName, $Validation)
            Switch ($Validation) {
                'NotNullOrEmpty' {
                    $attrs = (Get-Command $function).Parameters[$ParameterName].Attributes
                    $attrs.Where{ $_ -is [ValidateNotNullOrEmpty] }.Count | Should -Be 1
                }

                'Range' {
                    $attrs = (Get-Command $function).Parameters[$ParameterName].Attributes
                    $attrs.Where{ $_ -is [ValidateRange] }.Count | Should -Be 1
                }

                default {
                    $true | Should -Be $false -Because "No Validation Selected. Review test cases"
                }
            }
        }

        It "LimitTo Parameter should have a Min value of 1" {
            (Get-Command $function).Parameters['limitTo'].Attributes.Where{ $_ -is [ValidateRange] }.MinRange | Should -Be 1
        }

        It "LimitTo Parameter should have a Max value of 1000000" {
            (Get-Command $function).Parameters['limitTo'].Attributes.Where{ $_ -is [ValidateRange] }.MaxRange | Should -Be 1000000
        }
    }

    Context "$function::Parameter Functional Tests" {

    }
}

