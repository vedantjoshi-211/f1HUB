import axios from 'axios';
import { auth } from './firebase';

// Axios instance pointing to backend
const api = axios.create({
  baseURL: import.meta.env.VITE_API_URL
    ? `${import.meta.env.VITE_API_URL}/api`
    : '/api',
  timeout: 30000,
  withCredentials: true,
});

// Request interceptor: attach Firebase ID token
api.interceptors.request.use(async (config) => {
  const user = auth.currentUser;
  if (user) {
    const token = await user.getIdToken();
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Response interceptor: handle errors globally
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Token expired — redirect to login
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);

// ─── News API ─────────────────────────────────────────────────────────────────
export const newsApi = {
  list: (params) => api.get('/news', { params }),
  get: (id) => api.get(`/news/${id}`),
  create: (data) => api.post('/news', data),
  update: (id, data) => api.put(`/news/${id}`, data),
  delete: (id) => api.delete(`/news/${id}`),
  stats: () => api.get('/news/stats/summary'),
};

// ─── Notifications API ────────────────────────────────────────────────────────
export const notificationsApi = {
  list: (params) => api.get('/notifications', { params }),
  stats: () => api.get('/notifications/stats'),
  send: (data) => api.post('/notifications/send', data),
  delete: (id) => api.delete(`/notifications/${id}`),
};

// ─── Users API ────────────────────────────────────────────────────────────────
export const usersApi = {
  list: (params) => api.get('/users', { params }),
  stats: () => api.get('/users/stats'),
  delete: (id) => api.delete(`/users/${id}`),
};

// ─── Upload API ───────────────────────────────────────────────────────────────
export const uploadApi = {
  image: (formData) =>
    api.post('/upload/image', formData, {
      headers: { 'Content-Type': 'multipart/form-data' },
    }),
  deleteImage: (publicId) => api.delete('/upload/image', { data: { publicId } }),
};

// ─── Auth API ─────────────────────────────────────────────────────────────────
export const authApi = {
  verify: () => api.post('/auth/verify'),
};

export default api;
