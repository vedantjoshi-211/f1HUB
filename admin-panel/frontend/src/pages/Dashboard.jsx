import { useQuery } from '@tanstack/react-query';
import { useNavigate } from 'react-router-dom';
import {
  Newspaper, Bell, Users, TrendingUp,
  Plus, Send, ArrowRight, Clock, CheckCircle, XCircle,
  Zap
} from 'lucide-react';
import { newsApi, notificationsApi, usersApi } from '../services/api';

const StatCard = ({ icon: Icon, label, value, sub, color = 'red', trend }) => {
  const colors = {
    red: { bg: 'bg-f1-red/10', border: 'border-f1-red/20', text: 'text-f1-red', glow: 'shadow-red-glow' },
    gold: { bg: 'bg-f1-gold/10', border: 'border-f1-gold/20', text: 'text-f1-gold', glow: '' },
    teal: { bg: 'bg-f1-teal/10', border: 'border-f1-teal/20', text: 'text-f1-teal', glow: '' },
    purple: { bg: 'bg-purple-500/10', border: 'border-purple-500/20', text: 'text-purple-400', glow: '' },
  };
  const c = colors[color];

  return (
    <div className={`stat-card border ${c.border} ${c.glow}`}>
      {/* Background icon */}
      <div className="absolute top-4 right-4 opacity-5">
        <Icon size={64} strokeWidth={1} />
      </div>
      <div className={`w-11 h-11 rounded-xl ${c.bg} border ${c.border} flex items-center justify-center mb-4`}>
        <Icon size={20} className={c.text} />
      </div>
      <p className="text-text-tertiary text-xs font-bold uppercase tracking-widest mb-1">{label}</p>
      <p className="text-4xl font-black text-white tracking-tight">{value ?? '—'}</p>
      {sub && <p className="text-text-tertiary text-xs mt-1">{sub}</p>}
      {trend !== undefined && (
        <div className="flex items-center gap-1 mt-2">
          <TrendingUp size={12} className="text-f1-teal" />
          <span className="text-f1-teal text-xs font-semibold">{trend}</span>
        </div>
      )}
    </div>
  );
};

