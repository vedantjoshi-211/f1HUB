import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import {
  Send, Bell, CheckCircle, XCircle, Clock, Trash2,
  Loader2, Image, AlertCircle
} from 'lucide-react';
import { notificationsApi } from '../services/api';
import ImageUploader from '../components/ImageUploader';
import NavigationPicker from '../components/NavigationPicker';
import Pagination from '../components/Pagination';
import toast from 'react-hot-toast';

const defaultForm = {
  title: '',
  body: '',
  imageUrl: '',
  imagePublicId: '',
  navigationRoute: '/home',
  target: 'all',
};

const Notifications = () => {
  const queryClient = useQueryClient();
  const [form, setForm] = useState(defaultForm);
  const [showImage, setShowImage] = useState(false);

  const [page, setPage] = useState(1);
  const { data: notifData, isLoading } = useQuery({
    queryKey: ['notifications', page],
    queryFn: () => notificationsApi.list({ limit: 10, page }).then(r => r.data),
  });

  const { data: stats } = useQuery({
    queryKey: ['notifStats'],
    queryFn: () => notificationsApi.stats().then(r => r.data),
  });

  const sendMutation = useMutation({
    mutationFn: (data) => notificationsApi.send(data),
    onSuccess: () => {
      toast.success('🔔 Notification sent to all users!');
      setForm(defaultForm);
      setShowImage(false);
      queryClient.invalidateQueries(['notifications']);
      queryClient.invalidateQueries(['notifStats']);
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Send failed'),
  });

  const deleteMutation = useMutation({
    mutationFn: (id) => notificationsApi.delete(id),
    onSuccess: () => {
      toast.success('Deleted');
      queryClient.invalidateQueries(['notifications']);
    },
  });

  const set = (field) => (e) =>
    setForm(prev => ({ ...prev, [field]: e.target ? e.target.value : e }));

  const handleSend = (e) => {
    e.preventDefault();
    if (!form.title.trim()) { toast.error('Title required'); return; }
    if (!form.body.trim()) { toast.error('Body required'); return; }
    sendMutation.mutate(form);
  };

  const statusIcon = (status) => {
    if (status === 'sent') return <CheckCircle size={14} className="text-f1-teal" />;
    if (status === 'failed') return <XCircle size={14} className="text-f1-red" />;
    return <Clock size={14} className="text-text-tertiary" />;
  };

  return (
    <div className="space-y-6">
      <div className="page-header">
        <div>
          <h1 className="page-title">Notifications</h1>
          <p className="page-subtitle">Send manual push notifications to all users</p>
        </div>
        {/* Stats pills */}
        <div className="flex items-center gap-3">
          <div className="px-3 py-1.5 rounded-lg bg-f1-teal/10 border border-f1-teal/30">
            <span className="text-f1-teal text-xs font-bold">{stats?.sent ?? 0} Sent</span>
          </div>
          <div className="px-3 py-1.5 rounded-lg bg-red-950/20 border border-red-900/30">
            <span className="text-red-400 text-xs font-bold">{stats?.failed ?? 0} Failed</span>
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-5 gap-6">
        {/* Compose form — 2/5 */}
        <div className="lg:col-span-2 space-y-4">
          <div className="f1-card border border-f1-red/20">
            <div className="flex items-center gap-2 mb-5">
              <div className="w-8 h-8 rounded-lg bg-f1-red/10 flex items-center justify-center">
                <Bell size={16} className="text-f1-red" />
              </div>
              <h2 className="text-white font-bold">Compose Notification</h2>
            </div>

            <form onSubmit={handleSend} className="space-y-4">
              {/* Title */}
              <div>
                <label className="f1-label">Notification Title *</label>
                <input
                  type="text"
                  value={form.title}
                  onChange={set('title')}
                  placeholder="🏎️ Breaking News!"
                  className="f1-input"
                  required
                  maxLength={100}
                />
                <p className="text-right text-text-tertiary text-xs mt-1">{form.title.length}/100</p>
              </div>

              {/* Body */}
              <div>
                <label className="f1-label">Message Body *</label>
                <textarea
                  value={form.body}
                  onChange={set('body')}
                  placeholder="Your message here..."
                  className="f1-textarea"
                  rows={4}
                  required
                  maxLength={300}
                />
                <p className="text-right text-text-tertiary text-xs mt-1">{form.body.length}/300</p>
              </div>

              {/* Image toggle */}
              <div>
                <button
                  type="button"
                  onClick={() => setShowImage(!showImage)}
                  className="flex items-center gap-2 text-text-secondary hover:text-white transition-colors text-sm font-semibold"
                >
                  <Image size={14} />
                  {showImage ? 'Remove Image' : '+ Add Image (optional)'}
                </button>
              </div>

              {showImage && (
                <ImageUploader
                  value={form.imageUrl}
                  publicId={form.imagePublicId}
                  onChange={({ url, publicId }) =>
                    setForm(prev => ({ ...prev, imageUrl: url, imagePublicId: publicId }))
                  }
                  folder="boxbox/notifications"
                  label="Notification Image"
                />
              )}

              {/* Navigation */}
              <NavigationPicker
                value={form.navigationRoute}
                onChange={(route) => setForm(prev => ({ ...prev, navigationRoute: route }))}
                label="Opens Screen (on tap)"
              />

              {/* FCM info */}
              <div className="flex items-start gap-2 p-3 rounded-lg bg-bg-elevated border border-border">
                <AlertCircle size={14} className="text-f1-gold flex-shrink-0 mt-0.5" />
                <p className="text-text-tertiary text-xs">
                  This will send a push notification to <strong className="text-white">all registered devices</strong> via FCM topic broadcast.
                </p>
              </div>

              {/* Submit */}
              <button
                type="submit"
                disabled={sendMutation.isPending}
                className="btn-primary w-full justify-center py-3"
              >
                {sendMutation.isPending ? (
                  <>
                    <Loader2 size={18} className="animate-spin" />
                    Sending to all users...
                  </>
                ) : (
                  <>
                    <Send size={18} />
                    Send Notification
                  </>
                )}
              </button>
            </form>
          </div>
        </div>

        {/* History — 3/5 */}
        <div className="lg:col-span-3">
          <div className="f1-card p-0 overflow-hidden">
            <div className="px-6 py-4 border-b border-border flex items-center justify-between">
              <h3 className="text-white font-black">Notification History</h3>
              <span className="badge badge-grey">{notifData?.pagination?.total ?? 0} total</span>
            </div>

            {isLoading ? (
              <div className="flex items-center justify-center py-16">
                <div className="w-8 h-8 spinner" />
              </div>
            ) : notifData?.notifications?.length === 0 ? (
              <div className="text-center py-16 text-text-tertiary">
                <Bell size={40} className="mx-auto mb-3 opacity-20" />
                <p className="font-semibold">No notifications sent yet</p>
              </div>
            ) : (
              <div className="divide-y divide-border">
                {notifData?.notifications?.map((n) => (
                  <div key={n._id} className="flex items-start gap-4 px-6 py-4 hover:bg-bg-elevated/50 transition-colors group">
                    {/* Status icon */}
                    <div className={`w-8 h-8 rounded-lg flex items-center justify-center flex-shrink-0 mt-0.5
                      ${n.status === 'sent' ? 'bg-f1-teal/10' : n.status === 'failed' ? 'bg-red-950/30' : 'bg-bg-elevated'}`}>
                      {statusIcon(n.status)}
                    </div>

                    {/* Content */}
                    <div className="flex-1 min-w-0">
                      <div className="flex items-start justify-between gap-2">
                        <p className="text-white font-semibold text-sm truncate">{n.title}</p>
                        <span className={`badge text-[10px] flex-shrink-0
                          ${n.status === 'sent' ? 'badge-teal' : n.status === 'failed' ? 'badge-red' : 'badge-grey'}`}>
                          {n.status}
                        </span>
                      </div>
                      <p className="text-text-tertiary text-xs truncate mt-0.5">{n.body}</p>
                      <div className="flex items-center gap-3 mt-2">
                        {n.navigationRoute && (
                          <code className="text-[10px] font-mono text-f1-teal bg-f1-teal/10 px-1.5 py-0.5 rounded">
                            {n.navigationRoute}
                          </code>
                        )}
                        <span className="text-text-tertiary text-[10px]">
                          {new Date(n.createdAt).toLocaleString('en-US', {
                            month: 'short', day: 'numeric',
                            hour: '2-digit', minute: '2-digit'
                          })}
                        </span>
                        {n.type && (
                          <span className="badge badge-grey text-[10px]">{n.type}</span>
                        )}
                      </div>
                    </div>

                    {/* Delete */}
                    <button
                      onClick={() => deleteMutation.mutate(n._id)}
                      className="opacity-0 group-hover:opacity-100 p-1.5 rounded-lg hover:bg-red-950/30
                                 hover:text-f1-red text-text-tertiary transition-all duration-150"
                    >
                      <Trash2 size={13} />
                    </button>
                  </div>
                ))}
              </div>
            )}

            {/* Pagination */}
            {notifData?.pagination && (
              <Pagination
                page={page}
                totalPages={notifData.pagination.pages}
                totalItems={notifData.pagination.total}
                itemName="notifications"
                setPage={setPage}
              />
            )}
          </div>
        </div>
      </div>
    </div>
  );
};

export default Notifications;
