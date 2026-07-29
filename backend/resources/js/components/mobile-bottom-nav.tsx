import { Link, usePage } from '@inertiajs/react';
import { useTranslation } from 'react-i18next';
import { LayoutGrid, Users, Calendar, Menu, Settings } from 'lucide-react';
import { useIsMobile } from '@/hooks/use-mobile';
import { useSidebar } from '@/components/ui/sidebar';
import { cn } from '@/lib/utils';

type NavItem =
    | { key: string; href: string; icon: typeof LayoutGrid }
    | { key: string; action: 'sidebar'; icon: typeof Menu };

const NAV_ITEMS: NavItem[] = [
    { key: 'Dashboard', href: 'dashboard', icon: LayoutGrid },
    { key: 'Employees', href: 'hr.employees.index', icon: Users },
    { key: 'Calendar', href: 'calendar.index', icon: Calendar },
    { key: 'Menu', action: 'sidebar', icon: Menu },
    { key: 'Settings', href: 'settings', icon: Settings },
];

export function MobileBottomNav() {
    const isMobile = useIsMobile();
    const { url } = usePage();
    const { t } = useTranslation();
    const { setOpenMobile } = useSidebar();

    if (!isMobile) return null;

    const isActive = (href: string) => {
        if (href === 'dashboard') return url === '/' || url.startsWith('/dashboard') || url.startsWith('/employee-dashboard');
        if (href === 'settings') return url.startsWith('/settings');
        if (href === 'hr.employees.index') return url.includes('/hr/employees');
        if (href === 'calendar.index') return url.includes('/calendar');
        return false;
    };

    return (
        <nav
            className={cn(
                'fixed bottom-0 left-0 right-0 z-50 flex items-center justify-around',
                'border-t bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/80',
                'h-16 pb-[env(safe-area-inset-bottom)] pt-2',
                'md:hidden'
            )}
            role="navigation"
            aria-label={t('Main navigation')}
        >
            {NAV_ITEMS.map((item) => {
                if ('action' in item && item.action === 'sidebar') {
                    return (
                        <button
                            key={item.key}
                            type="button"
                            onClick={() => setOpenMobile(true)}
                            className="flex min-w-[56px] flex-col items-center justify-center gap-0.5 rounded-lg px-2 py-1.5 text-muted-foreground transition-colors active:bg-muted"
                            aria-label={t('Menu')}
                        >
                            <item.icon className="h-6 w-6" strokeWidth={1.8} />
                            <span className="text-[10px] font-medium">{t('Menu')}</span>
                        </button>
                    );
                }
                const href = route(item.href);
                const active = isActive(item.href);
                return (
                    <Link
                        key={item.key}
                        href={href}
                        className={cn(
                            'flex min-w-[56px] flex-col items-center justify-center gap-0.5 rounded-lg px-2 py-1.5 transition-colors active:bg-muted',
                            active ? 'text-primary' : 'text-muted-foreground'
                        )}
                        aria-current={active ? 'page' : undefined}
                    >
                        <item.icon className="h-6 w-6" strokeWidth={active ? 2.2 : 1.8} />
                        <span className="text-[10px] font-medium">{t(item.key)}</span>
                    </Link>
                );
            })}
        </nav>
    );
}
