#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {
    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
        $script:ScriptBlock = (Get-Command $function).ScriptBlock
    }

    Context "$function::Parameter Unit Tests" {
        It "$function should have exactly 13 parameters defined" {
            (Get-Command $function).Parameters.Count | Should -Be 13
        }

        It "Supports 'SupportsShouldProcess'" {
            Get-Command $function | Should -HaveParameter WhatIf
            Get-Command $function | Should -HaveParameter Confirm
            $script:ScriptBlock | Should -match 'SupportsShouldProcess'
            $script:ScriptBlock | Should -match '\$PSCmdlet\.ShouldProcess\(.+\)'
        }
    }

    Context "$function::Parameter Functional Tests" {
        BeforeAll {
            Mock -ModuleName ZertoApiWrapper -CommandName Invoke-ZertoRestRequest {
                return (Get-Content -Raw "$PSScriptRoot\Mocks\PairingToken.json" | ConvertFrom-Json)
            }
        }

        It "Returns a Token" {
            $Token = New-ZertoPairingToken
            $Token | Should -Not -Be $Null
            $Token.Token | Should -Be "TH15ISN0T4R3AL70KEN"
        }

        It "Returns a ExpirationDate" {
            $Token = New-ZertoPairingToken
            $Token | Should -Not -Be $Null
            $Token.UtcExpirationDate | Should -Be "10/09/2019 12:55 PM"
        }

        It "Does not return a taskId if '-whatif' is used" {
            $results = New-ZertoPairingToken -WhatIf
            $results | Should -BeNullOrEmpty
        }

        It "calls Invoke-ZertoRestRequest exactly 2 times" {
            Should -Invoke -ModuleName ZertoApiWrapper -CommandName Invoke-ZertoRestRequest -Exactly 2 -Scope Context
        }

    }
}

