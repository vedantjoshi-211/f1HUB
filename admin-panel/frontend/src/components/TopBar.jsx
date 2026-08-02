import { useLocation } from 'react-router-dom';
import { Bell, Plus } from 'lucide-react';
import { useNavigate } from 'react-router-dom';

const routeTitles = {
  '/': { title: 'Dashboard', subtitle: 'Overview & quick stats' },
  '/news': { title: 'News Manager', subtitle: 'Manage F1 news articles' },
  '/news/add': { title: 'Add News Article', subtitle: 'Create and publish news' },
  '/notifications': { title: 'Notifications', subtitle: 'Send & track push notifications' },
  '/navigation': { title: 'Navigation Config', subtitle: 'Configure notification deep links' },
  '/users': { title: 'Users', subtitle: 'Registered FCM device tokens' },
  '/settings': { title: 'Settings', subtitle: 'API keys & configuration' },
};

const TopBar = () => {
  const location = useLocation();
  const navigate = useNavigate();
  const isEditPage = location.pathname.startsWith('/news/edit/');
  const routeInfo = routeTitles[location.pathname] || {
    title: isEditPage ? 'Edit Article' : 'F1 HUB Admin',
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
    <header className="h-16 bg-bg-secondary border-b border-border flex items-center justify-between px-6 flex-shrink-0">
      {/* Title */}
      <div>
        <h2 className="text-white font-black text-lg tracking-tight leading-none">
          {routeInfo.title}
        </h2>
        <p className="text-text-tertiary text-xs mt-0.5">{routeInfo.subtitle}</p>
      </div>

      {/* Right actions */}
      <div className="flex items-center gap-4">
        {/* Date */}
        <span className="text-text-tertiary text-xs hidden md:block">{formatted}</span>

        {/* Quick add news button */}
        {location.pathname === '/news' && (
          <button
            onClick={() => navigate('/news/add')}
            className="btn-primary text-sm py-2 px-4"
          >
            <Plus size={16} />
            Add Article
          </button>
        )}

        {/* Quick notify button */}
        {location.pathname === '/notifications' && (
          <div className="flex items-center gap-2">
            <span className="w-2 h-2 rounded-full bg-f1-teal animate-pulse-red" />
            <span className="text-f1-teal text-xs font-bold uppercase tracking-widest">FCM Live</span>
          </div>
        )}
      </div>
    </header>
  );
};

export default TopBar;
