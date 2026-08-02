import { useState } from 'react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useNavigate } from 'react-router-dom';
import {
  Plus, Edit2, Trash2, Bell, BellOff, Search, Filter,
  Newspaper, CheckCircle, Clock, Image
} from 'lucide-react';
import { newsApi } from '../services/api';
import toast from 'react-hot-toast';

const CATEGORIES = ['all', 'Race', 'Tech', 'Transfer', 'General', 'Qualifying', 'Practice'];

const categoryBadge = {
  Race: 'badge-red',
  Tech: 'badge-teal',
  Transfer: 'badge-gold',
  General: 'badge-grey',
  Qualifying: 'badge-gold',
  Practice: 'badge-grey',
};

const NewsManager = () => {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const [search, setSearch] = useState('');
  const [category, setCategory] = useState('all');
  const [page, setPage] = useState(1);
  const [deleteId, setDeleteId] = useState(null);

  const { data, isLoading } = useQuery({
    queryKey: ['news', category, page],
    queryFn: () => newsApi.list({ category: category === 'all' ? undefined : category, page }).then(r => r.data),
  });

  const deleteMutation = useMutation({
    mutationFn: (id) => newsApi.delete(id),
    onSuccess: () => {
      toast.success('Article deleted');
      queryClient.invalidateQueries(['news']);
      queryClient.invalidateQueries(['newsStats']);
      setDeleteId(null);
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Delete failed'),
  });

  const filtered = data?.articles?.filter(a =>
    !search || a.title.toLowerCase().includes(search.toLowerCase())
  ) || [];

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">News Manager</h1>
          <p className="page-subtitle">{data?.pagination?.total ?? 0} total articles</p>
        </div>
        <button onClick={() => navigate('/news/add')} className="btn-primary">
          <Plus size={18} />
          Add Article
        </button>
      </div>

      {/* Filters */}
      <div className="flex flex-col sm:flex-row gap-3">
        {/* Search */}
        <div className="relative flex-1">
          <Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-text-tertiary" />
          <input
            type="text"
            placeholder="Search articles..."
            value={search}
            onChange={e => setSearch(e.target.value)}
            className="f1-input pl-10"
          />
        </div>
        {/* Category filter */}
        <div className="flex gap-2 flex-wrap">
          {CATEGORIES.map(cat => (
            <button
              key={cat}
              onClick={() => { setCategory(cat); setPage(1); }}
              className={`px-3 py-2 rounded-lg text-xs font-bold uppercase tracking-wide transition-all duration-200
                ${category === cat
                  ? 'bg-f1-red text-white shadow-red-glow'
                  : 'bg-bg-elevated text-text-secondary border border-border hover:border-f1-red/30 hover:text-white'}`}
            >
              {cat}
            </button>
          ))}
        </div>
      </div>

      {/* Table */}
      <div className="f1-card p-0 overflow-hidden">
        {isLoading ? (
          <div className="flex items-center justify-center py-16">
            <div className="w-8 h-8 spinner" />
          </div>
        ) : filtered.length === 0 ? (
          <div className="text-center py-16 text-text-tertiary">
            <Newspaper size={40} className="mx-auto mb-3 opacity-20" />
            <p className="font-semibold">No articles found</p>
            <p className="text-xs mt-1">Try a different filter or add a new article</p>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="f1-table">
              <thead>
                <tr>
                  <th>Article</th>
                  <th>Category</th>
                  <th>Status</th>
                  <th>Published</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                {filtered.map((article) => (
                  <tr key={article._id}>
                    {/* Article info */}
                    <td>
                      <div className="flex items-center gap-3">
                        {article.imageUrl ? (
                          <img
                            src={article.imageUrl}
                            alt=""
                            className="w-14 h-10 object-cover rounded-lg flex-shrink-0"
                          />
                        ) : (
                          <div className="w-14 h-10 rounded-lg bg-bg-elevated flex items-center justify-center flex-shrink-0">
                            <Image size={16} className="text-text-tertiary" />
                          </div>
                        )}
                        <div className="min-w-0">
                          <p className="text-white font-semibold text-sm leading-tight truncate max-w-xs">
                            {article.title}
                          </p>
                          {article.summary && (
                            <p className="text-text-tertiary text-xs truncate max-w-xs mt-0.5">
                              {article.summary}
                            </p>
                          )}
                        </div>
                      </div>
                    </td>

                    {/* Category */}
                    <td>
                      <span className={`badge ${categoryBadge[article.category] || 'badge-grey'}`}>
                        {article.category}
                      </span>
                    </td>

                    {/* Notification status */}
                    <td>
                      <div className="flex items-center gap-1.5">
                        {article.notificationSent ? (
                          <>
                            <CheckCircle size={14} className="text-f1-teal" />
                            <span className="text-f1-teal text-xs font-semibold">Notified</span>
                          </>
                        ) : (
                          <>
                            <BellOff size={14} className="text-text-tertiary" />
                            <span className="text-text-tertiary text-xs">No notification</span>
                          </>
                        )}
                      </div>
                    </td>

                    {/* Date */}
                    <td>
                      <div className="flex items-center gap-1.5 text-text-tertiary text-xs">
                        <Clock size={12} />
                        {new Date(article.createdAt).toLocaleDateString('en-US', {
                          month: 'short', day: 'numeric', year: 'numeric'
                        })}
                      </div>
                    </td>

                    {/* Actions */}
                    <td>
                      <div className="flex items-center gap-2">
                        <button
                          onClick={() => navigate(`/news/edit/${article._id}`)}
                          className="p-2 rounded-lg bg-bg-elevated hover:bg-border-highlight text-text-secondary
                                     hover:text-white transition-all duration-150"
                          title="Edit article"
                        >
                          <Edit2 size={14} />
                        </button>
                        <button
                          onClick={() => setDeleteId(article._id)}
                          className="p-2 rounded-lg bg-bg-elevated hover:bg-red-950/30 text-text-secondary
                                     hover:text-f1-red transition-all duration-150"
                          title="Delete article"
                        >
                          <Trash2 size={14} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        {/* Pagination */}
        {data?.pagination && data.pagination.pages > 1 && (
          <div className="flex items-center justify-between px-6 py-4 border-t border-border">
            <p className="text-text-tertiary text-xs">
              Page {data.pagination.page} of {data.pagination.pages} · {data.pagination.total} articles
            </p>
            <div className="flex gap-2">
              <button
                onClick={() => setPage(p => Math.max(1, p - 1))}
                disabled={page === 1}
                className="btn-secondary text-xs py-1.5 px-3 disabled:opacity-40"
              >
                Previous
              </button>
              <button
                onClick={() => setPage(p => Math.min(data.pagination.pages, p + 1))}
                disabled={page === data.pagination.pages}
                className="btn-secondary text-xs py-1.5 px-3 disabled:opacity-40"
              >
                Next
              </button>
            </div>
          </div>
        )}
      </div>

      {/* Delete Confirm Modal */}
      {deleteId && (
        <div className="fixed inset-0 bg-black/70 flex items-center justify-center z-50 p-4">
          <div className="f1-card max-w-sm w-full border border-red-900/50 shadow-red-glow">
            <div className="flex items-center gap-3 mb-4">
              <div className="w-10 h-10 rounded-xl bg-red-950/50 flex items-center justify-center">
                <Trash2 size={18} className="text-f1-red" />
              </div>
              <div>
                <h3 className="text-white font-bold">Delete Article?</h3>
                <p className="text-text-tertiary text-xs">This also removes the Cloudinary image</p>
              </div>
            </div>
            <div className="flex gap-3 mt-6">
              <button
                onClick={() => setDeleteId(null)}
                className="btn-secondary flex-1 justify-center"
              >
                Cancel
              </button>
              <button
                onClick={() => deleteMutation.mutate(deleteId)}
                disabled={deleteMutation.isPending}
                className="flex-1 bg-f1-red hover:bg-f1-red-dark text-white font-semibold
                           px-4 py-2.5 rounded-lg transition-all duration-200 flex items-center
                           justify-center gap-2 disabled:opacity-60"
              >
                {deleteMutation.isPending ? 'Deleting...' : 'Delete'}
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default NewsManager;
