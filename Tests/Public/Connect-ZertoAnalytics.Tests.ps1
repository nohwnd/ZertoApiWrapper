#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {
    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
        $script:ScriptBlock = (Get-Command $function).ScriptBlock
    }

    Context "$($function)::Parameter Unit Tests" {
        It "Has a parameter for the Required Credentials that is Mandatory" {
            Get-Command $function | Should -HaveParameter credential -Mandatory -Type PSCredential
        }
    }

    Context "$($function)::Function Unit Tests" {

        InModuleScope -ModuleName ZertoApiWrapper -Parameters @{ function = $function } {
            BeforeAll {
                $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
                Mock -CommandName Invoke-ZARestRequest {
                    return (Get-Content "$PSScriptRoot\Mocks\ZAToken.json"-Raw | ConvertFrom-Json)
                }
            }

            BeforeAll {
                $password = 'NotARealPassword' | ConvertTo-SecureString -AsPlainText -Force
                $cred = New-Object pscredential('NotARealUser', $password)

                $results = Connect-ZertoAnalytics -credential $cred
            }

            It "Creates a Script Level Hashtable Variable for the ZertoAnalytics Headers" {
                $script:zaHeaders | Should -BeOfType Hashtable
            }

            It "the ZertoAnalytics Headers variable contains 2 items" {
                $script:zaHeaders.keys | Should -HaveCount 2
            }

            It "the ZertoAnalytics Headers variable has an 'Accept' key" {
                $script:zaHeaders.keys | Should -Contain 'Accept'
            }

            It "thh ZertoAnalytics headers variable 'Accept' key should be JSON" {
                $script:zaHeaders['Accept'] | Should -match 'application/json'
            }

            It "the ZertoAnalytics Headers variable has an 'Authorization' key" {
                $script:zaHeaders.keys | Should -Contain 'Authorization'
            }

            It "the ZertoAnalytics Headers variable 'Authorization' key should start with 'Bearer'" {
                $script:zaHeaders['Authorization'] | Should -Match '^Bearer '
            }

            It "Creates a Script Level Variable for the LastActionTime" {
                $script:zaLastActionTime | Should -BeOfType Long
            }

            It "LastActionTime Variable should be in the past" {
                $script:zaLastActionTime | Should -BeLessThan (Get-Date).Ticks
            }

            It "Returns Header Information" {
                $results | Should -not -BeNullOrEmpty
                $results['Authorization'] | Should -MatchExactly 'Bearer N074r34l70k3n'
                $results['Accept'] | Should -Match 'application/json'
            }
        }

        It "calls Invoke-ZARestRequest exactly once" {
            Should -Invoke -ModuleName ZertoApiWrapper -CommandName Invoke-ZARestRequest -Exactly 1 -Scope Context
        }
    }
}

