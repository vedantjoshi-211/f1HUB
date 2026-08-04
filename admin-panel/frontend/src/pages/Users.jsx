import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { Users as UsersIcon, Smartphone, Trash2, Search, Activity } from 'lucide-react';
import { usersApi } from '../services/api';
import toast from 'react-hot-toast';

const platformIcon = (platform) => {
  const icons = {
    android: '🤖',
    ios: '🍎',
    web: '🌐',
    unknown: '📱',
  };
  return icons[platform] || '📱';
};

const platformBadge = (platform) => {
  const classes = {
    android: 'bg-green-950/30 text-green-400 border-green-900/40',
    ios: 'bg-blue-950/30 text-blue-400 border-blue-900/40',
    web: 'bg-purple-950/30 text-purple-400 border-purple-900/40',
    unknown: 'bg-bg-elevated text-text-secondary border-border',
  };
  return classes[platform] || classes.unknown;
};

const Users = () => {
  const queryClient = useQueryClient();
  const [search, setSearch] = useState('');
  const [deleteId, setDeleteId] = useState(null);

  const { data, isLoading } = useQuery({
    queryKey: ['users'],
    queryFn: () => usersApi.list({ limit: 100 }).then(r => r.data),
  });

  const { data: stats } = useQuery({
    queryKey: ['userStats'],
    queryFn: () => usersApi.stats().then(r => r.data),
  });

  const deleteMutation = useMutation({
    mutationFn: (id) => usersApi.delete(id),
    onSuccess: () => {
      toast.success('Token removed');
      queryClient.invalidateQueries(['users']);
      queryClient.invalidateQueries(['userStats']);
      setDeleteId(null);
    },
  });

  const filtered = data?.users?.filter(u =>
    !search || u.fcmToken.toLowerCase().includes(search.toLowerCase()) ||
    (u.email && u.email.toLowerCase().includes(search.toLowerCase())) ||
    u.platform?.toLowerCase().includes(search.toLowerCase()) ||
    u.deviceModel?.toLowerCase().includes(search.toLowerCase())
  ) || [];

  return (
    <div className="space-y-6">
      <div className="page-header">
        <div>
          <h1 className="page-title">Registered Users</h1>
          <p className="page-subtitle">FCM device tokens & accounts from the Flutter app</p>
        </div>
      </div>

      {/* Stats row */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4">
        <div className="f1-card border border-f1-teal/20">
          <p className="text-text-tertiary text-xs font-bold uppercase tracking-widest">Registered Users</p>
          <p className="text-3xl font-black text-white mt-1">{stats?.total ?? 0}</p>
        </div>
        <div className="f1-card border border-f1-gold/20">
          <p className="text-text-tertiary text-xs font-bold uppercase tracking-widest">Active (7d)</p>
          <p className="text-3xl font-black text-white mt-1">{stats?.activeThisWeek ?? 0}</p>
        </div>
        {stats?.platformStats?.map(p => (
          <div key={p._id} className="f1-card border border-border-highlight">
            <p className="text-text-tertiary text-xs font-bold uppercase tracking-widest">
              {platformIcon(p._id)} {p._id}
            </p>
            <p className="text-3xl font-black text-white mt-1">{p.count}</p>
          </div>
        ))}
      </div>

      {/* Search */}
      <div className="relative">
        <Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-text-tertiary" />
        <input
          type="text"
          placeholder="Search by email, token, platform, device..."
          value={search}
          onChange={e => setSearch(e.target.value)}
          className="f1-input pl-10"
        />
      </div>

      {/* Table */}
      <div className="f1-card p-0 overflow-hidden">
        {isLoading ? (
          <div className="flex items-center justify-center py-16">
            <div className="w-8 h-8 spinner" />
          </div>
        ) : filtered.length === 0 ? (
          <div className="text-center py-16 text-text-tertiary">
            <UsersIcon size={40} className="mx-auto mb-3 opacity-20" />
            <p className="font-semibold">No registered devices</p>
            <p className="text-xs mt-1">Devices register when the Flutter app starts</p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="f1-table">
              <thead>
                <tr>
                  <th>Platform</th>
                  <th>User Email</th>
                  <th>FCM Token</th>
                  <th>Device</th>
                  <th>Last Active</th>
                  <th>Registered</th>
                  <th></th>
                </tr>
              </thead>
              <tbody>
                {filtered.map((user) => (
                  <tr key={user._id}>
                    <td>
                      <span className={`badge ${platformBadge(user.platform)}`}>
                        {platformIcon(user.platform)} {user.platform}
                      </span>
                    </td>
                    <td>
                      <span className="text-white text-sm font-medium">
                        {user.email || <span className="text-text-tertiary text-xs italic">Not signed in</span>}
                      </span>
                    </td>
                    <td>
                      <code className="text-text-tertiary text-xs font-mono">
                        {user.fcmToken.substring(0, 24)}...
                      </code>
                    </td>
                    <td>
                      <div className="flex items-center gap-1.5">
                        <Smartphone size={13} className="text-text-tertiary" />
                        <span className="text-text-secondary text-sm">
                          {user.deviceModel || 'Unknown'}
                        </span>
                        {user.appVersion && (
                          <span className="badge badge-grey text-[10px]">v{user.appVersion}</span>
                        )}
                      </div>
                    </td>
                    <td>
                      <div className="flex items-center gap-1.5">
                        <Activity size={12} className="text-f1-teal" />
                        <span className="text-text-secondary text-xs">
                          {new Date(user.lastActive).toLocaleDateString()}
                        </span>
                      </div>
                    </td>
                    <td>
                      <span className="text-text-tertiary text-xs">
                        {new Date(user.createdAt).toLocaleDateString()}
                      </span>
                    </td>
                    <td>
                      <button
                        onClick={() => setDeleteId(user._id)}
                        className="p-2 rounded-lg hover:bg-red-950/30 hover:text-f1-red
                                   text-text-tertiary transition-all duration-150"
                      >
                        <Trash2 size={14} />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* Delete confirm */}
      {deleteId && (
        <div className="fixed inset-0 bg-black/70 flex items-center justify-center z-50 p-4">
          <div className="f1-card max-w-sm w-full border border-red-900/50">
            <h3 className="text-white font-bold mb-2">Remove Token?</h3>
            <p className="text-text-secondary text-sm mb-5">
              This device will no longer receive push notifications until it re-registers.
            </p>
            <div className="flex gap-3">
              <button onClick={() => setDeleteId(null)} className="btn-secondary flex-1 justify-center">
                Cancel
              </button>
              <button
                onClick={() => deleteMutation.mutate(deleteId)}
                disabled={deleteMutation.isPending}
                className="flex-1 bg-f1-red hover:bg-f1-red-dark text-white font-semibold
                           px-4 py-2.5 rounded-lg transition-colors flex items-center justify-center gap-2"
              >
                {deleteMutation.isPending ? 'Removing...' : 'Remove'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default Users;
