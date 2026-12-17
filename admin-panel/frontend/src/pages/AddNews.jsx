import { useState, useEffect } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { ArrowLeft, Save, Send, Loader2, Tag, X } from 'lucide-react';
import { newsApi } from '../services/api';
import ImageUploader from '../components/ImageUploader';
import NavigationPicker from '../components/NavigationPicker';
import toast from 'react-hot-toast';

const CATEGORIES = ['Race', 'Tech', 'Transfer', 'General', 'Qualifying', 'Practice', 'Driver', 'Team'];

const defaultForm = {
  title: '',
  summary: '',
  body: '',
  imageUrl: '',
  imagePublicId: '',
  category: 'General',
  tags: [],
  author: 'BOX BOX Admin',
  navigationRoute: '/news',
  sendNotification: false,
  isPublished: true,
};

const AddNews = () => {
  const navigate = useNavigate();
  const { id } = useParams();
  const queryClient = useQueryClient();
  const isEdit = Boolean(id);
  const [form, setForm] = useState(defaultForm);
  const [tagInput, setTagInput] = useState('');

  // Load existing article for edit mode
  const { data: existingArticle } = useQuery({
    queryKey: ['news', id],
    queryFn: () => newsApi.get(id).then(r => r.data),
    enabled: isEdit,
  });

  useEffect(() => {
    if (existingArticle) {
      setForm({
        ...defaultForm,
        ...existingArticle,
        sendNotification: false, // Don't resend on edit
      });
    }
  }, [existingArticle]);

  const set = (field) => (e) =>
    setForm(prev => ({ ...prev, [field]: e.target ? e.target.value : e }));

  const addTag = (e) => {
    if ((e.key === 'Enter' || e.key === ',') && tagInput.trim()) {
      e.preventDefault();
      const tag = tagInput.trim().replace(',', '');
      if (!form.tags.includes(tag)) {
        setForm(prev => ({ ...prev, tags: [...prev.tags, tag] }));
      }
      setTagInput('');
    }
  };

  const removeTag = (tag) =>
    setForm(prev => ({ ...prev, tags: prev.tags.filter(t => t !== tag) }));

  const mutation = useMutation({
    mutationFn: (data) => isEdit ? newsApi.update(id, data) : newsApi.create(data),
    onSuccess: (res) => {
      const notifSent = res.data?.article?.notificationSent || res.data?.notification;
      toast.success(
        isEdit
          ? 'Article updated!'
          : notifSent
          ? '🏎️ Article published & notification sent!'
          : 'Article published!'
      );
      queryClient.invalidateQueries(['news']);
      queryClient.invalidateQueries(['newsStats']);
      navigate('/news');
    },
    onError: (e) => toast.error(e.response?.data?.error || 'Save failed'),
  });

  const handleSubmit = (e) => {
    e.preventDefault();
    if (!form.title.trim()) { toast.error('Title is required'); return; }
    if (!form.body.trim()) { toast.error('Body is required'); return; }
    mutation.mutate(form);
  };

  return (
    <div className="max-w-4xl mx-auto space-y-6">
      {/* Header */}
      <div className="flex items-center gap-4">
        <button
          onClick={() => navigate('/news')}
          className="w-9 h-9 rounded-lg bg-bg-elevated border border-border flex items-center
                     justify-center hover:border-f1-red/30 hover:text-f1-red transition-all duration-200"
        >
          <ArrowLeft size={18} />
        </button>
        <div>
          <h1 className="page-title">{isEdit ? 'Edit Article' : 'New Article'}</h1>
          <p className="page-subtitle">{isEdit ? 'Update existing article' : 'Create and publish a news article'}</p>
        </div>
      </div>

      <form onSubmit={handleSubmit} className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Main content — 2/3 */}
        <div className="lg:col-span-2 space-y-5">
          {/* Title */}
          <div className="f1-card">
            <label className="f1-label">Article Title *</label>
            <input
              type="text"
              value={form.title}
              onChange={set('title')}
              placeholder="Breaking: Hamilton signs with Ferrari..."
              className="f1-input text-lg font-semibold"
              required
            />
          </div>

          {/* Summary */}
          <div className="f1-card">
            <label className="f1-label">Summary (for notification)</label>
            <p className="text-text-tertiary text-xs mb-2">
              Shown in push notification. Keep under 100 characters.
            </p>
            <textarea
              value={form.summary}
              onChange={set('summary')}
              placeholder="Short engaging summary..."
              className="f1-textarea"
              rows={2}
              maxLength={200}
            />
            <p className="text-right text-text-tertiary text-xs mt-1">{form.summary.length}/200</p>
          </div>

          {/* Body */}
          <div className="f1-card">
            <label className="f1-label">Article Body *</label>
            <textarea
              value={form.body}
              onChange={set('body')}
              placeholder="Full article content..."
              className="f1-textarea"
              rows={14}
              required
            />
          </div>

          {/* Tags */}
          <div className="f1-card">
            <label className="f1-label">Tags</label>
            <div className="flex flex-wrap gap-2 mb-2">
              {form.tags.map(tag => (
                <span key={tag} className="badge badge-red gap-1">
                  <Tag size={10} />
                  {tag}
                  <button
                    type="button"
                    onClick={() => removeTag(tag)}
                    className="ml-1 hover:text-white"
                  >
                    <X size={10} />
                  </button>
                </span>
              ))}
            </div>
            <input
              type="text"
              value={tagInput}
              onChange={e => setTagInput(e.target.value)}
              onKeyDown={addTag}
              placeholder="Type tag and press Enter..."
              className="f1-input"
            />
            <p className="text-text-tertiary text-xs mt-1">Press Enter or comma to add a tag</p>
          </div>
        </div>

        {/* Sidebar — 1/3 */}
        <div className="space-y-5">
          {/* Publish settings */}
          <div className="f1-card space-y-4">
            <h3 className="text-white font-bold text-sm border-b border-border pb-3">
              Publish Settings
            </h3>

            {/* Category */}
            <div>
              <label className="f1-label">Category</label>
              <select
                value={form.category}
                onChange={set('category')}
                className="f1-select"
              >
                {CATEGORIES.map(c => (
                  <option key={c} value={c}>{c}</option>
                ))}
              </select>
            </div>

            {/* Author */}
            <div>
              <label className="f1-label">Author</label>
              <input
                type="text"
                value={form.author}
                onChange={set('author')}
                className="f1-input"
              />
            </div>

            {/* Send notification toggle */}
            {!isEdit && (
              <div className="flex items-start gap-3 p-3 rounded-lg bg-bg-elevated border border-border">
                <div className="relative mt-0.5">
                  <input
                    type="checkbox"
                    id="sendNotif"
                    checked={form.sendNotification}
                    onChange={e => setForm(prev => ({ ...prev, sendNotification: e.target.checked }))}
                    className="sr-only peer"
                  />
                  <label
                    htmlFor="sendNotif"
                    className="w-10 h-5 bg-bg-primary border border-border rounded-full cursor-pointer
                               flex items-center peer-checked:bg-f1-red transition-colors relative
                               after:content-[''] after:absolute after:left-0.5 after:top-0.5
                               after:w-4 after:h-4 after:rounded-full after:bg-white after:transition-all
                               peer-checked:after:translate-x-5"
                  />
                </div>
                <div>
                  <p className="text-white text-sm font-semibold">Send Push Notification</p>
                  <p className="text-text-tertiary text-xs mt-0.5">
                    Notify all users when published
                  </p>
                </div>
              </div>
            )}

            {/* Published toggle */}
            <div className="flex items-center justify-between">
              <div>
                <p className="text-white text-sm font-semibold">Published</p>
                <p className="text-text-tertiary text-xs">Visible in app</p>
              </div>
              <div className="relative">
                <input
                  type="checkbox"
                  id="published"
                  checked={form.isPublished}
                  onChange={e => setForm(prev => ({ ...prev, isPublished: e.target.checked }))}
                  className="sr-only peer"
                />
                <label
                  htmlFor="published"
                  className="w-10 h-5 bg-bg-primary border border-border rounded-full cursor-pointer
                             flex items-center peer-checked:bg-f1-teal transition-colors relative
                             after:content-[''] after:absolute after:left-0.5 after:top-0.5
                             after:w-4 after:h-4 after:rounded-full after:bg-white after:transition-all
                             peer-checked:after:translate-x-5"
                />
              </div>
            </div>
          </div>

          {/* Image */}
          <div className="f1-card">
            <ImageUploader
              value={form.imageUrl}
              publicId={form.imagePublicId}
              onChange={({ url, publicId }) =>
                setForm(prev => ({ ...prev, imageUrl: url, imagePublicId: publicId }))
              }
              folder="boxbox/news"
            />
          </div>

          {/* Navigation */}
          {form.sendNotification && (
            <div className="f1-card">
              <NavigationPicker
                value={form.navigationRoute}
                onChange={(route) => setForm(prev => ({ ...prev, navigationRoute: route }))}
                label="Notification Opens"
              />
            </div>
          )}

          {/* Submit */}
          <button
            type="submit"
            disabled={mutation.isPending}
            className="btn-primary w-full justify-center py-3 text-base"
          >
            {mutation.isPending ? (
              <>
                <Loader2 size={18} className="animate-spin" />
                {isEdit ? 'Saving...' : form.sendNotification ? 'Publishing & Sending...' : 'Publishing...'}
              </>
            ) : (
              <>
                {form.sendNotification ? <Send size={18} /> : <Save size={18} />}
                {isEdit ? 'Save Changes' : form.sendNotification ? 'Publish & Notify' : 'Publish Article'}
              </>
            )}
          </button>
        </div>
      </form>
    </div>
  );
};

export default AddNews;
