<?php

namespace App\Enums;

enum ProjectTasksAction: string
{
    case Keep = 'keep';
    case Delete = 'delete';

    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}

