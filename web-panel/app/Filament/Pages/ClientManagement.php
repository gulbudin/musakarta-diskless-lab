<?php

namespace App\Filament\Pages;

use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Illuminate\Support\Facades\Http;
use BackedEnum;
use UnitEnum;

class ClientManagement extends Page
{
    protected static string | UnitEnum | null $navigationGroup = 'Manajemen Lab';
    protected static string | BackedEnum | null $navigationIcon = 'heroicon-o-computer-desktop';
    protected static ?string $navigationLabel = 'Daftar PC Klien';
    protected static ?int $navigationSort = 2;
    protected static ?string $title = 'Daftar & Kontrol PC Klien';
    protected string $view = 'filament.pages.client-management';

    protected function getViewData(): array
    {
        return [
            'clients' => $this->getClients(),
        ];
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('wakeAll')
                ->label('Nyalakan Semua PC (WOL)')
                ->icon('heroicon-o-bolt')
                ->color('info')
                ->action(fn () => $this->wakeAll()),

            Action::make('lockAll')
                ->label('Kunci Semua Layar')
                ->icon('heroicon-o-lock-closed')
                ->color('warning')
                ->requiresConfirmation()
                ->modalHeading('Kunci Seluruh Layar PC Klien?')
                ->modalDescription('Layar seluruh PC siswa yang sedang aktif akan dikunci dengan tampilan instruksi pengawas lab.')
                ->action(fn () => $this->lockAll()),

            Action::make('unlockAll')
                ->label('Buka Kunci Semua')
                ->icon('heroicon-o-lock-open')
                ->color('success')
                ->action(fn () => $this->unlockAll()),

            Action::make('openMycbtAll')
                ->label('Luncurkan MyCBT')
                ->icon('heroicon-o-academic-cap')
                ->color('primary')
                ->action(fn () => $this->openMycbtAll()),

            Action::make('openSpmbAll')
                ->label('Luncurkan SPMB')
                ->icon('heroicon-o-arrow-right-circle')
                ->color('success')
                ->action(fn () => $this->openSpmbAll()),

            Action::make('closeAll')
                ->label('Tutup ExamBro (Semua)')
                ->icon('heroicon-o-x-circle')
                ->color('gray')
                ->action(fn () => $this->closeExambroAll()),

            Action::make('shutdownAll')
                ->label('Matikan Semua')
                ->icon('heroicon-o-power')
                ->color('danger')
                ->requiresConfirmation()
                ->modalHeading('Matikan Seluruh Komputer Klien Lab?')
                ->modalDescription('Semua PC siswa yang aktif akan segera dimatikan.')
                ->action(fn () => $this->shutdownAll()),
        ];
    }

    public function getClients(): array
    {
        return (new LabOverview())->getClients();
    }

    public function wakeAll(): void
    {
        (new LabOverview())->wakeAll();
    }

    public function lockAll(): void
    {
        (new LabOverview())->lockAll();
    }

    public function unlockAll(): void
    {
        (new LabOverview())->unlockAll();
    }

    public function openMycbtAll(): void
    {
        (new LabOverview())->openMycbtAll();
    }

    public function openSpmbAll(): void
    {
        (new LabOverview())->openSpmbAll();
    }

    public function closeExambroAll(): void
    {
        (new LabOverview())->closeExambroAll();
    }

    public function restartAll(): void
    {
        (new LabOverview())->restartAll();
    }

    public function shutdownAll(): void
    {
        (new LabOverview())->shutdownAll();
    }

    public function wakeClient(string $mac): void
    {
        (new LabOverview())->wakeClient($mac);
    }

    public function lockClient(string $ip): void
    {
        (new LabOverview())->lockClient($ip);
    }

    public function unlockClient(string $ip): void
    {
        (new LabOverview())->unlockClient($ip);
    }

    public function openMycbtClient(string $ip): void
    {
        (new LabOverview())->openMycbtClient($ip);
    }

    public function openSpmbClient(string $ip): void
    {
        (new LabOverview())->openSpmbClient($ip);
    }

    public function closeExambroClient(string $ip): void
    {
        (new LabOverview())->closeExambroClient($ip);
    }

    public function restartClient(string $ip): void
    {
        (new LabOverview())->restartClient($ip);
    }

    public function shutdownClient(string $ip): void
    {
        (new LabOverview())->shutdownClient($ip);
    }
}
