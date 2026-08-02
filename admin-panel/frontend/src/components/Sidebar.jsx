import { NavLink, useNavigate } from 'react-router-dom';
import {
  LayoutDashboard,
  Newspaper,
  Bell,
  Navigation,
  Users,
  Settings,
  LogOut,
  Flag,
  ChevronRight,
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import toast from 'react-hot-toast';

const navItems = [
  { to: '/', icon: LayoutDashboard, label: 'Dashboard', exact: true },
  { to: '/news', icon: Newspaper, label: 'News Manager' },
  { to: '/notifications', icon: Bell, label: 'Notifications' },
  { to: '/navigation', icon: Navigation, label: 'Nav Config' },
  { to: '/users', icon: Users, label: 'Users' },
  { to: '/settings', icon: Settings, label: 'Settings' },
];

const Sidebar = () => {
  const { logout, user } = useAuth();
  const navigate = useNavigate();

  const handleLogout = async () => {
    try {
      await logout();
      toast.success('Logged out');
      navigate('/login');
    } catch {
      toast.error('Logout failed');
    }
  };

  return (
    <aside className="w-64 h-screen flex flex-col bg-bg-secondary border-r border-border flex-shrink-0">
      {/* Logo */}
      <div className="p-6 border-b border-border">
        <div className="flex items-center gap-3">
          {/* F1 Red flag icon */}
          <div className="w-9 h-9 bg-f1-red rounded-lg flex items-center justify-center shadow-red-glow">
            <Flag size={18} className="text-white" strokeWidth={2.5} />
          </div>
          <div>
            <h1 className="text-white font-black text-lg tracking-tight leading-none">F1 HUB</h1>
            <p className="text-f1-red text-xs font-bold uppercase tracking-widest mt-0.5">Admin Panel</p>
          </div>
        </div>
      </div>

      {/* Navigation */}
      <nav className="flex-1 p-4 space-y-1 overflow-y-auto">
        <p className="text-text-tertiary text-xs font-bold uppercase tracking-widest mb-3 px-2">
          Navigation
        </p>
        {navItems.map(({ to, icon: Icon, label, exact }) => (
          <NavLink
            key={to}
            to={to}
            end={exact}
            className={({ isActive }) =>
              `nav-item ${isActive ? 'active' : ''}`
            }
          >
            <Icon size={18} strokeWidth={2} />
            <span className="flex-1">{label}</span>
            <ChevronRight size={14} className="opacity-0 group-hover:opacity-100 transition-opacity" />
          </NavLink>
        ))}
      </nav>

      {/* Bottom: user info + logout */}
      <div className="p-4 border-t border-border space-y-3">
        {/* User info */}
        <div className="flex items-center gap-3 px-2">
          <div className="w-8 h-8 rounded-full bg-f1-red/20 border border-f1-red/40 flex items-center justify-center flex-shrink-0">
            <span className="text-f1-red font-black text-sm">
              {user?.email?.[0]?.toUpperCase() || 'A'}
            </span>
          </div>
          <div className="min-w-0">
            <p className="text-white text-sm font-semibold truncate">Admin</p>
            <p className="text-text-tertiary text-xs truncate">{user?.email}</p>
          </div>
        </div>

        {/* Logout */}
        <button
          onClick={handleLogout}
          className="flex items-center gap-3 w-full px-4 py-2.5 rounded-lg text-text-secondary
                     hover:text-red-400 hover:bg-red-950/20 transition-all duration-200 text-sm font-semibold"
        >
          <LogOut size={16} />
          Sign Out
        </button>
      </div>
    </aside>
  );
};

export default Sidebar;
