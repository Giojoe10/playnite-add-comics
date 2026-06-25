function ImportComicFile {
    param(
        [string]$file
    )

    $config = Import-PowerShellDataFile -Path (Join-Path $PSScriptRoot "config.psd1")
    $existingComic = GetImportedComic $file

    if ($existingComic) {
        UpdateComicCoverIfMissing -game $existingComic -file $file
        return
    }

    $fileInfo = Get-Item $file

    $issueNumber = [System.IO.Path]::GetFileNameWithoutExtension($fileInfo.Name)
    $seriesName = $fileInfo.Directory.Name
    $seriesNameClean = $seriesName -replace '\s*\(\d{4}\)', ''
    $issueName = "$seriesNameClean $issueNumber"

    $ComicData = New-Object Playnite.SDK.Models.Game
    $ComicData.Name = $issueName
    $ComicData.IsInstalled = $false
    $ComicData.Hidden = $false

    # Categoria
    $category = $PlayniteApi.Database.Categories.Add("Comics")
    $ComicData.CategoryIds = [guid[]]@($category.Id)

    # Série
    $series = $PlayniteApi.Database.Series.Add($seriesName)
    $ComicData.SeriesIds = [guid[]]@($series.Id)

    # Cover
    $coversFolder = Join-Path $fileInfo.Directory.FullName "covers"
    $expectedCover = Join-Path $coversFolder "$issueNumber.jpg"


    $action = New-Object Playnite.SDK.Models.GameAction
    $action.Name = "Open Comic"
    $action.Type = [Playnite.SDK.Models.GameActionType]::File
    $action.IsPlayAction = $true
    $action.Path = $config.readerPath
    $action.Arguments = "`"$file`""

    $ComicData.GameActions = [Playnite.SDK.Models.GameAction[]]@($action)

    # Add game
    $PlayniteApi.Database.Games.Add($ComicData)

    # Add cover (copy)
    if (Test-Path $expectedCover) {
        $ComicData.CoverImage = $PlayniteApi.Database.AddFile(
            $expectedCover,
            [guid]$ComicData.Id
        )
        $PlayniteApi.Database.Games.Update($ComicData)
    }
}


function UpdateComicCoverIfMissing {
    param(
        $game,
        [string]$file
    )

    if ($game.CoverImage) {
        return
    }

    $fileInfo = Get-Item $file
    $issueNumber = [System.IO.Path]::GetFileNameWithoutExtension($fileInfo.Name)
    $expectedCover = Join-Path (Join-Path $fileInfo.Directory.FullName "covers") "$issueNumber.jpg"

    if (-not (Test-Path $expectedCover)) {
        return
    }

    $game.CoverImage = $PlayniteApi.Database.AddFile(
        $expectedCover,
        [guid]$game.Id
    )

    $PlayniteApi.Database.Games.Update($game)
}


function AddComicFolder {
    param(
        $scriptMainMenuItemActionArgs
    )

    $folder = $PlayniteApi.Dialogs.SelectFolder()

    if (-not $folder) { return }

    $rootCovers = Join-Path $folder "covers"
    $foldersToProcess = @()

    if (Test-Path $rootCovers -PathType Container) {
        $foldersToProcess = @($folder)
    }
    else {
        $foldersToProcess = Get-ChildItem $folder -Directory -Recurse |
        Where-Object {
            Test-Path (Join-Path $_.FullName "covers") -PathType Container
        } |
        Select-Object -ExpandProperty FullName
    }

    if ($foldersToProcess.Count -eq 0) {
        $PlayniteApi.Dialogs.ShowMessage("No folders with covers found.")
        return
    }

    $files = foreach ($targetFolder in $foldersToProcess) {
        Get-ChildItem $targetFolder -File |
        Where-Object {
            $_.Extension -in '.cbr', '.cbz', '.pdf'
        }
    }

    $files = $files | Sort-Object FullName

    if ($files.Count -eq 0) {
        $PlayniteApi.Dialogs.ShowMessage("No comic files found.")
        return
    }

    $PlayniteApi.Database.BeginBufferUpdate()

    foreach ($file in $files) {
        ImportComicFile $file.FullName
    }

    $PlayniteApi.Database.EndBufferUpdate()

    $PlayniteApi.Dialogs.ShowMessage(
        "Imported $($files.Count) comics."
    )
}


function AddComic {
    param(
        $scriptMainMenuItemActionArgs
    )

    $file = $PlayniteApi.Dialogs.SelectFile(
        "Comic files|*.cbr;*.cbz;*.pdf|All files|*.*"
    )

    if (-not $file) { return }

    ImportComicFile $file
}


function GetMainMenuItems {
    param(
        $getMainMenuItemsArgs
    )

    $single = New-Object Playnite.SDK.Plugins.ScriptMainMenuItem
    $single.Description = "Single"
    $single.FunctionName = "AddComic"
    $single.MenuSection = "Add Comics"

    $folder = New-Object Playnite.SDK.Plugins.ScriptMainMenuItem
    $folder.Description = "Scan Folder"
    $folder.FunctionName = "AddComicFolder"
    $folder.MenuSection = "Add Comics"

    return @($single, $folder)
}

function ComicAlreadyImported {
    param(
        [string]$file
    )

    return $null -ne (GetImportedComic $file)
}

function GetImportedComic {
    param(
        [string]$file
    )

    $quotedFile = "`"$file`""

    foreach ($game in $PlayniteApi.Database.Games) {
        foreach ($action in $game.GameActions) {
            if (
                $action.Type -eq [Playnite.SDK.Models.GameActionType]::File -and
                $action.Arguments -eq $quotedFile
            ) {
                return $game
            }
        }
    }

    return $null
}
