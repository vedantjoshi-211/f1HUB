import { useLocation } from 'react-router-dom';
import { Bell, Plus, Menu } from 'lucide-react';
import { useNavigate } from 'react-router-dom';

const routeTitles = {
  '/': { title: 'Dashboard', subtitle: 'Overview & quick stats' },
  '/news': { title: 'News Manager', subtitle: 'Manage motorsport news articles' },
  '/news/add': { title: 'Add News Article', subtitle: 'Create and publish news' },
  '/notifications': { title: 'Notifications', subtitle: 'Send & track push notifications' },
  '/navigation': { title: 'Navigation Config', subtitle: 'Configure notification deep links' },
  '/users': { title: 'Users', subtitle: 'Registered FCM device tokens' },
  '/settings': { title: 'Settings', subtitle: 'API keys & configuration' },
};

/**
 * TopBar component.
 * On mobile (<lg) shows a hamburger button that triggers the sidebar drawer.
 * `onMenuToggle` prop is wired up in AdminLayout (App.jsx).
 */
const TopBar = ({ onMenuToggle }) => {
  const location = useLocation();
  const navigate = useNavigate();
  const isEditPage = location.pathname.startsWith('/news/edit/');
  const routeInfo = routeTitles[location.pathname] || {
    title: isEditPage ? 'Edit Article' : 'BOX BOX Admin',
    subtitle: isEditPage ? 'Update news article' : '',
  };

  const now = new Date();
  const formatted = now.toLocaleDateString('en-US', {
    weekday: 'long',
    year: 'numeric',
    month: 'long',
    day: 'numeric',
  });

  return (
    <header className="h-14 lg:h-16 bg-bg-secondary border-b border-border flex items-center justify-between px-4 lg:px-6 flex-shrink-0">
      {/* Left: hamburger (mobile only) + page title */}
      <div className="flex items-center gap-3 min-w-0">
        {/* Hamburger — mobile only */}
        <button
          onClick={onMenuToggle}
          className="lg:hidden flex items-center justify-center w-9 h-9 rounded-lg text-text-secondary
                     hover:text-white hover:bg-bg-elevated transition-colors flex-shrink-0"
          aria-label="Open menu"
        >
          <Menu size={20} />
        </button>

        {/* Page title */}
        <div className="min-w-0">
          <h2 className="text-white font-black text-base lg:text-lg tracking-tight leading-none truncate">
            {routeInfo.title}
          </h2>
          <p className="text-text-tertiary text-xs mt-0.5 hidden sm:block">{routeInfo.subtitle}</p>
        </div>
      </div>

      {/* Right actions */}
      <div className="flex items-center gap-2 lg:gap-4 flex-shrink-0">
        {/* Date — hidden on small screens */}
        <span className="text-text-tertiary text-xs hidden lg:block">{formatted}</span>

        {/* Quick add news button */}
        {location.pathname === '/news' && (
          <button
            onClick={() => navigate('/news/add')}
            className="btn-primary text-xs sm:text-sm py-2 px-3 sm:px-4"
          >
            <Plus size={16} />
            <span className="hidden sm:inline">Add Article</span>
            <span className="sm:hidden">Add</span>
          </button>
        )}

        {/* Quick notify badge */}
        {location.pathname === '/notifications' && (
          <div className="flex items-center gap-1.5">
            <span className="w-2 h-2 rounded-full bg-f1-teal animate-pulse-red" />
            <span className="text-f1-teal text-xs font-bold uppercase tracking-widest hidden sm:inline">FCM Live</span>
          </div>
        )}
      </div>
    </header>
  );
};

export default TopBar;
