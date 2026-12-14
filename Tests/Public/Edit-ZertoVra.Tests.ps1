#Requires -Modules Pester
BeforeDiscovery {
    $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
}

Describe $function -Tag 'Unit', 'Source', 'Built' {

    BeforeAll {
        $function = ((Split-Path -Leaf $PSCommandPath).Split('.'))[0]
        Mock -ModuleName ZertoApiWrapper Invoke-ZertoRestRequest {
            Get-Content $PSScriptRoot\Mocks\TaskId.txt
        }
    }

    BeforeAll {
        Mock -ModuleName ZertoApiWrapper Get-ZertoVra -ParameterFilter { $vraIdentifier -in @("MyVraIdentifier", "PasswordVraIdentifier") } {
            Get-Content $PSScriptRoot\Mocks\GetSingleVra.json -Raw | ConvertFrom-Json
        }
    }

    BeforeAll {
        Mock -ModuleName ZertoApiWrapper Get-ZertoVra -ParameterFilter { $vraIdentifier -eq "DoesNotExist" } {
            $null
        }
    }

    BeforeAll {
        Mock -ModuleName ZertoApiWrapper Get-ZertoVra -ParameterFilter { $vraIdentifier -eq "DhcpVraIdentifier" } {
            Get-Content $PSScriptRoot\Mocks\GetDhcpVra.json -Raw | ConvertFrom-Json
        }
    }

    Context "$($function)::Parameter Unit Tests" {

        $ParameterTestCases = @(
            @{ParameterName = 'vraIdentifier'; Type = 'String'; Mandatory = $true }
            @{ParameterName = 'groupName'; Type = 'String'; Mandatory = $false }
            @{ParameterName = 'vraIpAddress'; Type = 'String'; Mandatory = $false }
            @{ParameterName = 'defaultGateway'; Type = 'String'; Mandatory = $false }
            @{ParameterName = 'subnetMask'; Type = 'String'; Mandatory = $false }
            @{ParameterName = 'HostRootPassword'; Type = 'securestring'; Mandatory = $false }
        )

        It "<ParameterName> parameter is of <Type> type" -TestCases $ParameterTestCases {
            param($ParameterName, $Type, $Mandatory)
            Get-Command $function | Should -HaveParameter $ParameterName -Mandatory:$Mandatory -Type $Type
        }

        $StringTestCases = @(
            @{ ParameterName = 'vraIdentifier' }
            @{ ParameterName = 'groupName' }
        )

        It "<ParameterName> validates against null or empty values" -TestCases $StringTestCases {
            param($ParameterName)
            $attrs = (Get-Command $function).Parameters[$ParameterName].Attributes
            $attrs.Where{ $_ -is [ValidateNotNullOrEmpty] }.Count | Should -Be 1
        }

        $IpAddrTestCases = @(
            @{ParameterName = 'vraIpAddress' }
            @{ParameterName = 'defaultGateway' }
            @{ParameterName = 'subnetMask' }
        )

        It "<ParameterName> validates string for a valid IP Address" -TestCases $IpAddrTestCases {
            param($ParameterName)
            $attrs = (Get-Command $function).Parameters[$ParameterName].Attributes
            $attrs.Where{ $_ -is [ValidateScript] }.Count | Should -Be 1
            $attrs.Where{ $_ -is [ValidateScript] }.ScriptBlock | Should -Match '\$_ \-match \[IPAddress\]\$_'
        }

        It "Supports 'SupportsShouldProcess'" {
            Get-Command $function | Should -HaveParameter WhatIf
            Get-Command $function | Should -HaveParameter Confirm
            (Get-Command $function).ScriptBlock | Should -Match 'SupportsShouldProcess'
            (Get-Command $function).ScriptBlock | Should -Match '\$PSCmdlet\.ShouldProcess\(.+\)'
        }
    }

    Context "$($function)::Function Unit Tests" {

        It "Returns a task id string" {
            $results = Edit-ZertoVra -vraIdentifier "MyVraIdentifier" -groupName "MyGroup"
            $results | Should -Not -BeNullOrEmpty
            $results | Should -BeOfType "String"
            $results | Should -BeExactly "7e79035e-fb8c-47fe-815c-12ddd41708e6.3e4cdd0d-1064-4022-921f-6265ad6d335a"
        }

        It "Throws an error when the VPG does not exist" {
            { Edit-ZertoVra -vraIdentifier "DoesNotExist" -groupName "MyNewGroup" } | Should -Throw -ExpectedMessage "*VRA with Identifier:*"
        }

        It "Runs when passed static IP information" {
            Edit-ZertoVra -vraIdentifier "MyVraIdentifier" -vraIpAddress "192.168.1.250" -defaultGateway "192.168.1.254" -subnetMask "255.255.255.0"
        }

        It "Processes a VRA with a DHCP address" {
            Edit-ZertoVra -vraIdentifier "DhcpVraIdentifier" -groupName "MyNewGroup" | Should -BeExactly "7e79035e-fb8c-47fe-815c-12ddd41708e6.3e4cdd0d-1064-4022-921f-6265ad6d335a"
        }

        It "Runs with root password provided" {
            $SecurePassword = 'NotARealPassword' | ConvertTo-SecureString -AsPlainText -Force
            Edit-ZertoVra -vraIdentifier "PasswordVraIdentifier" -HostRootPassword $SecurePassword | Should -BeExactly "7e79035e-fb8c-47fe-815c-12ddd41708e6.3e4cdd0d-1064-4022-921f-6265ad6d335a"
        }

    }
    It "calls Invoke-ZertoRestRequest exactly 4 times" {
        Should -Invoke -ModuleName ZertoApiWrapper -CommandName Invoke-ZertoRestRequest -Exactly 4 -Scope Describe
    }
    It "calls Get-ZertoVra exactly 5 times" {
        Should -Invoke -ModuleName ZertoApiWrapper -CommandName Get-ZertoVra -Exactly 5 -Scope Describe
    }
}

