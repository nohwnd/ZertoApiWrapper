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
            Mock -ModuleName ZertoApiWrapper -CommandName Invoke-RestMethod {
                "Ran Command"
            }
        }

        Context "$function::Parameter Unit Tests" {
            BeforeAll {
                $thisCommand = Get-Command Invoke-ZertoRestRequest
            }
            $ParameterNameTestCases = @(
                @{ParameterName = "uri"; Type = "String"; Mandatory = $true; DefaultValue = $null; TestName = "URI" }
                @{ParameterName = "method"; Type = "String"; Mandatory = $false; DefaultValue = 'GET'; TestName = "Method" }
                @{ParameterName = "body"; Type = "String"; Mandatory = $false; DefaultValue = $null; TestName = "Body" }
                @{ParameterName = "credential"; Type = "PSCredential"; Mandatory = $false; DefaultValue = $null; TestName = "Credential" }
                @{ParameterName = "returnHeaders"; Type = "Switch"; Mandatory = $false; DefaultValue = $null; TestName = "Return Headers" }
            )

            It "<TestName> parameter has the right Type, Default Value, and Mandatory Setting" -TestCases $ParameterNameTestCases {
                param($ParameterName, $Type, $DefaultValue, $Mandatory)
                if ($Mandatory) {
                    $thisCommand | Should -HaveParameter $ParameterName -Type $Type -Mandatory
                } else {
                    $thisCommand | Should -HaveParameter $ParameterName -Type $Type
                    $thisCommand | Should -HaveParameter $ParameterName -Not -Mandatory
                }
                if ($null -ne $DefaultValue) {
                    $thisCommand | Should -HaveParameter $ParameterName -DefaultValue $DefaultValue
                }
            }

            $ParameterValidationTestCases = @(
                @{ParameterName = "URI"; TestName = "URI" }
                @{ParameterName = "body"; TestName = "Body" }
            )

            It "<TestName> parameter cannot be null or empty" -TestCases $ParameterValidationTestCases {
                param($ParameterName)
                $thisParameter = $thisCommand.Parameters[$ParameterName]
                $thisParameter.Attributes.Where{ $_ -is [ValidateNotNullOrEmpty] }.Count | Should -Be 1
            }

            It "Method parameter can only be 'GET', 'POST', 'PUT', 'DELETE'" {
                $thisParameter = $thisCommand.Parameters['method']
                $thisParameter.Attributes.Where{ $_ -is [ValidateSet] }.Count | Should -Be 1
                $thisParameter.Attributes.Where{ $_ -is [ValidateSet] }.validValues -contains 'GET' | Should -BeTrue
                $thisParameter.Attributes.Where{ $_ -is [ValidateSet] }.validValues -contains 'PUT' | Should -BeTrue
                $thisParameter.Attributes.Where{ $_ -is [ValidateSet] }.validValues -contains 'POST' | Should -BeTrue
                $thisParameter.Attributes.Where{ $_ -is [ValidateSet] }.validValues -contains 'DELETE' | Should -BeTrue
                $thisParameter.Attributes.Where{ $_ -is [ValidateSet] }.validValues.Count | Should -Be 4
            }
        }

        Context "$function::Function Unit Tests" {
            BeforeAll {
                Mock -ModuleName ZertoApiWrapper -CommandName Invoke-RestMethod {
                    "Ran Command"
                }
            }

            BeforeEach {
                Set-Variable -Name zvmHeaders -Scope Script -Value (@{ "Accept" = "application/json" })
                Set-Variable -Name zvmLastAction -Scope Script -Value $(Get-Date).Ticks
                Set-Variable -Name zvmServer -Scope Script -Value "192.168.1.100"
                Set-Variable -Name zvmPort -Scope Script -Value 9669
            }

            It "runs when called" {
                Invoke-ZertoRestRequest -uri "MyUri" | Should -Be "Ran Command"
            }

            It "throws an error when zvmLastAction was more than 30 minutes ago" {
                Set-Variable -Name zvmLastAction -Scope Script -Value $(Get-Date).AddMinutes(-31).Ticks
                { Invoke-ZertoRestRequest -uri "MyUri" } | Should -Throw -ExpectedMessage "*Authorization Token has Expired*"
            }

            It "throws an error when the zvmServer variable does not exist" {
                Remove-Variable -Name zvmServer -Scope Script
                { Invoke-ZertoRestRequest -uri "MyUri" } | Should -Throw -ExpectedMessage "*Zerto Connection does not Exist.*"
            }

            It "calls Invoke-RestMethod exactly once" {
                Should -Invoke -CommandName Invoke-RestMethod -ModuleName ZertoApiWrapper -Exactly 1 -Scope Context
            }
        }
    }
}