const Dashboard = () => {
  const navigate = useNavigate();

  const { data: newsStats } = useQuery({
    queryKey: ['newsStats'],
    queryFn: () => newsApi.stats().then(r => r.data),
  });

  const { data: notifStats } = useQuery({
    queryKey: ['notifStats'],
    queryFn: () => notificationsApi.stats().then(r => r.data),
  });

  const { data: userStats } = useQuery({
    queryKey: ['userStats'],
    queryFn: () => usersApi.stats().then(r => r.data),
  });

  const { data: recentNews } = useQuery({
    queryKey: ['recentNews'],
    queryFn: () => newsApi.list({ limit: 5 }).then(r => r.data),
  });

  const { data: recentNotifs } = useQuery({
    queryKey: ['recentNotifs'],
    queryFn: () => notificationsApi.list({ limit: 5 }).then(r => r.data),
  });

  const categoryColor = {
    Race: 'badge-red',
    Tech: 'badge-teal',
    Transfer: 'badge-gold',
    General: 'badge-grey',
    Qualifying: 'badge-gold',
    Practice: 'badge-grey',
  };

  return (
    <div className="space-y-8">
      {/* Page header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Dashboard</h1>
          <p className="page-subtitle">F1 HUB Admin Overview</p>
        </div>
        <div className="flex items-center gap-2">
          <div className="flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-f1-teal/10 border border-f1-teal/30">
            <div className="w-2 h-2 rounded-full bg-f1-teal animate-pulse" />
            <span className="text-f1-teal text-xs font-bold uppercase tracking-wide">System Live</span>
          </div>
        </div>
      </div>

      {/* Stats Grid */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <StatCard
          icon={Newspaper}
          label="Total Articles"
          value={newsStats?.total}
          sub={`${newsStats?.withNotification ?? 0} with notifications`}
          color="red"
        />
        <StatCard
          icon={Bell}
          label="Notifications Sent"
          value={notifStats?.sent}
          sub={`${notifStats?.last7Days ?? 0} this week`}
          color="gold"
        />
        <StatCard
          icon={Users}
          label="Registered Devices"
          value={userStats?.total}
          sub={`${userStats?.activeThisWeek ?? 0} active this week`}
          color="teal"
        />
        <StatCard
          icon={Zap}
          label="Failed Notifs"
          value={notifStats?.failed ?? 0}
          sub="Check settings if high"
          color="purple"
        />
      </div>

      {/* Quick Actions */}
      <div>
        <h2 className="text-sm font-bold text-text-tertiary uppercase tracking-widest mb-3">Quick Actions</h2>
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-3">
          <button
            onClick={() => navigate('/news/add')}
            className="f1-card border border-f1-red/20 hover:border-f1-red/50 hover:shadow-red-glow
                       transition-all duration-200 text-left group"
          >
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-lg bg-f1-red/10 flex items-center justify-center group-hover:bg-f1-red/20 transition-colors">
                <Plus size={20} className="text-f1-red" />
              </div>
              <div>
                <p className="text-white font-bold text-sm">Add News Article</p>
                <p className="text-text-tertiary text-xs">Publish + notify</p>
              </div>
              <ArrowRight size={16} className="text-text-tertiary ml-auto group-hover:text-f1-red transition-colors" />
            </div>
          </button>

          <button
            onClick={() => navigate('/notifications')}
            className="f1-card border border-f1-gold/20 hover:border-f1-gold/50 transition-all duration-200 text-left group"
          >
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-lg bg-f1-gold/10 flex items-center justify-center group-hover:bg-f1-gold/20 transition-colors">
                <Send size={20} className="text-f1-gold" />
              </div>
              <div>
                <p className="text-white font-bold text-sm">Send Notification</p>
                <p className="text-text-tertiary text-xs">Manual push to all</p>
              </div>
              <ArrowRight size={16} className="text-text-tertiary ml-auto group-hover:text-f1-gold transition-colors" />
            </div>
          </button>

          <button
            onClick={() => navigate('/users')}
            className="f1-card border border-f1-teal/20 hover:border-f1-teal/50 transition-all duration-200 text-left group"
          >
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 rounded-lg bg-f1-teal/10 flex items-center justify-center group-hover:bg-f1-teal/20 transition-colors">
                <Users size={20} className="text-f1-teal" />
              </div>
              <div>
                <p className="text-white font-bold text-sm">View Users</p>
                <p className="text-text-tertiary text-xs">FCM device tokens</p>
              </div>
              <ArrowRight size={16} className="text-text-tertiary ml-auto group-hover:text-f1-teal transition-colors" />
            </div>
          </button>
        </div>
      </div>

      {/* Bottom two columns */}
      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        {/* Recent News */}
        <div className="f1-card">
          <div className="flex items-center justify-between mb-5">
            <h3 className="text-white font-black text-base">Recent Articles</h3>
            <button
              onClick={() => navigate('/news')}
              className="text-f1-red text-xs font-semibold hover:text-f1-red-light transition-colors flex items-center gap-1"
            >
              View All <ArrowRight size={12} />
            </button>
          </div>
          <div className="space-y-3">
            {recentNews?.articles?.length ? recentNews.articles.map((a) => (
              <div key={a._id} className="flex items-start gap-3 p-3 rounded-lg hover:bg-bg-elevated transition-colors">
                {a.imageUrl ? (
                  <img src={a.imageUrl} alt="" className="w-12 h-10 object-cover rounded-lg flex-shrink-0" />
                ) : (
                  <div className="w-12 h-10 rounded-lg bg-bg-elevated flex items-center justify-center flex-shrink-0">
                    <Newspaper size={16} className="text-text-tertiary" />
                  </div>
                )}
                <div className="min-w-0 flex-1">
                  <p className="text-white text-sm font-semibold truncate">{a.title}</p>
                  <div className="flex items-center gap-2 mt-1">
                    <span className={`badge text-[10px] ${categoryColor[a.category] || 'badge-grey'}`}>
                      {a.category}
                    </span>
                    {a.notificationSent && (
                      <span className="text-f1-teal text-[10px] flex items-center gap-0.5">
                        <CheckCircle size={10} /> Notified
                      </span>
                    )}
                  </div>
                </div>
                <div className="flex items-center gap-1 flex-shrink-0">
                  <Clock size={11} className="text-text-tertiary" />
                  <span className="text-text-tertiary text-xs">
                    {new Date(a.createdAt).toLocaleDateString()}
                  </span>
                </div>
              </div>
            )) : (
              <div className="text-center py-8 text-text-tertiary">
                <Newspaper size={32} className="mx-auto mb-2 opacity-30" />
                <p className="text-sm">No articles yet</p>
              </div>
            )}
          </div>
        </div>

        {/* Recent Notifications */}
        <div className="f1-card">
          <div className="flex items-center justify-between mb-5">
            <h3 className="text-white font-black text-base">Recent Notifications</h3>
            <button
              onClick={() => navigate('/notifications')}
              className="text-f1-red text-xs font-semibold hover:text-f1-red-light transition-colors flex items-center gap-1"
            >
              View All <ArrowRight size={12} />
            </button>
          </div>
          <div className="space-y-3">
            {recentNotifs?.notifications?.length ? recentNotifs.notifications.map((n) => (
              <div key={n._id} className="flex items-start gap-3 p-3 rounded-lg hover:bg-bg-elevated transition-colors">
                <div className={`w-8 h-8 rounded-lg flex items-center justify-center flex-shrink-0
                  ${n.status === 'sent' ? 'bg-f1-teal/10' : n.status === 'failed' ? 'bg-red-950/30' : 'bg-bg-elevated'}`}>
                  {n.status === 'sent'
                    ? <CheckCircle size={14} className="text-f1-teal" />
                    : n.status === 'failed'
                    ? <XCircle size={14} className="text-f1-red" />
                    : <Clock size={14} className="text-text-tertiary" />}
                </div>
                <div className="min-w-0 flex-1">
                  <p className="text-white text-sm font-semibold truncate">{n.title}</p>
                  <p className="text-text-tertiary text-xs truncate">{n.body}</p>
                </div>
                <span className={`badge text-[10px] flex-shrink-0
                  ${n.status === 'sent' ? 'badge-teal' : n.status === 'failed' ? 'badge-red' : 'badge-grey'}`}>
                  {n.status}
                </span>
              </div>
            )) : (
              <div className="text-center py-8 text-text-tertiary">
                <Bell size={32} className="mx-auto mb-2 opacity-30" />
                <p className="text-sm">No notifications sent yet</p>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;
