#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {
    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
    }


    Context "$($function)::Parameter Unit Tests" {
        It "Does not take any parameters" {
            (Get-Command disconnect-zertoserver).parameters.count | Should -BeExactly 11
        }
    }

    Context "$($function)::Function Unit Tests" {
        InModuleScope -ModuleName ZertoApiWrapper -Parameters @{ function = $function } {
            BeforeAll {
                $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
                Mock -ModuleName ZertoApiWrapper -CommandName Invoke-ZertoRestRequest {
                    # Attempted to Mock this per the Mock Below and it blew up. Auth Headers Returns a Dictionary
                    # and does not index the same way when imported from a JSON file. Need addtional investigation.
                    $xZertoSession = @("e34da0b0-4bc2-4cda-b316-0384e35bdca5")
                    $Headers = @{'x-zerto-session' = $xZertoSession }
                    $results = @{'Headers' = $Headers }
                    return $results
                }
            }

            BeforeAll {
                Mock -ModuleName ZertoApiWrapper -CommandName Get-ZertoLocalSite {
                    return (Get-Content -Path "$PSScriptRoot\Mocks\LocalSiteInfo.json" -Raw | ConvertFrom-Json)
                }
            }

            BeforeAll {
                $password = ConvertTo-SecureString -String "NotARealPassword" -AsPlainText -Force
                $credential = New-Object pscredential('NotARealUser', $password)
                Connect-ZertoServer -zertoServer '192.168.1.100' -credential $credential
            }

            It "Does not return anything" {
                Disconnect-ZertoServer | Should -BeNullOrEmpty
            }
        }
    }
}

