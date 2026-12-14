#Requires -Modules Pester
BeforeDiscovery {
    $testPath = $PSScriptRoot
    $modulePath = $testPath -replace 'Tests', 'ZertoApiWrapper'
    $module = Split-Path -Leaf $modulePath
    # The per-function Context blocks are built during Discovery, so the file list and everything
    # the block names are made of has to be known here.
    $functionCases = @(
        Get-ChildItem $modulePath -Recurse -Include '*.ps1' -ErrorAction SilentlyContinue | ForEach-Object {
            @{
                Function  = $_
                Name      = $_.BaseName
                IsPrivate = $_.DirectoryName.Contains('Private')
            }
        }
    )
}

Describe "Module: $module" -Tags 'Unit' {
    BeforeAll {
        $testPath = $PSScriptRoot
        $docsPath = $testPath -replace 'Tests', 'docs'
        $modulePath = $testPath -replace 'Tests', 'ZertoApiWrapper'
        $module = Split-Path -Leaf $modulePath
    }

    Context "Module Configuration" {

        It "Has a root module file ($module.psm1)" {
            "$modulePath\$module.psm1" | Should -Exist
        }

        It "Is valid Powershell (Has no script errors)" {
            $contents = Get-Content -Path "$modulePath\$module.psm1" -ErrorAction SilentlyContinue
            $errors = $null
            $null = [System.Management.Automation.PSParser]::Tokenize($contents, [ref]$errors)
            $errors | Should -HaveCount 0
        }

        It "Has a manifest file ($module.psd1)" {

            "$modulePath\$module.psd1" | Should -Exist
        }

        It "Contains a root module path in the manifest (RootModule = '.\$module.psm1')" {

            "$modulePath\$module.psd1" | Should -Exist
            "$modulePath\$module.psd1" | Should -FileContentMatch "\.\\$module.psm1"
        }

        It "Has a public functions folder" {

            "$modulePath\Public" | Should -Exist
        }

        It "Has functions in the public functions folder" {

            "$modulePath\Public\*.ps1" | Should -Exist
        }

        It "Has a private functions folder" {

            "$modulePath\Private" | Should -Exist
        }

        It "Has functions in the private functions folder" {

            "$modulePath\Private\*.ps1" | Should -Exist
        }
    }

    Context "Function $module::<Name>" -ForEach $functionCases {
        BeforeAll {
            $contents = Get-Content -Path $Function.FullName -ErrorAction Stop
            $externalHelpFile = "{0}\{1}.md" -f $docsPath, $Function.BaseName
        }

        It "Has a Pester Test" {
            $testFunction = ($Function.Name) -Replace '.ps1', '.Tests.ps1'
            $functionFolder = (Split-Path -leaf $(Split-Path -Parent $Function.FullName))
            $testFunctionPath = "{0}\{1}\{2}" -f $testPath, $functionFolder, $testFunction
            $testFunctionPath | Should -Exist
        }

        if ( -not $_.IsPrivate ) {

            It "Has an external help file defined" {
                $contents | Select-Object -First 1 | Should -Be "<# .ExternalHelp ./en-us/ZertoApiWrapper-help.xml #>"
            }

            It "Has an external help markdown file" {
                $externalHelpFile | Should -Exist
            }

            It "External Help file does not contain place holder values" {
                $stubExist = Get-Content -Path $externalHelpFile | Where-Object { $_.Trim() -like '*{{*}}*' }
                if ($stubExist) {
                    Write-Warning "Found a stub in the Markdown File $externalHelpFile"
                    Write-Warning "$stubExist"
                }
                $stubExist | Should -BeNullOrEmpty
            }
        }

        It "Is an advanced function" {
            $Function.FullName | Should -FileContentMatch 'function'
            $Function.FullName | Should -FileContentMatch 'cmdletbinding'
            $Function.FullName | Should -FileContentMatch 'param'
        }

        It "Is valid Powershell (Has no script errors)" {
            $errors = $null
            $null = [System.Management.Automation.PSParser]::Tokenize($contents, [ref]$errors)
            $errors | Should -HaveCount 0
        }

        It "Has openbraces on the same line as the statement" {
            $openingBracesExist = $contents | Where-Object { $_.Trim() -eq '{' }
            if ($openingBracesExist) {
                Write-Warning "Found the following opening brances on their own line:"
                foreach ($openingBrace in $openingBracesExist) {
                    Write-Warning "Opening Brace on it's own line - $openingBrace"
                }
            }
            $openingBracesExist | Should -BeNullOrEmpty
        }
    }
}
