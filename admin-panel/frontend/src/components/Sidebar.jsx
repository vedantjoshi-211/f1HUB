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
  X,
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

/**
 * Inner panel content — lifted to module scope to avoid the
 * react/no-unstable-nested-components ESLint warning.
 */
const SidebarPanel = ({ user, onClose, onLogout }) => (
  <aside className="w-64 h-full flex flex-col bg-bg-secondary border-r border-border flex-shrink-0">
    {/* Logo */}
    <div className="p-6 border-b border-border">
      <div className="flex items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <div className="w-9 h-9 bg-f1-red rounded-lg flex items-center justify-center shadow-red-glow">
            <Flag size={18} className="text-white" strokeWidth={2.5} />
          </div>
          <div>
            <h1 className="text-white font-black text-lg tracking-tight leading-none">BOX BOX</h1>
            <p className="text-f1-red text-xs font-bold uppercase tracking-widest mt-0.5">Admin Panel</p>
          </div>
        </div>
        {/* Close button — only visible on mobile */}
        <button
          onClick={onClose}
          className="lg:hidden p-1.5 rounded-lg text-text-tertiary hover:text-white hover:bg-bg-elevated transition-colors"
          aria-label="Close menu"
        >
          <X size={18} />
        </button>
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
          onClick={onClose}
          className={({ isActive }) => `nav-item ${isActive ? 'active' : ''}`}
        >
          <Icon size={18} strokeWidth={2} />
          <span className="flex-1">{label}</span>
          <ChevronRight size={14} className="opacity-0 group-hover:opacity-100 transition-opacity" />
        </NavLink>
      ))}
    </nav>

    {/* Bottom: user info + logout */}
    <div className="p-4 border-t border-border space-y-3">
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

      <button
        onClick={onLogout}
        className="flex items-center gap-3 w-full px-4 py-2.5 rounded-lg text-text-secondary
                   hover:text-red-400 hover:bg-red-950/20 transition-all duration-200 text-sm font-semibold"
      >
        <LogOut size={16} />
        Sign Out
      </button>
    </div>
  </aside>
);

/**
 * Sidebar component.
 * - Desktop (lg+): always visible as a fixed left panel.
 * - Mobile (<lg): rendered as an off-canvas drawer that slides in from the left.
 *   Controlled by `isOpen` / `onClose` props passed from AdminLayout.
 */
const Sidebar = ({ isOpen = false, onClose = () => {} }) => {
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
    <>
      {/* ── DESKTOP: always visible ── */}
      <div className="hidden lg:flex h-screen">
        <SidebarPanel user={user} onClose={onClose} onLogout={handleLogout} />
      </div>

      {/* ── MOBILE: off-canvas drawer ── */}
      {/* Backdrop overlay */}
      <div
        className={`lg:hidden fixed inset-0 z-40 bg-black/70 backdrop-blur-sm transition-opacity duration-300
          ${isOpen ? 'opacity-100 pointer-events-auto' : 'opacity-0 pointer-events-none'}`}
        onClick={onClose}
        aria-hidden="true"
      />
      {/* Drawer panel */}
      <div
        className={`lg:hidden fixed top-0 left-0 z-50 h-full transition-transform duration-300 ease-out
          ${isOpen ? 'translate-x-0' : '-translate-x-full'}`}
      >
        <SidebarPanel user={user} onClose={onClose} onLogout={handleLogout} />
      </div>
    </>
  );
};

export default Sidebar;
